-- Small helpers shared by the Lua modules (replaces hyprlang `$var` / `source =`).
local M = {}

M.home = os.getenv("HOME") or ""

-- Directory that holds the user scripts (was `$scripts` / `$scriptsDir`).
M.scripts = M.home .. "/.config/hypr/scripts"

-- require() a module only when it exists on package.path. A module that exists
-- but fails to load still raises (a typo must not be silenced).
function M.optional_module(name)
  if package.searchpath(name, package.path) then
    return require(name)
  end
  return nil
end

-- dofile() a file only when it exists. Syntax/runtime errors still raise.
function M.optional_file(path)
  local f = io.open(path, "r")
  if f then
    f:close()
    return dofile(path)
  end
  return nil
end

return M
