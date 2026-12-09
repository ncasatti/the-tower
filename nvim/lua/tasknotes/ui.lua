-- TaskNotes — shared UI: Snacks picker view, color engine, rank tables.
-- Available to every picker (this is the layer that the old single-file
-- layout could not share with pick_file because it was declared too late).

local api = require("tasknotes.api")
local config = require("tasknotes.config")

local M = {}

-- ──────────────────────────────────────────────────────────────────────
-- Shared Snacks picker view: narrow 0.4 preview + <Tab> dive-into-preview
-- (<Esc>/<S-Tab> back). Reused by pick_file (tasks) AND note_search
-- (whole-vault notes) so both render and navigate identically.
-- ──────────────────────────────────────────────────────────────────────
M.picker_view = {
	layout = {
		layout = {
			box = "horizontal",
			width = 0.92,
			height = 0.9,
			{
				box = "vertical",
				border = "rounded",
				title = "{title}",
				title_pos = "center",
				{ win = "input", height = 1, border = "bottom" },
				{ win = "list", border = "none" },
			},
			{ win = "preview", title = "{preview}", border = "rounded", width = 0.4 },
		},
	},
	win = {
		input = {
			keys = {
				["<Tab>"] = { "focus_preview", mode = { "i", "n" } },
			},
		},
		list = {
			keys = {
				["<Tab>"] = "focus_preview",
			},
		},
		preview = {
			keys = {
				["<Esc>"] = "focus_list",
				["<S-Tab>"] = "focus_list",
			},
		},
	},
}

-- ──────────────────────────────────────────────────────────────────────
-- Picker size, chosen each time a picker opens. On a small screen (the
-- notebook: 127x26) Snacks' default float (80% of the editor) cut the
-- tag list short and squeezed the preview, so below either threshold
-- the pickers take the whole editor and the preview gets half of it.
-- Wider and taller screens keep the float layouts.
-- ──────────────────────────────────────────────────────────────────────
M.compact_columns = 140
M.compact_lines = 32

function M.is_compact()
	return vim.o.columns < M.compact_columns or vim.o.lines < M.compact_lines
end

-- A portrait screen (the vertical monitor) is taller than wide. A cell is
-- about twice as tall as wide, so that is fewer columns than 2 x lines.
-- There the preview goes below the list instead of beside it; the list
-- keeps this share of the height.
M.portrait_list_height = 0.35

function M.is_portrait()
	return vim.o.columns < 2 * vim.o.lines
end

-- Layout for a list-only picker (values, keys, options, templates).
-- The "default" preset is pinned: below 120 columns Snacks switches to
-- its "vertical" preset, whose list starts one row too high (under the
-- search separator) when the preview is hidden, so the first row was
-- lost in a narrow pane (herdr with its sidebar).
function M.list_layout()
	local layout = { preset = "default", hidden = { "preview" } }
	if M.is_compact() then
		layout.fullscreen = true
	end
	return layout
end

-- Snacks preview for task rows: a task renders as the info panel
-- (title, properties, checklist, links) instead of the raw note, so it
-- can be read without opening it; any other note falls back to the
-- normal file preview. Rendering reads the cache and the note on disk
-- only, no request.
function M.task_preview(ctx)
	local item = ctx.item or {}
	ctx.preview:reset()
	if item.file and require("tasknotes.panel").render_preview(ctx.buf, item.file) then
		-- No border title: the header row already names the task.
		ctx.preview:set_title(nil)
		ctx.preview:wo({
			number = false,
			relativenumber = false,
			signcolumn = "no",
			cursorline = false,
			wrap = true,
			linebreak = true,
			fillchars = "eob: ",
		})
		return
	end
	return Snacks.picker.preview.file(ctx)
end

-- Layout for a list + preview picker (notes and tasks).
function M.preview_layout()
	local layout = vim.deepcopy(M.picker_view.layout)
	if M.is_portrait() then
		-- Preview below the list, both at the full width.
		local list_box = layout.layout[1]
		list_box.height = M.portrait_list_height
		local preview = layout.layout[2]
		preview.width = nil
		layout.layout.box = "vertical"
	elseif M.is_compact() then
		layout.layout[2].width = 0.5
	end
	if M.is_compact() then
		layout.fullscreen = true
	end
	return layout
end

-- Resolves the filter-options payload used by the rank/color tables.
-- opts.cached_only → read api's TTL cache directly (no HTTP); an empty
-- cache yields nil, which the callers render as empty tables.
local function filter_options(opts)
	if opts and opts.cached_only then
		local cached = api._filter_options_cache
		return cached and cached.data or nil
	end
	return api.get_filter_options()
end

