-- The TaskNotes key docs match the keys the plugin registers.
--
-- The docs once listed a chord layout (`owk`, `ows`, `owo`, `owq`…) long
-- after the code moved to flat keys (`ok`, `os`, `ow`, `oq`…). This test
-- reads the `bind("<leader>o…")` calls in lua/tasknotes/init.lua and
-- checks both key docs against them.
--
-- Run: cd nvim && nvim --headless -u NONE --cmd 'set rtp^=.' -l tests/tasknotes-docs.lua

local function read(path)
	return table.concat(vim.fn.readfile(path), "\n")
end

local init = read("lua/tasknotes/init.lua")
local keys = {}
for lhs in init:gmatch('bind%("<leader>(o%a+)"') do
	keys[#keys + 1] = lhs
end
assert(#keys >= 10, "found the bind() calls in init.lua: " .. #keys)

local reference = read("docs/tasknotes.md")
local cheatsheet = read("docs/keys/writing.md")
-- Only the TaskNotes section counts: the Obsidian section of the same
-- file lists other plugins' keys under the same prefix.
local section = cheatsheet:match("## TaskNotes.-\n### Task info panel") or ""

local failures = {}
for _, key in ipairs(keys) do
	if not reference:find("| `" .. key .. "` |", 1, true) then
		failures[#failures + 1] = "docs/tasknotes.md keybinding table lacks `" .. key .. "`"
	end
	if not section:find("`<leader>" .. key .. "`", 1, true) then
		failures[#failures + 1] = "docs/keys/writing.md lacks `<leader>" .. key .. "`"
	end
end

-- No key the plugin does not register is documented as a TaskNotes key.
local registered = {}
for _, key in ipairs(keys) do
	registered[key] = true
end
for row in reference:gmatch("\n| `(o%a+)` |") do
	if not registered[row] then
		failures[#failures + 1] = "docs/tasknotes.md documents `" .. row .. "`, which init.lua does not bind"
	end
end
for key in section:gmatch("`<leader>(o%a+)`") do
	if not registered[key] then
		failures[#failures + 1] = "docs/keys/writing.md documents `<leader>" .. key .. "`, which init.lua does not bind"
	end
end

if #failures > 0 then
	error("\n  - " .. table.concat(failures, "\n  - "))
end
print("tasknotes docs: ok")
