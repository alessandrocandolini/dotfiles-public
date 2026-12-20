-- Cornelis binds F5 globally to rebuild via Stack, even in standalone mode.
if vim.fn.maparg("<F5>", "n") == ":call nvimhs#compileAndRestart('cornelis')<CR>" then
  vim.keymap.del("n", "<F5>")
end
