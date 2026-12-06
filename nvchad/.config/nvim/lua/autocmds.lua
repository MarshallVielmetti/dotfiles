require "nvchad.autocmds"

-- Use VimTeX alone for TeX highlighting and math-zone detection.
-- NvChad starts Tree-sitter first; stop its redundant highlighter here.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TexSnippetContext", { clear = true }),
  pattern = "tex",
  callback = function(args)
    vim.treesitter.stop(args.buf)
    vim.bo[args.buf].syntax = "tex"
    -- Bound the built-in matching-brace search on every edit/cursor move.
    vim.b[args.buf].matchparen_timeout = 5
    vim.b[args.buf].matchparen_insert_timeout = 5
  end,
})
