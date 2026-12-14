-- TaskNotes — pure helpers (no Snacks / API at load time).
-- Depends only on config (for the vault path in buffer_to_id).

local config = require("tasknotes.config")

local M = {}

-- Calculates days remaining until a YYYY-MM-DD date.
function M.get_days_until(date_str)
	if not date_str or date_str == "" then
		return nil
	end
	-- Support both YYYY-MM-DD and full ISO strings
	local y, m, d = date_str:match("(%d+)-(%d+)-(%d+)")
	if not y or not m or not d then
		return nil
	end

	local target_time =
		os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 0, min = 0, sec = 0 })
	local now = os.time()
	local diff = os.difftime(target_time, now)
	local days = math.ceil(diff / 86400)
	return days
end

-- The time of day of a timed date ("2026-12-23T16:00" -> "16:00"), or nil
-- for a plain date.
function M.date_time(value)
	if type(value) ~= "string" then
		return nil
	end
	return value:match("^%d%d%d%d%-%d%d%-%d%dT(%d%d:%d%d)")
end

-- A due/scheduled date as shown in the panel and the card: the day, plus
-- the time of day when the date has one ("2026-12-23 16:00"). Nil when
-- empty or missing.
function M.date_text(value)
	if type(value) ~= "string" or value == "" then
		return nil
	end
	local date = value:match("^(%d%d%d%d%-%d%d%-%d%d)")
	if not date then
		return value
	end
	local time = M.date_time(value)
	return time and (date .. " " .. time) or date
end

-- The days-left label of one date, worded as in the pickers and menus,
-- plus its highlight. `kind` is "due" or "scheduled".
-- @return string|nil label (no leading space; nil without a valid date), string highlight group
function M.date_label(kind, date)
	local days = M.get_days_until(date)
	if not days then
		return nil, "Comment"
	end
	if kind == "due" then
		if days == 0 then
			return "(DUE TODAY)", "DiagnosticError"
		elseif days < 0 then
			return string.format("(%dd OVERDUE)", math.abs(days)), "DiagnosticError"
		end
		return string.format("(%dd until due)", days), "Comment"
	end
	if days == 0 then
		return "(Sched: Today)", "DiagnosticWarn"
	elseif days < 0 then
		return string.format("(%dd ago)", math.abs(days)), "Comment"
	end
	return string.format("(%dd until sched)", days), "Comment"
end

-- Renders the due/scheduled suffix for a task row plus the highlight to use.
-- Faithful to the legacy strings; adds an emphasis hl for urgent dates.
-- A valid due date wins over scheduled. A timed date adds its time of day
-- inside the label: "(9d until due · 16:00)".
-- @return string suffix (leading space, or ""), string highlight group
function M.due_info(due, scheduled)
	for _, pair in ipairs({ { "due", due }, { "scheduled", scheduled } }) do
		local label, hl = M.date_label(pair[1], pair[2])
		if label then
			local time = M.date_time(pair[2])
			if time then
				label = label:sub(1, -2) .. " · " .. time .. ")"
			end
			return " " .. label, hl
		end
	end
	return "", "Comment"
end

-- Returns the date used to order a task. A valid due date takes precedence;
-- scheduled is the fallback. Dates are normalized to YYYY-MM-DD so ISO
-- timestamps remain lexicographically sortable.
function M.effective_date(due, scheduled)
	local due_date = type(due) == "string" and due:match("^(%d%d%d%d%-%d%d%-%d%d)")
	if due_date and M.get_days_until(due_date) then
		return due_date
	end

	local scheduled_date = type(scheduled) == "string" and scheduled:match("^(%d%d%d%d%-%d%d%-%d%d)")
	if scheduled_date and M.get_days_until(scheduled_date) then
		return scheduled_date
	end

	return nil
end

-- Orders dates from most urgent (oldest/overdue) to least urgent (furthest away).
-- Undated tasks are placed last; equal dates use the existing item ordering.
-- Rows flagged `sort_last` (config.statuses_last) go below all of that.
function M.compare_task_items(a, b)
	-- Statuses in config.statuses_last (inbox) go below everything else.
	if (a.sort_last or false) ~= (b.sort_last or false) then
		return b.sort_last == true
	end
	if a.sort_date ~= b.sort_date then
		if not a.sort_date then
			return false
		end
		if not b.sort_date then
			return true
		end
		return a.sort_date < b.sort_date
	end
	if a.status_rank ~= b.status_rank then
		return a.status_rank < b.status_rank
	end
	if a.priority_rank ~= b.priority_rank then
		return a.priority_rank < b.priority_rank
	end
	return a.title < b.title
end

