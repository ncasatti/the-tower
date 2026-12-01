-- TaskNotes pickers size themselves to the screen.
--
-- Headless contract test against the real Snacks picker. plenary.curl is
-- stubbed to error, so any request fails the test loudly.
--
-- Covered:
--   1. On a small screen (the notebook: 127x26) a list picker takes the
--      whole editor and shows every row of an 18-item list (the tag list
--      of <leader>ow); with Snacks' default 80% float it showed 16.
--   2. On the same screen the list + preview picker takes the whole
--      editor and gives the preview half of the width.
--   3. On a large screen (200x50) both keep the previous float layout.
--   5. On a portrait screen (taller than wide: 95x60, the vertical
--      monitor) the preview goes below the list, at the editor width.
--   4. No TaskNotes picker hard-codes its layout: every one goes through
--      ui.list_layout() / ui.preview_layout().
--
-- Run: cd nvim && nvim --headless -u NONE --cmd 'set rtp^=.' -l tests/tasknotes-picker-layout.lua

local function assert_equal(actual, expected, label)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, vim.inspect(expected), vim.inspect(actual)), 2)
	end
end

local function assert_true(value, label)
	if not value then
		error(label .. ": expected true, got " .. vim.inspect(value), 2)
	end
end

local function no_network()
	error("network access is not allowed in this test")
end
package.loaded["plenary.curl"] = { get = no_network, post = no_network, put = no_network, delete = no_network }

local function load_snacks()
	local ok, mod = pcall(require, "snacks")
	if ok then
		return mod
	end
	for _, dir in ipairs({
		vim.fn.expand("~/.local/share/nvim/lazy/snacks.nvim"),
		vim.fn.expand("~/.local/share/nvim/site/pack/lazy/opt/snacks.nvim"),
	}) do
		if vim.fn.isdirectory(dir) == 1 then
			vim.opt.rtp:append(dir)
			local ok2, mod2 = pcall(require, "snacks")
			if ok2 then
				return mod2
			end
		end
	end
	return nil
end

local ui = require("tasknotes.ui")

-- ──────────────────────────────────────────────────────────────────────
-- 4. No hard-coded layouts (runs without Snacks)
-- ──────────────────────────────────────────────────────────────────────
for _, file in ipairs(vim.fn.glob("lua/tasknotes/*.lua", false, true)) do
	-- ui.lua defines the helpers, so it is the one file allowed the literal.
	local src = file:match("/ui%.lua$") and "" or nil
	src = src or table.concat(vim.fn.readfile(file), "\n")
	assert_true(src:find('layout = { hidden = { "preview" } }', 1, true) == nil, file .. " uses ui.list_layout()")
	assert_true(src:find("layout = ui.picker_view.layout", 1, true) == nil, file .. " uses ui.preview_layout()")
end

local snacks = load_snacks()
if not snacks then
	print("tasknotes picker layout: ok (window checks skipped: snacks.nvim not found)")
	return
end
snacks.setup({ picker = { enabled = true } })

local TAGS = {
	"book", "calendar", "finances", "home", "learning", "log", "people", "people/dani", "project",
	"project-backlog", "project-old", "projects-backlog", "ref", "reflection", "routine", "system",
	"task", "work",
}

local function open(layout, with_preview)
	local items = {}
	for i, tag in ipairs(TAGS) do
		items[i] = { idx = i, text = tag .. " (1 files)", preview = { text = "preview " .. tag } }
	end
	local picker = Snacks.picker.pick({
		title = "Values for: tags",
		items = items,
		format = "text",
		preview = with_preview and "preview" or "none",
		layout = layout,
	})
	vim.wait(500, function()
		return picker.list.win:valid() and #picker.list.items == #TAGS
	end)
	vim.cmd("redraw")
	return picker
end

local function visible_rows(picker)
	local win = picker.list.win.win
	return vim.api.nvim_win_get_height(win), vim.api.nvim_win_get_width(win)
end

local function screen(columns, lines)
	vim.o.columns = columns
	vim.o.lines = lines
	vim.cmd("redraw")
end

