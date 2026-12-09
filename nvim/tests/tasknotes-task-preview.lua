-- The task pickers preview a task as the info panel, not as the note.
--
-- Headless test. plenary.curl is stubbed to error (rendering the preview
-- makes no request, ADR-005) and Snacks.picker.pick is stubbed to
-- capture the picker options. The preview function is then run against
-- a real scratch window, the way Snacks calls it.
--
-- Covered:
--   1. <leader>ow / os / ok (pick_file), oq / oQ (find_tasks) and the
--      notes stage of ot (note_search) use ui.task_preview.
--   2. A task renders the panel rows: title header, Properties with the
--      status, Checklist counts read from the note on disk; no key hints
--      (the panel keys do not work in a preview).
--   3. A note that is not a task falls back to the normal file preview.
--   4. Rendering the preview leaves the panel's own state untouched.
--
-- Run: cd nvim && nvim --headless -u NONE --cmd 'set rtp^=.' -l tests/tasknotes-task-preview.lua

local function assert_true(value, label)
	if not value then
		error(label, 2)
	end
end

local http_calls = 0
local function no_network()
	http_calls = http_calls + 1
	error("network access is not allowed in this test")
end
package.loaded["plenary.curl"] = { get = no_network, post = no_network, put = no_network, delete = no_network }

local config = require("tasknotes.config")
local cache = require("tasknotes.cache")
local ui = require("tasknotes.ui")

ui.get_rank_tables = function()
	return { ["in-progress"] = 1, done = 2 }, { high = 1 }
end

-- A task note and a plain note on disk.
local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local task_path = dir .. "/Task.md"
vim.fn.writefile({
	"---",
	"title: Wait for tekiio",
	"status: in-progress",
	"priority: high",
	"tags: [work]",
	"---",
	"- [ ] one",
	"- [x] two",
}, task_path)
local note_path = dir .. "/Plain.md"
vim.fn.writefile({ "# Just a note", "plain body line" }, note_path)

cache.data = {
	[task_path] = {
		fm = {
			path = task_path,
			title = "Wait for tekiio",
			status = "in-progress",
			priority = "high",
			tags = { "work" },
		},
	},
}
cache.keys_index = { tags = { work = { task_path } } }
cache.last_full_scan = os.time()

-- 1. Which pickers use the task preview ---------------------------------
local picks = {}
local file_previews = 0
_G.Snacks = {
	picker = {
		pick = function(opts)
			picks[#picks + 1] = opts
		end,
		preview = {
			file = function(ctx)
				file_previews = file_previews + 1
				ctx.preview:reset()
				vim.api.nvim_buf_set_lines(ctx.buf, 0, -1, false, vim.fn.readfile(ctx.item.file))
			end,
		},
	},
}

local pickers = require("tasknotes.pickers")
pickers.pick_file("tags", "work", true, "tasks")
assert_true(picks[1].preview == ui.task_preview, "pick_file (ow/os/ok) previews with ui.task_preview")

local function src(path)
	return table.concat(vim.fn.readfile(path), "\n")
end
assert_true(
	src("lua/tasknotes/query.lua"):find("preview = ui.task_preview", 1, true) ~= nil,
	"find_tasks (oq/oQ) previews with ui.task_preview"
)
local _, uses = src("lua/tasknotes/pickers.lua"):gsub("preview = ui%.task_preview", "")
assert_true(uses == 2, "pick_file and the ot notes stage preview tasks (uses: " .. uses .. ")")

-- A Snacks-like preview context over a real window.
local buf = vim.api.nvim_create_buf(false, true)
local win = vim.api.nvim_open_win(buf, false, { relative = "editor", row = 0, col = 0, width = 60, height = 20 })
local function preview_ctx(item)
	local preview = { title = nil }
	function preview:reset()
		self.title = nil
		vim.api.nvim_buf_clear_namespace(buf, -1, 0, -1)
		vim.bo[buf].modifiable = true
		vim.api.nvim_buf_set_lines(buf, 0, -1, false, {})
	end
	function preview:set_title(title)
		self.title = title
	end
	function preview:wo(wo)
		for k, v in pairs(wo) do
			vim.wo[win][k] = v
		end
	end
	return { item = item, preview = preview, buf = buf, win = win }
end

-- 2. A task renders as the panel ----------------------------------------
local panel = require("tasknotes.panel")
local panel_buf, panel_count = panel.buf, panel.render_count
-- Building the picker may fetch the colors; only the preview is measured.
http_calls = 0
local ctx = preview_ctx(picks[1].items[1])
ui.task_preview(ctx)
local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
assert_true(text:find("Wait for tekiio", 1, true) ~= nil, "the preview shows the task title:\n" .. text)
assert_true(text:find("Properties", 1, true) ~= nil, "the preview shows the Properties section:\n" .. text)
assert_true(text:find("Status", 1, true) ~= nil, "the preview shows the status row:\n" .. text)
assert_true(text:find("Checklist", 1, true) ~= nil, "the preview counts the checklist from disk:\n" .. text)
assert_true(text:find("q close", 1, true) == nil, "the preview has no panel key hints:\n" .. text)
assert_true(text:find("plain body", 1, true) == nil and text:find("---", 1, true) == nil, "not the raw note")
ctx.preview.title = "stale title"
ui.task_preview(ctx)
assert_true(
	ctx.preview.title == nil,
	"the preview border has no title (the header row already names the task): " .. vim.inspect(ctx.preview.title)
)
assert_true(#vim.api.nvim_buf_get_extmarks(buf, -1, 0, -1, {}) > 0, "the preview is highlighted")
assert_true(file_previews == 0, "a task does not use the file preview")
assert_true(vim.wo[win].fillchars:find("eob: ", 1, true) ~= nil, "no ~ filler lines below the panel")

-- 4. Panel state untouched ------------------------------------------------
assert_true(panel.buf == panel_buf and panel.render_count == panel_count, "the panel itself is not re-rendered")

-- 3. A plain note falls back to the file preview -------------------------
ui.task_preview(preview_ctx({ file = note_path, text = "Plain" }))
assert_true(file_previews == 1, "a plain note uses the file preview")
assert_true(vim.api.nvim_buf_get_lines(buf, 1, 2, false)[1] == "plain body line", "the plain note is shown as is")

assert_true(http_calls == 0, "the preview made no request")
vim.fn.delete(dir, "rf")
print("tasknotes task preview: ok")
