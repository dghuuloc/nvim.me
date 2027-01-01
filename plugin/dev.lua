-- ============================================================================
-- Local Plugin Development
--
-- Automatically load personal plugin repositories from:
--   %LOCALAPPDATA%/dev/
--
-- Example:
--   %LOCALAPPDATA%/
--   ├── dev/
--   │   └── user-plugin.nvim/
--   └── nvim/
--       └── plugin/
--           └── dev.lua
-- ============================================================================

local local_app_data = vim.env.LOCALAPPDATA

if not local_app_data or local_app_data == "" then
  vim.notify(
    "LOCALAPPDATA environment variable is not available.",
    vim.log.levels.ERROR
  )
  return
end

local dev_dir = vim.fs.joinpath(local_app_data, "dev")

local plugins = {
  eirvoss = {
    enabled = true,
    path = vim.fs.joinpath(dev_dir, "eirvoss.nvim"),
  },

  -- Add other personal plugins here.
  -- helpy = {
  --   enabled = true,
  --   path = vim.fs.joinpath(dev_dir, "helpy.nvim"),
  -- },
}

for name, plugin in pairs(plugins) do
  if plugin.enabled then
    local path = vim.fs.normalize(plugin.path)

    if vim.fn.isdirectory(path) == 1 then
      vim.opt.runtimepath:prepend(path)

      -- vim.notify(
      --   ("Loaded local development plugin: %s"):format(name),
      --   vim.log.levels.INFO
      -- )
    else
      vim.notify(
        ("Development plugin directory not found: %s"):format(path),
        vim.log.levels.WARN
      )
    end
  end
end
