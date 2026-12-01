-- TaskNotes — in-memory caches.
--   M.data / M.keys_index    — task index, API-sourced, TTL-gated (shortcuts).
--   M.vaults[root]           — one whole-vault index per vault, FS-scanned
--                              (<leader>ok drill-down, <leader>ot tags).
-- Module-level state is a singleton via require's module cache — same semantics
-- as the old single closure.

local config = require("tasknotes.config")
local api = require("tasknotes.api")

local M = {}

-- Task index (API-sourced). Used by the shortcut pickers (<leader>os status,
-- <leader>ow tags) that are documented as "task filters".
M.data = {} -- { [filepath] = { fm = table, mtime = number } }
M.keys_index = {} -- { [key] = { [value] = { filepath, ... } } }
M.last_full_scan = 0

-- Bumped on every successful index swap (both ensure() and refresh_async()).
-- Views memoize derived state per generation.
M.generation = 0

-- True while an async refresh is in flight — refresh_async() coalesces
-- concurrent calls into one request.
M.refresh_in_flight = false

-- Builds the task index (data + keys_index) from a task list.
-- Shared by ensure() (sync) and refresh_async() (async) so both paths
-- produce identical indexes for the same payload.
local function build_index(all_tasks)
	local index = {}
	local cache_data = {}

	for _, task in ipairs(all_tasks) do
		-- The API returns metadata flattened in the task object
		local fm = task
		-- Normalize to absolute path
		local filepath = config.vault_path .. "/" .. task.path
		cache_data[filepath] = { fm = fm, mtime = 0 }

		for key, value in pairs(fm) do
			-- Skip non-metadata fields to keep the index clean
			if key ~= "path" and key ~= "id" and key ~= "title" then
				if not index[key] then
					index[key] = {}
				end

				local values = type(value) == "table" and value or { tostring(value) }
				for _, v in ipairs(values) do
					v = tostring(v)
					if v ~= "" then
						if not index[key][v] then
							index[key][v] = {}
						end
						table.insert(index[key][v], filepath)
					end
				end
			end
		end
	end

	return cache_data, index
end

-- Tasks saved from Neovim, by absolute path, kept until the server's
-- task list catches up with them. The PUT answers with the saved task,
-- but GET /tasks may still answer with the previous one for a while:
-- a refresh already in flight when the PUT was sent, or a server index
-- that lags behind its own write. Without this overlay that late answer
-- would put the old values back in the panel and the card.
M.pending = {}

-- True when the server's copy of a task is at least as new as the one
-- saved locally. ISO timestamps from the same server compare as text.
local function caught_up(fetched, saved)
	local a, b = fetched.dateModified, saved.dateModified
	if type(a) ~= "string" or type(b) ~= "string" then
		return true
	end
	return a >= b
end

-- Replaces stale tasks of a fetched list with the locally saved ones,
-- and forgets each saved task once the server has caught up with it
-- or no longer lists it (renamed or deleted): a forgotten save must
-- never come back over a later file at the same path.
local function overlay_pending(all_tasks)
	if next(M.pending) == nil then
		return all_tasks
	end
	local out = {}
	local seen = {}
	for i, task in ipairs(all_tasks) do
		local filepath = config.vault_path .. "/" .. tostring(task.path)
		seen[filepath] = true
		local saved = M.pending[filepath]
		if saved and not caught_up(task, saved) then
			out[i] = saved
		else
			M.pending[filepath] = nil
			out[i] = task
		end
	end
	for filepath in pairs(M.pending) do
		if not seen[filepath] then
			M.pending[filepath] = nil
		end
	end
	return out
end

-- Announces a cache mutation. Every mutation path must fire this
-- (ADR-005) or views go stale silently.
local function fire_refreshed()
	vim.api.nvim_exec_autocmds("User", { pattern = "TaskNotesCacheRefreshed", modeline = false })
end