-- ──────────────────────────────────────────────────────────────────────
-- Rank tables for status/priority display order. Sourced from
-- /api/filter-options. Used by pick_file (pickers) and find_tasks (query).
--
-- opts.cached_only reads the already-fetched filter-options cache and
-- never touches the network — renderers use it so drawing a view can't
-- block the editor on an HTTP request (ADR-005). Without the flag the
-- options are fetched exactly as before.
-- ──────────────────────────────────────────────────────────────────────
function M.get_rank_tables(opts)
	local source = filter_options(opts)
	local status_ranks = {}
	local priority_ranks = {}
	if source and source.statuses then
		for i, s in ipairs(source.statuses) do
			status_ranks[s.value] = s.order or i
		end
	end
	if source and source.priorities then
		-- High priority first → invert the natural order
		local n = #source.priorities
		for i, p in ipairs(source.priorities) do
			priority_ranks[p.value] = n - (p.order or i) + 1
		end
	end
	return status_ranks, priority_ranks
end

-- Builds value→color maps for status and priority from /api/filter-options.
-- Mirrors get_rank_tables; colors are hex strings (or nil when unset).
-- Accepts the same opts as get_rank_tables (opts.cached_only).
function M.get_color_tables(opts)
	local source = filter_options(opts)
	local status_colors, priority_colors = {}, {}
	if source and source.statuses then
		for _, s in ipairs(source.statuses) do
			status_colors[s.value] = s.color
		end
	end
	if source and source.priorities then
		for _, p in ipairs(source.priorities) do
			priority_colors[p.value] = p.color
		end
	end
	return status_colors, priority_colors
end

-- Builds value→label maps for status and priority from /api/filter-options.
-- Mirrors get_color_tables; the label is the human-readable one ("In
-- Progress"), the value is the key ("in-progress"). opts.cached_only
-- reads the already-fetched filter-options cache and never touches the
-- network.
function M.get_label_tables(opts)
	local source = filter_options(opts)
	local status_labels, priority_labels = {}, {}
	if source and source.statuses then
		for _, s in ipairs(source.statuses) do
			status_labels[s.value] = s.label or s.value
		end
	end
	if source and source.priorities then
		for _, p in ipairs(source.priorities) do
			priority_labels[p.value] = p.label or p.value
		end
	end
	return status_labels, priority_labels
end

-- Returns the set of status values the API flags as completed
-- (`isCompleted` on /api/filter-options). Used to compute progress over
-- a task's subtasks. opts.cached_only reads the already-fetched cache and
-- never touches the network; without it the options are fetched.
function M.get_completed_statuses(opts)
	local source = filter_options(opts)
	local completed = {}
	if source and source.statuses then
		for _, s in ipairs(source.statuses) do
			if s.isCompleted and s.value then
				completed[s.value] = true
			end
		end
	end
	return completed
end

-- Resolves the status glyph from config.status_icons (user-tunable),
-- falling back to config.default_icon for unmapped statuses.
function M.icon_for_status(value)
	return (value and config.status_icons[value]) or config.default_icon
end

-- ──────────────────────────────────────────────────────────────────────
-- Color engine (live from /api/filter-options colors).
-- ──────────────────────────────────────────────────────────────────────

-- Defines (or refreshes) a vim highlight group for a status/priority color
-- and returns its name. Color is a hex string like "#1029e5".
function M.ensure_color_hl(prefix, value, color)
	if not color then
		return "Normal"
	end
	local name = prefix .. "_" .. value:gsub("[^%w]", "_")
	vim.api.nvim_set_hl(0, name, { fg = color })
	return name
end

-- Builds picker items for a list of filter-option entries
-- (each entry has value/label/color/order/icon/isCompleted).
function M.build_option_items(prefix, options, current)
	local items = {}
	for i, opt in ipairs(options) do
		local marker = (opt.value == current) and "● " or "  "
		local hl = M.ensure_color_hl(prefix, opt.value, opt.color)
		table.insert(items, {
			idx = i,
			text = marker .. opt.label,
			value = opt.value,
			label = opt.label,
			color = opt.color,
			hl = hl,
			order = opt.order or i,
		})
	end
	table.sort(items, function(a, b)
		return (a.order or 99) < (b.order or 99)
	end)
	for i, item in ipairs(items) do
		item.idx = i
	end
	return items
end

-- Snacks format function that colorizes the entire item text using
-- the precomputed hl group on item.hl. Safe with multi-byte markers (●).
function M.color_format(item, _picker)
	return { { item.text, item.hl or "Normal" } }
end

-- Snacks format for task rows: <status icon> <priority dot>  <title> <due>.
-- The icon and both colors are precomputed onto the item at build time
-- (item.icon / status_hl / priority_hl / time_hl) so this stays a pure,
-- per-redraw-cheap renderer that does not touch the API or define hl groups.
function M.task_row_format(item, _picker)
	local out = {
		{ item.icon or config.default_icon, item.status_hl or "Normal" },
		{ " " },
		{ config.priority_icon, item.priority_hl or "Comment" },
		{ "  " },
		{ item.title or item.text or "", "Normal" },
	}
	if item.time_info and item.time_info ~= "" then
		out[#out + 1] = { item.time_info, item.time_hl or "Comment" }
	end
	return out
end

return M
