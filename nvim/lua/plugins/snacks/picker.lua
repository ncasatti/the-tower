-- Square borders and a margin around every float picker. Runs each time a
-- picker opens (Snacks calls `layout.config` on the resolved layout), so the
-- margin follows the current screen size. Split layouts (sidebar, ivy) keep
-- the editor edges; they only get the square borders.
local MARGIN_COLS, MARGIN_ROWS = 2, 1

local function square(node)
  if type(node) ~= "table" then
    return
  end
  if node.border == true or node.border == "rounded" then
    node.border = "single"
  end
  for _, child in ipairs(node) do
    square(child)
  end
end

local function frame(layout)
  local box = layout.layout
  if type(box) ~= "table" then
    return layout
  end
  square(box)
  if box.position and box.position ~= "float" then
    return layout
  end
  local tabline = (vim.o.showtabline == 2 or (vim.o.showtabline == 1 and #vim.api.nvim_list_tabpages() > 1)) and 1 or 0
  local rows = vim.o.lines - tabline - vim.o.cmdheight - (vim.o.laststatus == 3 and 1 or 0)
  -- Sizes and limits count the inside of the box, not its own border.
  local border = (box.border and box.border ~= "none") and 2 or 0
  local max_width = vim.o.columns - 2 * MARGIN_COLS - border
  local max_height = rows - 2 * MARGIN_ROWS - border
  if layout.fullscreen then
    -- "Full screen" becomes "as large as the margin allows", centered.
    layout.fullscreen = false
    box.width, box.height = max_width, max_height
  end
  box.max_width = math.min(box.max_width or max_width, max_width)
  box.max_height = math.min(box.max_height or max_height, max_height)
  if box.min_width and box.min_width > max_width then
    box.min_width = max_width
  end
  if box.min_height and box.min_height > max_height then
    box.min_height = max_height
  end
  return layout
end

return {
  enabled = true,
  ui_select = true, -- replace vim.ui.select with Snacks picker (LSP code actions, DAP configs, mason prompts, etc.)
  layout = {
    config = frame,
    reverse = false, -- search bar at top, correct symbol order
    preview = {
      direction = "right", -- preview on the right side
      width = 0.60, -- preview takes 65% of width
    },
    box = "vertical", -- vertical separation
  },
  win = {
    input = {
      keys = {
        ["<C-p>"] = { "toggle_preview", mode = { "n", "i" } },
        -- Close buffer from picker (works in buffer picker)
        ["<C-d>"] = {
          function(picker)
            local item = picker:current()
            if item and item.buf then
              vim.api.nvim_buf_delete(item.buf, { force = false })
              -- Refresh picker after deletion
              picker:update()
            end
          end,
          mode = { "n", "i" },
          desc = "Delete buffer",
        },
      },
    },
  },
}