-- Converts the current buffer's absolute path to a vault-relative id.
-- Returns (id, abs, vault) on success, (nil, abs, vault) when outside.
function M.buffer_to_id()
	local abs = vim.fs.normalize(vim.fn.expand("%:p"))
	local vault = vim.fs.normalize(config.vault_path)
	-- Plain prefix check (no vim.pesc — that breaks with paths containing . or -)
	local prefix = vault .. "/"
	if abs:sub(1, #prefix) ~= prefix then
		return nil, abs, vault
	end
	return abs:sub(#prefix + 1), abs, vault
end

-- Returns the effective value for a field (patch wins over original).
function M.effective(task, patch, field)
	if patch[field] ~= nil then
		return patch[field]
	end
	return task[field]
end

-- Resolves the picker title for a task. Priority:
--   1. fm.task — string (non-empty)
--   2. fm.task — list, first non-empty string element
--   3. fm.title — string (non-empty)
--   4. filename stem (filepath :t:r)
-- Mirrors the resolution used by cache.notes.parse for the FS-scanned index,
-- so the task index and the whole-vault notes index surface the same title.
-- @param fm table|nil: frontmatter table
-- @param filepath string: absolute path to the .md file (used for fallback)
-- @return string
function M.task_title(fm, filepath)
	local function nonempty(s)
		return type(s) == "string" and s ~= "" and s or nil
	end

	if fm then
		local t = fm.task
		if type(t) == "string" then
			local v = nonempty(t)
			if v then
				return v
			end
		elseif type(t) == "table" then
			for _, v in ipairs(t) do
				local n = nonempty(v)
				if n then
					return n
				end
			end
		end

		local title = fm.title
		if type(title) == "string" then
			local v = nonempty(title)
			if v then
				return v
			end
		end
	end

	return vim.fn.fnamemodify(filepath, ":t:r")
end

-- Renders a frontmatter value (scalar / list / nil) for display.
function M.fmt_field(value)
	if value == nil or value == "" then
		return "none"
	end
	if type(value) == "table" then
		if #value == 0 then
			return "none"
		end
		return table.concat(value, ", ")
	end
	return tostring(value)
end

-- Renders a list value for the query builder ("none" when empty).
function M.fmt_list(t)
	if not t or #t == 0 then
		return "none"
	end
	return table.concat(t, ", ")
end

-- Builds the item list for a 60-day calendar picker.
-- @param current string|nil: currently selected date (renders a marker)
-- @param include_clear boolean: prepend a "Clear" option
function M.build_calendar_items(current, include_clear)
	local day_names = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" }
	local items = {}
	if include_clear then
		table.insert(items, { text = "  [x] Clear", kind = "clear" })
	end
	table.insert(items, { text = "  [+] Custom date (YYYY-MM-DD)...", kind = "custom" })

	local today_ts = os.time()
	for offset = 0, 60 do
		local ts = today_ts + offset * 86400
		local date_str = os.date("%Y-%m-%d", ts)
		local day_name = day_names[tonumber(os.date("%w", ts)) + 1]
		local label
		if offset == 0 then
			label = "Today"
		elseif offset == 1 then
			label = "Tomorrow"
		elseif offset < 7 then
			label = string.format("In %d days", offset)
		elseif offset == 7 then
			label = "Next week"
		elseif offset % 7 == 0 then
			label = string.format("In %d weeks", math.floor(offset / 7))
		else
			label = string.format("+%dd", offset)
		end
		-- current may carry a THH:MM suffix (edit_fields); match on the
		-- date prefix so the day marker still renders.
		local cur_date = current and current:sub(1, 10)
		local marker = (date_str == cur_date) and "● " or "  "
		table.insert(items, {
			text = string.format("%s%s %s — %s", marker, day_name, date_str, label),
			value = date_str,
			kind = "date",
		})
	end
	for i, item in ipairs(items) do
		item.idx = i
	end
	return items
end

-- Builds the item list for the time-of-day picker (Stage 2 of date edit).
-- @param current_time string|nil: currently selected "HH:MM" (renders a marker)
function M.build_time_items(current_time)
	local items = {
		{ text = "  [x] All-day (no time)", kind = "allday" },
		{ text = "  [+] Custom time (HH:MM)...", kind = "custom" },
	}
	-- Full 24h grid in 15-minute steps (00:00 → 23:45); filter by typing.
	for h = 0, 23 do
		for _, m in ipairs({ 0, 15, 30, 45 }) do
			local t = string.format("%02d:%02d", h, m)
			local marker = (t == current_time) and "● " or "  "
			table.insert(items, { text = marker .. t, value = t, kind = "time" })
		end
	end
	for i, item in ipairs(items) do
		item.idx = i
	end
	return items
end

return M