-- Puts a task the API just saved (the PUT response) into the cache at
-- once and tells the views to re-render. The task stays in the overlay
-- until a task list from the server is at least as new.
function M.apply_task(task)
	if type(task) ~= "table" or type(task.path) ~= "string" then
		return false
	end
	local filepath = config.vault_path .. "/" .. task.path
	M.pending[filepath] = task

	local all_tasks = {}
	for path, entry in pairs(M.data) do
		if path ~= filepath and entry.fm then
			all_tasks[#all_tasks + 1] = entry.fm
		end
	end
	all_tasks[#all_tasks + 1] = task

	local cache_data, index = build_index(all_tasks)
	M.data = cache_data
	M.keys_index = index
	M.generation = M.generation + 1
	fire_refreshed()
	return true
end

-- True when the task index is older than config.cache_ttl.
function M.is_stale()
	return (os.time() - M.last_full_scan) >= config.cache_ttl
end

-- Ensures the task index is fresh by fetching from the API.
function M.ensure()
	if not M.is_stale() then
		return
	end

	local now = os.time()

	local all_tasks = overlay_pending(api.query_tasks(nil) or {})
	local cache_data, index = build_index(all_tasks)

	M.data = cache_data
	M.keys_index = index
	M.last_full_scan = now
	M.generation = M.generation + 1

	fire_refreshed()
end

-- Refreshes the task index asynchronously. Returns immediately — the
-- editor never blocks on the API. Concurrent calls coalesce into a
-- single in-flight request. On success the index is swapped, the
-- generation is bumped and User TaskNotesCacheRefreshed fires exactly
-- once; on failure the old index is kept and no event fires.
function M.refresh_async()
	if M.refresh_in_flight then
		return
	end
	M.refresh_in_flight = true

	-- pcall: a synchronous throw (e.g. plenary missing) must not leave the
	-- in-flight flag set — that would wedge every later refresh.
	local ok = pcall(api.query_tasks_async, function(tasks)
		M.refresh_in_flight = false
		if not tasks then
			-- Keep the previous index; the API is down or the payload was
			-- unusable. Debug-level only — never spam the user.
			vim.notify("TaskNotes: async cache refresh failed", vim.log.levels.DEBUG)
			return
		end

		local cache_data, index = build_index(overlay_pending(tasks))
		M.data = cache_data
		M.keys_index = index
		M.last_full_scan = os.time()
		M.generation = M.generation + 1
		fire_refreshed()
	end)
	if not ok then
		M.refresh_in_flight = false
		vim.notify("TaskNotes: async cache refresh failed", vim.log.levels.DEBUG)
	end

	-- Statuses/priorities (colors, ranks) refresh alongside the tasks so
	-- views can read them from the cache without a blocking request.
	pcall(api.refresh_filter_options_async, function() end)
end

-- Invalidates the cache entry for a single file (after write operations).
function M.invalidate_file(filepath)
	M.data[filepath] = nil
	-- Force index rebuild on next invocation
	M.last_full_scan = 0
end

-- ──────────────────────────────────────────────────────────────────────
-- Whole-vault indexes (<leader>ok frontmatter drill-down, <leader>ot tag
-- browser). One per vault in config.vaults (shared with obsidian.nvim),
-- keyed by the normalized vault root. Each scans the filesystem for
-- frontmatter, lazily on first use, chunked across event-loop ticks; a
-- saved note is re-read on BufWritePost (M.notes.attach), so new tags and
-- keys show up without <leader>or. Distinct from the task index above.
--
-- M.vaults[root] = {
--   root, name,                 -- vault root and its folder name
--   entries = { { idx, path, title, tags, fm, display } },
--   data = { [path] = { fm = table, mtime = 0 } },
--   keys_index = { [key] = { [value] = { path, ... } } },
--   built, building, waiting = { on_done, ... }, dirty = { [path] = true },
-- }
-- ──────────────────────────────────────────────────────────────────────
M.vaults = {}
M.notes = {}

local function normalize(path)
	return (vim.fs.normalize(vim.fn.expand(path)):gsub("/+$", ""))
end

-- The normalized roots of the configured vaults.
function M.vault_roots()
	local roots = {}
	for _, path in ipairs(config.vaults or { config.vault_path }) do
		roots[#roots + 1] = normalize(path)
	end
	return roots
end

-- The vault root that contains `path` (the deepest one), or nil.
function M.vault_root(path)
	if not path or path == "" then
		return nil
	end
	path = normalize(path)
	local best
	for _, root in ipairs(M.vault_roots()) do
		if (path == root or path:sub(1, #root + 1) == root .. "/") and (not best or #root > #best) then
			best = root
		end
	end
	return best
end

-- The vault of the current note; from a non-file buffer (dashboard,
-- panel, picker) the vault of the working directory; else the default.
function M.current_vault()
	local name = vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) or ""
	return M.vault_root(name) or M.vault_root(vim.fn.getcwd()) or normalize(config.vault_path)
end

-- The index of a vault (created empty on first use).
function M.vault_index(root)
	root = normalize(root or config.vault_path)
	local index = M.vaults[root]
	if not index then
		index = {
			root = root,
			name = vim.fn.fnamemodify(root, ":t"),
			entries = {},
			data = {},
			keys_index = {},
			built = false,
			building = false,
			waiting = {},
			dirty = {},
		}
		M.vaults[root] = index
	end
	return index
end

-- Folders left out of the index: syncthing's `.stversions/` (versioned
-- copies would duplicate notes), `.obsidian/` and `Templates/`.
local function indexable_dir(dir)
	return not (dir:find("/.obsidian", 1, true) or dir:find("/.stversions", 1, true) or dir:find("/Templates", 1, true))
end

-- Strips surrounding whitespace and quotes from a YAML scalar token.
function M.notes.clean(s)
	s = (s:gsub("^%s+", ""):gsub("%s+$", ""))
	s = (s:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1"))
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Parses the YAML frontmatter of a note, extracting:
--   - `tags` (block list, inline [..], or scalar)
--   - `title` (from `task:` or `title:`)
--   - the full frontmatter as a flat { [key] = scalar_or_list } table, with
--     values normalized via the same parser used for the keys_index
-- Returns nil when the note has no frontmatter.
--
-- The parser is intentionally lightweight: scalar lines `key: value`,
-- block lists under the last `key:` with empty value, and inline `[a, b]`.
-- It is NOT a full YAML implementation — complex constructs (nested maps,
-- multi-line scalars, anchors) are NOT supported. Good enough for the
-- hand-written frontmatter in this vault.
function M.notes.parse(path)
	local fd = io.open(path, "r")
	if not fd then
		return nil
	end

	local in_fm = false
	local tags, title = {}, nil
	local fm = {} -- full frontmatter table
	local current_block_key = nil -- tracks the key whose block list we are inside
	local lineno = 0

	for line in fd:lines() do
		lineno = lineno + 1
		if lineno == 1 and line ~= "---" then
			break
		end

		if line == "---" then
			if in_fm then
				break
			end
			in_fm = true
		elseif in_fm then
			local handled = false

			-- Are we inside a block list continuation of the previous key?
			if current_block_key then
				local item = line:match("^%s*%-%s*(.+)$")
				if item then
					local t = M.notes.clean(item)
					if t ~= "" then
						if current_block_key == "tags" then
							tags[#tags + 1] = t
						end
						fm[current_block_key] = fm[current_block_key] or {}
						fm[current_block_key][#fm[current_block_key] + 1] = t
					end
					handled = true
				else
					current_block_key = nil
				end
			end

			if not handled then
				local k, v = line:match("^([%w_]+):%s*(.*)$")
				if k then
					if k == "tags" then
						if v == "" then
							current_block_key = "tags"
							fm.tags = fm.tags or {}
						else
							local inner = v:match("^%[(.*)%]$")
							if inner then
								fm.tags = {}
								for t in inner:gmatch("[^,]+") do
									t = M.notes.clean(t)
									if t ~= "" then
										tags[#tags + 1] = t
										fm.tags[#fm.tags + 1] = t
									end
								end
							else
								local t = M.notes.clean(v)
								if t ~= "" then
									tags[#tags + 1] = t
									fm.tags = t
								end
							end
						end
					elseif (k == "task" or k == "title") and not title then
						local t = M.notes.clean(v)
						if t ~= "" then
							title = t
						end
					else
						-- Generic key: scalar, inline list, or start of block list.
						if v == "" then
							current_block_key = k
							fm[k] = fm[k] or {}
						else
							current_block_key = nil
							local inner = v:match("^%[(.*)%]$")
							if inner then
								fm[k] = {}
								for t in inner:gmatch("[^,]+") do
									t = M.notes.clean(t)
									if t ~= "" then
										fm[k][#fm[k] + 1] = t
									end
								end
							else
								local t = M.notes.clean(v)
								fm[k] = (t ~= "") and t or nil
							end
						end
					end
				end
			end
		end
	end

	fd:close()

	-- A note without any frontmatter content is not indexable.
	if next(fm) == nil then
		return nil
	end

	title = title or vim.fn.fnamemodify(path, ":t:r")
	local display = (#tags > 0)
		and string.format("%s  #%s", title, table.concat(tags, " #"))
		or title
	return {
		path = path,
		title = title,
		tags = tags,
		fm = fm,
		display = display,
	}
end

-- Adds a parsed frontmatter to an inverted index: scalar values become
-- single-element lists, list values iterate, empty strings are skipped.
local function index_add(keys_index, filepath, fm)
	for key, value in pairs(fm) do
		keys_index[key] = keys_index[key] or {}
		local values = type(value) == "table" and value or { tostring(value) }
		for _, v in ipairs(values) do
			v = tostring(v)
			if v ~= "" then
				keys_index[key][v] = keys_index[key][v] or {}
				table.insert(keys_index[key][v], filepath)
			end
		end
	end
end

-- Removes every reference to `filepath` from an inverted index.
local function index_remove(keys_index, filepath)
	for key, value_map in pairs(keys_index) do
		for value, paths in pairs(value_map) do
			for i = #paths, 1, -1 do
				if paths[i] == filepath then
					table.remove(paths, i)
				end
			end
			if #paths == 0 then
				value_map[value] = nil
			end
		end
		if next(value_map) == nil then
			keys_index[key] = nil
		end
	end
end

local function sort_entries(entries)
	table.sort(entries, function(a, b)
		return a.title:lower() < b.title:lower()
	end)
	for idx, e in ipairs(entries) do
		e.idx = idx
	end
end

-- Re-reads one note into a built index (or drops it when it no longer
-- has frontmatter or no longer exists).
local function reindex_file(index, path)
	for i = #index.entries, 1, -1 do
		if index.entries[i].path == path then
			table.remove(index.entries, i)
		end
	end
	index.data[path] = nil
	index_remove(index.keys_index, path)
	local e = vim.fn.filereadable(path) == 1 and M.notes.parse(path) or nil
	if e then
		index.entries[#index.entries + 1] = e
		index.data[path] = { fm = e.fm, mtime = 0 }
		index_add(index.keys_index, path, e.fm)
	end
	sort_entries(index.entries)
end

-- Builds a vault's index asynchronously (chunked). on_done() fires when
-- it is ready; calls made while a build runs wait for that same build.
function M.notes.build(on_done, root)
	local index = M.vault_index(root)
	if on_done then
		index.waiting[#index.waiting + 1] = on_done
	end
	if index.building then
		return
	end
	index.building = true

	local files = vim.fs.find(function(name, dir)
		return name:match("%.md$") ~= nil and indexable_dir(dir)
	end, { path = index.root, type = "file", limit = math.huge })

	local entries, data, keys_index = {}, {}, {}
	local i = 1
	local CHUNK = 80

	local function step()
		local stop = math.min(i + CHUNK - 1, #files)
		for j = i, stop do
			local e = M.notes.parse(files[j])
			if e then
				entries[#entries + 1] = e
				data[e.path] = { fm = e.fm, mtime = 0 }
				index_add(keys_index, e.path, e.fm)
			end
		end
		i = stop + 1
		if i <= #files then
			vim.schedule(step)
			return
		end
		sort_entries(entries)
		index.entries, index.data, index.keys_index = entries, data, keys_index
		index.built, index.building = true, false
		-- Notes saved while the scan ran: re-read them now.
		for path in pairs(index.dirty) do
			reindex_file(index, path)
		end
		index.dirty = {}
		local waiting = index.waiting
		index.waiting = {}
		for _, callback in ipairs(waiting) do
			callback()
		end
	end

	step()
end

-- Re-reads a saved note into its vault's index (no-op when the note is
-- outside every vault, in an excluded folder, or the index is not built).
function M.notes.update_file(path)
	if not path or not path:match("%.md$") then
		return
	end
	path = normalize(path)
	local root = M.vault_root(path)
	if not root or not indexable_dir(vim.fn.fnamemodify(path, ":h")) then
		return
	end
	local index = M.vaults[root]
	if not index then
		return
	end
	if index.building then
		index.dirty[path] = true
	elseif index.built then
		reindex_file(index, path)
	end
end

-- Keeps the indexes current: every saved markdown note is re-read.
function M.notes.attach()
	local group = vim.api.nvim_create_augroup("TaskNotesNotesIndex", { clear = true })
	vim.api.nvim_create_autocmd("BufWritePost", {
		group = group,
		pattern = "*.md",
		callback = function(args)
			M.notes.update_file(vim.api.nvim_buf_get_name(args.buf))
		end,
	})
end

-- Forces a complete cache rebuild regardless of TTL.
-- Invalidates the task index (used by <leader>os / <leader>ow), the API
-- caches (filter-options + task paths) and every whole-vault index; the
-- index of the current vault is rebuilt right away, the others on use.
function M.force_refresh()
	M.data = {}
	M.keys_index = {}
	M.last_full_scan = 0
	M.ensure()
	api.invalidate_caches()
	for _, index in pairs(M.vaults) do
		if not index.building then
			index.built = false
		end
	end
	local index = M.vault_index(M.current_vault())
	M.notes.build(function()
		vim.notify(
			string.format("TaskNotes: %s notes index rebuilt (%d notes)", index.name, #index.entries),
			vim.log.levels.INFO
		)
	end, index.root)
	vim.notify("TaskNotes: local + API caches refreshed", vim.log.levels.INFO)
end

return M
