-- A due or scheduled date with a time of day shows the time.
--
-- TaskNotes stores a timed date as `2026-12-23T16:00`; the panel, the
-- card and the search rows used to cut it to the day.
--
-- Covered:
--   1. util.date_text keeps the time ("2026-12-23 16:00"), a plain date
--      stays as is, a missing one is nil.
--   2. The search rows (util.due_info) add the time to the days-left
--      label; a plain date keeps the previous wording.
--   3. The panel (and the picker preview) shows the time in Scheduled,
--      Due and the subtask rows; the card meta line uses util.date_text.
--
-- Run: cd nvim && nvim --headless -u NONE --cmd 'set rtp^=.' -l tests/tasknotes-date-time.lua

local function assert_equal(actual, expected, label)
	if not vim.deep_equal(actual, expected) then
		error(string.format("%s: expected %s, got %s", label, vim.inspect(expected), vim.inspect(actual)), 2)
	end
end

local function assert_true(value, label)
	if not value then
		error(label, 2)
	end
end

local function no_network()
	error("network access is not allowed in this test")
end
package.loaded["plenary.curl"] = { get = no_network, post = no_network, put = no_network, delete = no_network }

local util = require("tasknotes.util")

-- 1. date_text ---------------------------------------------------------------
assert_equal(util.date_text("2026-12-23T16:00"), "2026-12-23 16:00", "a timed date keeps its time")
assert_equal(util.date_text("2026-12-23T09:05:00"), "2026-12-23 09:05", "seconds are dropped")
assert_equal(util.date_text("2026-12-23"), "2026-12-23", "a plain date stays as is")
assert_equal(util.date_text(""), nil, "an empty date is nil")
assert_equal(util.date_text(nil), nil, "a missing date is nil")

-- 2. Search rows ---------------------------------------------------------------
local today = os.date("%Y-%m-%d")
local in9 = os.date("%Y-%m-%d", os.time() + 9 * 86400 + 3600)
local ago2 = os.date("%Y-%m-%d", os.time() - 2 * 86400)
assert_equal(util.due_info(in9 .. "T16:00", nil), " (9d until due · 16:00)", "due ahead with time")
assert_equal(util.due_info(today .. "T16:00", nil), " (DUE TODAY · 16:00)", "due today with time")
assert_equal(util.due_info(ago2 .. "T08:30", nil), " (2d OVERDUE · 08:30)", "overdue with time")
assert_equal(util.due_info(nil, today .. "T09:00"), " (Sched: Today · 09:00)", "scheduled today with time")
assert_equal(util.due_info(nil, today), " (Sched: Today)", "a plain date keeps the old label")
assert_equal(util.due_info(in9, nil), " (9d until due)", "a plain due keeps the old label")

-- 3. Panel and card -----------------------------------------------------------
local card_src = table.concat(vim.fn.readfile("lua/tasknotes/card.lua"), "\n")
assert_true(card_src:find("util.date_text(pair[3])", 1, true) ~= nil, "the card meta line uses util.date_text")

local cache = require("tasknotes.cache")
local ui = require("tasknotes.ui")
ui.get_rank_tables = function()
	return { waiting = 1 }, { normal = 1 }
end
local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local task_path, sub_path = dir .. "/Task.md", dir .. "/Sub.md"
vim.fn.writefile({ "---", "title: Turno", "due: 2026-12-23T16:00", "---" }, task_path)
vim.fn.writefile({ "---", "title: Sub", "projects: ['[[Task]]']", "---" }, sub_path)
cache.data = {
	[task_path] = {
		fm = {
			path = task_path,
			title = "Turno",
			status = "waiting",
			due = "2026-12-23T16:00",
			scheduled = "2026-12-20T09:30",
		},
	},
	[sub_path] = {
		fm = {
			path = sub_path,
			title = "Sub",
			status = "waiting",
			projects = { "[[Task]]" },
			due = "2026-12-22T11:15",
		},
	},
}
cache.last_full_scan = os.time()

local buf = vim.api.nvim_create_buf(false, true)
assert_true(require("tasknotes.panel").render_preview(buf, task_path), "the task renders")
local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
assert_true(text:find("2026-12-23 16:00", 1, true) ~= nil, "the panel Due shows the time:\n" .. text)
assert_true(text:find("2026-12-20 09:30", 1, true) ~= nil, "the panel Scheduled shows the time:\n" .. text)
local panel_src = table.concat(vim.fn.readfile("lua/tasknotes/panel.lua"), "\n")
assert_true(
	panel_src:find("util.date_text(sub.due)", 1, true) ~= nil,
	"the panel subtask rows use util.date_text"
)

vim.fn.delete(dir, "rf")
print("tasknotes date time: ok")
