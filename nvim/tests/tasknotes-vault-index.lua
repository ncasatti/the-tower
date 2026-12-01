-- Whole-vault index: one per vault, kept current on save.
--
-- Headless test with two throwaway vaults. plenary.curl is stubbed to
-- error and Snacks.picker.pick is stubbed to capture the items, so no
-- request and no UI happen.
--
-- Covered:
--   1. The vaults come from the shared list (lua/config/vaults.lua) that
--      obsidian.nvim also reads; a path resolves to its vault, a path
--      outside every vault resolves to nil.
--   2. <leader>ok (pick_key) and <leader>ot (note_search) list the keys
--      and tags of the vault of the current note, not of the default
--      vault (the bug: okt in the-grid showed the zettelkasten tags).
--   3. Saving a note updates its vault's index at once: a new tag shows
--      up, a removed one goes away, without <leader>or.
--   4. Two calls while the index is being built both get their callback.
--
-- Run: cd nvim && nvim --headless -u NONE --cmd 'set rtp^=.' -l tests/tasknotes-vault-index.lua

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

-- 1. Shared vault list ------------------------------------------------------
local vaults = require("config.vaults")
assert_true(type(vaults.list) == "table" and #vaults.list >= 2, "config.vaults lists the vaults")
local obsidian_src = table.concat(vim.fn.readfile("lua/plugins/writing/obsidian.lua"), "\n")
assert_true(obsidian_src:find('require("config.vaults")', 1, true) ~= nil, "obsidian.lua reads the shared vault list")

local config = require("tasknotes.config")
local listed = {}
for _, v in ipairs(vaults.list) do
	listed[#listed + 1] = v.path
end
assert_equal(config.vaults, listed, "tasknotes uses the shared vault list")

-- Two throwaway vaults ------------------------------------------------------
local base = vim.fn.tempname()
local A, B = base .. "/zettel", base .. "/grid"
local function write(path, lines)
	vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
	vim.fn.writefile(lines, path)
end
write(A .. "/a1.md", { "---", "title: A one", "tags:", "  - alpha", "kind: book", "---", "body" })
write(B .. "/b1.md", { "---", "title: B one", "tags: [beta, shared]", "type: system", "---", "body" })
write(B .. "/sub/b2.md", { "---", "title: B two", "tags: shared", "---", "body" })
write(B .. "/.stversions/b1~old.md", { "---", "tags: [stale]", "---" })
config.vaults = { A, B }
config.vault_path = A

local cache = require("tasknotes.cache")
assert_equal(cache.vault_root(B .. "/sub/b2.md"), vim.fs.normalize(B), "a note resolves to its vault")
assert_equal(cache.vault_root(A .. "/a1.md"), vim.fs.normalize(A), "a note in the other vault resolves to it")
assert_equal(cache.vault_root(base .. "/elsewhere.md"), nil, "a path outside every vault has no vault")

-- 2. Pickers follow the current note's vault --------------------------------
local picks = {}
_G.Snacks = {
	picker = {
		pick = function(opts)
			picks[#picks + 1] = opts
		end,
	},
}
local pickers = require("tasknotes.pickers")

local function wait_pick(n)
	assert_true(vim.wait(2000, function()
		return #picks >= n
	end), "a picker opened (" .. n .. ")")
	return picks[n]
end

local function values(opts, field)
	local out = {}
	for _, item in ipairs(opts.items) do
		out[#out + 1] = item[field]
	end
	table.sort(out)
	return out
end

vim.cmd("edit " .. vim.fn.fnameescape(B .. "/b1.md"))
pickers.pick_key()
local keys = values(wait_pick(1), "value")
assert_equal(keys, { "tags", "type" }, "ok in the grid vault lists the grid keys only")
assert_true(picks[1].title:find("grid", 1, true) ~= nil, "the key picker names the vault: " .. picks[1].title)

pickers.note_search()
assert_equal(values(wait_pick(2), "tag"), { "beta", "shared" }, "ot in the grid vault lists the grid tags only")

vim.cmd("edit " .. vim.fn.fnameescape(A .. "/a1.md"))
pickers.pick_key()
assert_equal(values(wait_pick(3), "value"), { "kind", "tags" }, "ok in the zettelkasten lists its own keys")

-- 3. Saving a note updates its vault index ----------------------------------
local init_src = table.concat(vim.fn.readfile("lua/tasknotes/init.lua"), "\n")
assert_true(init_src:find("cache.notes.attach()", 1, true) ~= nil, "setup() registers the save hook")
cache.notes.attach()
vim.cmd("edit " .. vim.fn.fnameescape(B .. "/sub/b2.md"))
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "---", "title: B two", "tags: [fresh]", "status: draft", "---", "body" })
vim.cmd("silent write")
pickers.note_search()
assert_equal(values(wait_pick(4), "tag"), { "beta", "fresh", "shared" }, "a saved tag shows up at once")
pickers.pick_key()
assert_equal(values(wait_pick(5), "value"), { "status", "tags", "type" }, "a saved key shows up at once")

vim.api.nvim_buf_set_lines(0, 0, -1, false, { "---", "title: B two", "---", "body" })
vim.cmd("silent write")
pickers.note_search()
assert_equal(values(wait_pick(6), "tag"), { "beta", "shared" }, "a removed tag goes away at once")

-- 4. Concurrent builds -------------------------------------------------------
config.vaults = { A, B, base .. "/third" }
write(base .. "/third/t.md", { "---", "tags: [t]", "---" })
local calls = 0
cache.notes.build(function()
	calls = calls + 1
end, base .. "/third")
cache.notes.build(function()
	calls = calls + 1
end, base .. "/third")
assert_true(vim.wait(2000, function()
	return calls == 2
end), "both callbacks ran (calls: " .. calls .. ")")

vim.fn.delete(base, "rf")
print("tasknotes vault index: ok")
