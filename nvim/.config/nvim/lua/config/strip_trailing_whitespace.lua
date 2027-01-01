local M = {}

-- Reloads detach vim-strip-trailing-whitespace's listener but leave its
-- buffer state behind. Remove this workaround once the plugin reattaches
-- on both :edit! and autoread
function M.setup()
  vim.api.nvim_create_autocmd("BufReadPost", {
    callback = function(ev)
      -- Refreshing a location or quickfix list fires BufReadPost without detaching the listener.
      if vim.bo[ev.buf].buftype == "quickfix" then return end
      vim.b[ev.buf].stw_root = nil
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
