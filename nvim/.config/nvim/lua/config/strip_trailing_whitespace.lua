local M = {}

-- Reloads detach vim-strip-trailing-whitespace's listener but leave its
-- buffer state behind. Remove this workaround once the plugin reattaches
-- on both :edit! and autoread
function M.setup()
  vim.api.nvim_create_autocmd("BufReadPost", {
    callback = function()
      vim.b.stw_root = nil
    end,
  })

  vim.api.nvim_create_autocmd("FileChangedShellPost", {
    callback = function()
      if vim.b.stw_count == nil then return end
      vim.api.nvim_exec_autocmds("BufEnter", {
        group = "strip_trailing_whitespace",
        modeline = false,
      })
    end,
  })
end

return M
