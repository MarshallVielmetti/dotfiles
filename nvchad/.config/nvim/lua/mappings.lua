require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
-- Preserve jk-to-Escape without making Neovim wait before displaying j.
local pending_j
map("i", "j", function()
  local pos = vim.api.nvim_win_get_cursor(0)
  pending_j = {
    buf = vim.api.nvim_get_current_buf(),
    row = pos[1],
    col = pos[2],
    time = vim.uv.hrtime(),
  }
  return "j"
end, { expr = true, desc = "Insert j immediately" })
map("i", "k", function()
  local previous = pending_j
  pending_j = nil
  local pos = vim.api.nvim_win_get_cursor(0)
  if
    previous
    and previous.buf == vim.api.nvim_get_current_buf()
    and previous.row == pos[1]
    and previous.col + 1 == pos[2]
    and vim.uv.hrtime() - previous.time <= vim.o.timeoutlen * 1000000
    and vim.api.nvim_get_current_line():sub(pos[2], pos[2]) == "j"
  then
    return "<BS><Esc>"
  end
  return "k"
end, { expr = true, desc = "Escape after a recent j, otherwise insert k" })
vim.api.nvim_create_autocmd("InsertLeave", {
  group = vim.api.nvim_create_augroup("ImmediateJkEscape", { clear = true }),
  callback = function()
    pending_j = nil
  end,
})

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
