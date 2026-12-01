-- TaskNotes — configuration (single source of truth)
--
-- This table is the tunable surface. `init.setup(opts)` MUTATES it in place
-- (never replaces it) so every module that did `local config = require(...)`
-- sees the merged values.

local M = {
	vault_path = vim.fn.expand("~/.the-grid/zettelkasten"),
	-- Vaults with their own whole-vault index (<leader>ok / <leader>ot follow
	-- the vault of the current note). Shared with obsidian.nvim's workspaces.
	vaults = vim.tbl_map(function(v)
		return v.path
	end, require("config.vaults").list),
	tasks_folder = "TaskNotes/Tasks",
	api_url = "http://localhost:8080/api",
	-- API auth token. TaskNotes' HTTP API now requires a bearer token (set
	-- in Obsidian's HTTP API settings). This is a private local API on
	-- 127.0.0.1, so the token is committed for convenience. If you ever
	-- expose the API beyond loopback, move this to an env var and remove
	-- from the repo.
	api_token = "dRYfzwv2MqArMWNLFnpjnfg48_pWfDr86tjvoQ8RQEc",
	cache_ttl = 30, -- seconds, applies to local frontmatter cache only
	-- Defaults for NLP-driven create_task when parser doesn't provide them.
	-- Live statuses/priorities are pulled from /api/filter-options.
	default_status = "inbox",
	default_priority = "normal",
	-- Optional override for the pomodoro WORK length (minutes). Left nil so
	-- the TaskNotes plugin uses its own configured length. Breaks are
	-- always server-managed (auto short/long-break), so only work applies.
	pomodoro_minutes = nil,

	-- Row rendering (search pickers). The status GLYPH is user-tunable here;
	-- its COLOR still comes live from /api/filter-options, so custom icons and
	-- live colors coexist. (The API `icon` field is a Lucide *name*, not a
	-- glyph — unusable in a terminal — so this local map replaces it.)
	-- Keys are status `value`s; unmapped statuses fall back to default_icon.
	status_icons = {
		inbox = "",
		["in-progress"] = "",
		["on-hold"] = "󰦖",
		waiting = "",
		done = "",
	},
	default_icon = "●", -- status fallback (universal, no Nerd Font needed)
	priority_icon = "●", -- the priority marker (colored by priority)

	-- Inline task card (TKT-102). Maximum number of subtask rows drawn in
	-- the card; the rest collapse into a "+N more" line.
	card_max_subtasks = 5,

	-- Task info side panel (TKT-103). Width of the right-hand split:
	-- a number below 1 is a share of the editor width (0.5 = 50% of
	-- the columns, kept on resize); 1 or more is a fixed column count.
	panel_width = 0.5,
	-- Height of the top panel (<leader>oI), same rule over the editor
	-- height: 0.25 = 25% of the lines.
	panel_height = 0.25,

	-- Hidden frontmatter (ADR-010). When true, the frontmatter rows of
	-- task notes are concealed (the closing `---` stays visible); toggle
	-- with <leader>oh.
	frontmatter_hidden = true,

	-- Fallback set of status values considered "completed" when the API's
	-- filter-options cache has not been fetched yet (no network allowed on
	-- the render path). Keys are status `value`s.
	completed_statuses = { done = true },

	-- Statuses listed at the bottom of the search pickers (<leader>ow, os,
	-- ok, oq, oQ), below every other task, dated or not. Keys are status
	-- `value`s.
	statuses_last = { inbox = true },

	-- Icon shown next to each task binding in which-key's <leader>o* group.
	-- Single source of truth — change here and all 9 task keymaps pick it up.
	-- Read by init.lua's `bind()` helper, which passes it to `wk.add` (the
	-- `icon` field of `vim.keymap.set` opts is silently ignored by which-key).
	keymap_icon = " ",
}

return M
