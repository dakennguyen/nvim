local function persist_buffer()
  if vim.bo.buftype == "" then vim.b.bufpersist = 1 end
end

_G.augroup("DeleteUnusedBuffers", {
  { event = "InsertEnter", callback = persist_buffer },
  { event = "OptionSet", pattern = "modified", callback = persist_buffer },
})

vim.api.nvim_create_user_command("DeleteUnusedBuffers", function()
  local curbufnr = vim.api.nvim_get_current_buf()
  local buflist = vim.api.nvim_list_bufs()
  for _, bufnr in ipairs(buflist) do
    if
      vim.bo[bufnr].buflisted
      and bufnr ~= curbufnr
      and vim.bo[bufnr].buftype ~= "terminal"
      and not vim.bo[bufnr].modified
      and vim.b[bufnr].bufpersist ~= 1
    then
      vim.cmd("bd " .. tostring(bufnr))
    end
  end
end, { desc = "Delete unused buffers" })
