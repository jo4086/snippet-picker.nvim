vim.opt.runtimepath:prepend(vim.env.SNIPPET_PICKER_ROOT)
for index = 2, #arg do
  vim.opt.runtimepath:prepend(arg[index])
end
dofile(vim.env.SNIPPET_PICKER_ROOT .. "/tests/" .. arg[1])
