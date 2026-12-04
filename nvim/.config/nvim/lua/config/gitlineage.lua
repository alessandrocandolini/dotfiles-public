local M = {}

function M.setup()
  require("gitlineage").setup({
    split = "horizontal",
    keymap = "<leader>gl",
    keys = {
      close = false,
      next_commit = "]c",
      prev_commit = "[c",
      yank_commit = false,
      open_diff = false,
    },
  })
end

return M
