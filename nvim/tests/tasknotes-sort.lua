-- Search pickers list inbox tasks at the bottom.
--
-- Headless test: the task rows of pick_file (<leader>ow / os / ok) and
-- find_tasks (oq / oQ) sort through util.compare_task_items. A status in
-- config.statuses_last (inbox) goes below every other task, dated or not;
-- the rest keeps the previous order (date, then status, priority, title).
--
-- Run: cd nvim && nvim --headless -u NONE --cmd 'set rtp^=.' -l tests/tasknotes-sort.lua

local function assert_equal(actual, expected, label)
	if not vim.deep_equal(actual, expected) then
		error(string.format("%s: expected %s, got %s", label, vim.inspect(expected), vim.inspect(actual)), 2)
	end
end

local function no_network()
	error("network access is not allowed in this test")
end
package.loaded["plenary.curl"] = { get = no_network, post = no_network, put = no_network, delete = no_network }

local config = require("tasknotes.config")
local cache = require("tasknotes.cache")
local ui = require("tasknotes.ui")

assert_equal(config.statuses_last, { inbox = true }, "inbox sorts last by default")

-- Status order from the API puts inbox first, as on the USER's server.
ui.get_rank_tables = function()
	return { inbox = 1, ["in-progress"] = 2, ["on-hold"] = 3, done = 4 }, { high = 1, normal = 2 }
end
ui.get_color_tables = function()
	return {}, {}
end

local vault = config.vault_path
local function task(name, status, scheduled)
	return vault .. "/TaskNotes/Tasks/" .. name .. ".md",
		{ fm = { title = name, status = status, priority = "normal", scheduled = scheduled, tags = { "ref" } } }
end

local data, paths = {}, {}
for _, t in ipairs({
	{ "Inbox A", "inbox" },
	{ "Inbox dated", "inbox", "2026-01-10" },
	{ "Progress", "in-progress" },
	{ "Hold dated", "on-hold", "2026-02-01" },
	{ "Hold", "on-hold" },
	{ "Inbox B", "inbox" },
}) do
	local path, entry = task(t[1], t[2], t[3])
	data[path] = entry
	paths[#paths + 1] = path
end
cache.data = data
cache.keys_index = { tags = { ref = paths } }
cache.last_full_scan = os.time()

local picked
_G.Snacks = {
	picker = {
		pick = function(opts)
			picked = opts
		end,
	},
}

require("tasknotes.pickers").pick_file("tags", "ref", true, "tasks")
local titles = {}
for _, item in ipairs(picked.items) do
	titles[#titles + 1] = item.title
end
assert_equal(titles, {
	"Hold dated",
	"Progress",
	"Hold",
	"Inbox dated",
	"Inbox A",
	"Inbox B",
}, "<leader>ow rows: inbox at the bottom, the rest in the previous order")

-- find_tasks (<leader>oq / oQ) builds its rows the same way.
local query_src = table.concat(vim.fn.readfile("lua/tasknotes/query.lua"), "\n")
assert(query_src:find("sort_last = (config.statuses_last or {})[status_val] == true", 1, true), "find_tasks flags sort_last")

print("tasknotes sort: ok")