-- ──────────────────────────────────────────────────────────────────────
-- 1. Small screen: the list picker shows the whole tag list
-- ──────────────────────────────────────────────────────────────────────
screen(127, 26)
local picker = open(ui.list_layout(), false)
local height, width = visible_rows(picker)
assert_true(height >= #TAGS, string.format("127x26: the list shows all %d tags (rows: %d)", #TAGS, height))
assert_true(width >= 120, "127x26: the list takes the editor width (" .. width .. ")")
picker:close()

-- 1b. Narrow pane (herdr with its sidebar: 101x27, below Snacks' 120
--     columns): the first row sits below the search box, not under its
--     separator. Snacks' "vertical" preset put the list one row too high
--     and hid the first tag.
for _, size in ipairs({ { 101, 27 }, { 90, 24 } }) do
	screen(size[1], size[2])
	local label = size[1] .. "x" .. size[2]
	for _, case in ipairs({ { "list", ui.list_layout, false }, { "preview", ui.preview_layout, true } }) do
		picker = open(case[2](), case[3])
		local input_row = vim.api.nvim_win_get_position(picker.input.win.win)[1]
		local list_row = vim.api.nvim_win_get_position(picker.list.win.win)[1]
		assert_equal(list_row, input_row + 2, label .. " " .. case[1] .. ": the list starts below the search separator")
		local list_height = vim.api.nvim_win_get_height(picker.list.win.win)
		assert_true(list_row + list_height <= vim.o.lines, label .. " " .. case[1] .. ": the list fits the screen")
		picker:close()
	end
end
screen(127, 26)

-- ──────────────────────────────────────────────────────────────────────
-- 2. Small screen: the preview gets half of the width
-- ──────────────────────────────────────────────────────────────────────
picker = open(ui.preview_layout(), true)
local preview_width = vim.api.nvim_win_get_width(picker.preview.win.win)
local _, list_width = visible_rows(picker)
assert_true(preview_width >= 55, "127x26: the preview is about half the editor (" .. preview_width .. ")")
assert_true(list_width >= 55, "127x26: the list keeps about half the editor (" .. list_width .. ")")
picker:close()

-- ──────────────────────────────────────────────────────────────────────
-- 5. Portrait screen: the preview sits below the list
-- ──────────────────────────────────────────────────────────────────────
for _, size in ipairs({ { 95, 60 }, { 150, 90 } }) do
	screen(size[1], size[2])
	local label = size[1] .. "x" .. size[2]
	picker = open(ui.preview_layout(), true)
	local list_win, preview_win = picker.list.win.win, picker.preview.win.win
	local list_pos = vim.api.nvim_win_get_position(list_win)
	local preview_pos = vim.api.nvim_win_get_position(preview_win)
	assert_true(preview_pos[1] > list_pos[1] + vim.api.nvim_win_get_height(list_win), label .. ": the preview is below the list")
	assert_true(
		math.abs(vim.api.nvim_win_get_width(preview_win) - vim.api.nvim_win_get_width(list_win)) <= 2,
		label .. ": the preview spans the list width"
	)
	assert_true(
		vim.api.nvim_win_get_height(preview_win) > vim.api.nvim_win_get_height(list_win),
		label .. ": the preview gets most of the height"
	)
	picker:close()
end

-- The notebook (landscape) keeps the preview on the right.
screen(127, 26)
picker = open(ui.preview_layout(), true)
assert_true(
	vim.api.nvim_win_get_position(picker.preview.win.win)[1] < vim.api.nvim_win_get_position(picker.list.win.win)[1]
		and vim.api.nvim_win_get_position(picker.preview.win.win)[2] > vim.api.nvim_win_get_position(picker.list.win.win)[2],
	"127x26: the preview stays beside the list"
)
picker:close()

-- ──────────────────────────────────────────────────────────────────────
-- 3. Large screen: the float layouts stay as they were
-- ──────────────────────────────────────────────────────────────────────
screen(200, 50)
picker = open(ui.list_layout(), false)
_, width = visible_rows(picker)
assert_true(width < 190, "200x50: the list picker stays a centered float (" .. width .. ")")
picker:close()

picker = open(ui.picker_view.layout, true)
local old_preview_width = vim.api.nvim_win_get_width(picker.preview.win.win)
picker:close()
picker = open(ui.preview_layout(), true)
preview_width = vim.api.nvim_win_get_width(picker.preview.win.win)
assert_equal(preview_width, old_preview_width, "200x50: the preview keeps the previous width")
picker:close()

print("tasknotes picker layout: ok")
