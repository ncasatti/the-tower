-- The note vaults, shared by obsidian.nvim (its workspaces) and TaskNotes
-- (one whole-vault index per vault for <leader>ok / <leader>ot), so a
-- vault is declared once.
local M = {}

M.zettelkasten = { name = "Zettelkasten", path = vim.fn.expand("~/.the-grid/zettelkasten") }
M.agents = { name = "Agents", path = vim.fn.expand("~/.local/share/the-grid") }

M.list = { M.zettelkasten, M.agents }

return M
