if vim.b.did_ftplugin then
  return
end
vim.b.did_ftplugin = 1

vim.bo.shiftwidth = 2
vim.bo.tabstop = 2
vim.bo.softtabstop = 2
vim.bo.expandtab = true
vim.bo.commentstring = "// %s"
vim.bo.comments = "sO:* -,mO:*  ,exO:*/,s1:/*,mb:*,ex:*/,://"

vim.b.undo_ftplugin = "setlocal shiftwidth< tabstop< softtabstop< expandtab< commentstring< comments<"
