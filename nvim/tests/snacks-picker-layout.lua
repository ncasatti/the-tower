-- Snacks pickers: square borders and a margin around the menu.
--
-- Headless test of lua/plugins/snacks/picker.lua against the real Snacks
-- picker. Every float picker (Snacks presets and the TaskNotes layouts)
-- must draw square borders and keep a margin from the screen edges
-- (2 columns, 1 row), on a small and on a large screen.
--
-- Run: cd nvim && nvim --headless -u NONE --cmd 'set rtp^=.' -l tests/snacks-picker-layout.lua

local function assert_true(value, label)
	if not value then
		error(label, 2)
	end
end

local function no_network()
	error("network access is not allowed in this test")
end
package.loaded["plenary.curl"] = { get = no_network, post = no_network, put = no_network, delete = no_network }

local snacks_dir = vim.fn.expand("~/.local/share/nvim/lazy/snacks.nvim")
if vim.fn.isdirectory(snacks_dir) == 0 then
	print("snacks picker layout: ok (skipped: snacks.nvim not found)")
	return
end
vim.opt.rtp:append(snacks_dir)
local picker_config = dofile("lua/plugins/snacks/picker.lua")
require("snacks").setup({ picker = picker_config })
local ui = require("tasknotes.ui")

local ROUND = { ["╭"] = true, ["╮"] = true, ["╯"] = true, ["╰"] = true }

local function open(layout, with_preview)
	local items = {}
	for i = 1, 30 do
		items[i] = { idx = i, text = "item " .. i, preview = { text = "preview " .. i } }
	end
	local picker = Snacks.picker.pick({
		title = "Test",
		items = items,
		format = "text",
		preview = with_preview and "preview" or "none",
		layout = layout,
	})
	vim.wait(500, function()
		return picker.list.win:valid() and #picker.list.items == #items
	end)
	vim.cmd("redraw")
	return picker
end

local function check(label, picker)
	local top, left, bottom, right = math.huge, math.huge, 0, 0
	-- Only this picker's windows: its layout boxes and its widgets.
	local wins = {}
	for _, w in pairs(picker.layout.box_wins) do
		wins[#wins + 1] = w.win
	end
	for _, w in pairs(picker.layout.wins) do
		wins[#wins + 1] = w.win
	end
	for _, win in ipairs(wins) do
		local cfg = win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win) or { relative = "" }
		local buf = cfg.relative ~= "" and vim.api.nvim_win_get_buf(win)
		if buf then
			for _, char in ipairs(type(cfg.border) == "table" and cfg.border or {}) do
				local c = type(char) == "table" and char[1] or char
				assert_true(not ROUND[c], label .. ": a picker window has a rounded corner (" .. vim.bo[buf].filetype .. ")")
			end
			-- The position of a float includes its top/left border.
			local pos = vim.api.nvim_win_get_position(win)
			local border = type(cfg.border) == "table" and cfg.border or {}
			local function side(i)
				local c = border[#border == 8 and i or 1]
				c = type(c) == "table" and c[1] or c
				return (c and c ~= "") and 1 or 0
			end
			top = math.min(top, pos[1])
			left = math.min(left, pos[2])
			bottom = math.max(bottom, pos[1] + side(2) + vim.api.nvim_win_get_height(win) + side(6))
			right = math.max(right, pos[2] + side(8) + vim.api.nvim_win_get_width(win) + side(4))
		end
	end
	assert_true(left >= 2, string.format("%s: 2 free columns on the left (left edge at %d)", label, left))
	assert_true(right <= vim.o.columns - 2, string.format("%s: 2 free columns on the right (right edge at %d of %d)", label, right, vim.o.columns))
	assert_true(top >= 1, string.format("%s: a free row on top (top edge at %d)", label, top))
	assert_true(bottom <= vim.o.lines - 1, string.format("%s: a free row at the bottom (bottom edge at %d of %d)", label, bottom, vim.o.lines))
	picker:close()
end

for _, size in ipairs({ { 127, 26 }, { 101, 27 }, { 200, 50 }, { 95, 60 } }) do
	vim.o.columns, vim.o.lines = size[1], size[2]
	vim.cmd("redraw")
	local s = size[1] .. "x" .. size[2]
	check(s .. " snacks default", open(nil, true))
	check(s .. " snacks select", open({ preset = "select" }, false))
	check(s .. " tasknotes list", open(ui.list_layout(), false))
	check(s .. " tasknotes preview", open(ui.preview_layout(), true))
end

print("snacks picker layout: ok")
