local M = {}

local function in_markdown_math()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local row = cursor[1] - 1
  local column = math.max(cursor[2] - 1, 0)

  local ok, parser = pcall(vim.treesitter.get_parser, 0, "markdown")
  if not ok or not parser then
    return false
  end

  parser:parse(true)

  local found_math = false
  parser:for_each_tree(function(tree, language_tree)
    if found_math or language_tree:lang() ~= "markdown_inline" then
      return
    end

    local node = tree:root():named_descendant_for_range(row, column, row, column)
    while node do
      if node:type() == "latex_block" then
        found_math = true
        return
      end
      node = node:parent()
    end
  end)

  return found_math
end

local function detect_math()
  if vim.bo.filetype == "tex" then
    local ok, result = pcall(vim.fn["vimtex#syntax#in_mathzone"])
    return ok and result == 1
  end

  if vim.bo.filetype == "markdown" then
    return in_markdown_math()
  end

  return false
end

-- Completion checks this condition for every snippet. Share one syntax lookup
-- within a completion pass, but invalidate on edits, movement, or mode changes.
local math_context_cache
function M.in_math()
  local buf = vim.api.nvim_get_current_buf()
  local pos = vim.api.nvim_win_get_cursor(0)
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local mode = vim.api.nvim_get_mode().mode
  local ft, syntax = vim.bo[buf].filetype, vim.bo[buf].syntax
  local cache = math_context_cache
  if
    cache
    and cache.buf == buf
    and cache.tick == tick
    and cache.row == pos[1]
    and cache.col == pos[2]
    and cache.mode == mode
    and cache.ft == ft
    and cache.syntax == syntax
  then
    return cache.value
  end

  local value = detect_math()
  if not cache then
    -- Do not retain syntax results across event-loop turns (e.g. syntax reloads).
    vim.schedule(function()
      math_context_cache = nil
    end)
  end
  math_context_cache = {
    buf = buf,
    tick = tick,
    row = pos[1],
    col = pos[2],
    mode = mode,
    ft = ft,
    syntax = syntax,
    value = value,
  }
  return value
end

function M.not_in_math()
  return not M.in_math()
end

function M.snippets()
  local ls = require "luasnip"
  local s = ls.snippet
  local t = ls.text_node
  local i = ls.insert_node
  local fmta = require("luasnip.extras.fmt").fmta
  local math_only = {
    condition = M.in_math,
    show_condition = M.in_math,
  }

  local snippets = {
    s(
      { trig = "inv", name = "inverse", dscr = "Inverse exponent", wordTrig = false },
      { t [[^{-1}]], i(0) },
      math_only
    ),
    s(
      { trig = "_", name = "subscript", dscr = "Braced math subscript", wordTrig = false },
      fmta([[_{<>}<>]], { i(1), i(0) }),
      math_only
    ),
    s({ trig = "RR", name = "real numbers", dscr = "Blackboard-bold real numbers" }, t [[\mathbb{R}]], math_only),
    s({ trig = "EE", name = "expectation", dscr = "Blackboard-bold expectation" }, t [[\mathbb{E}]], math_only),
    s({ trig = "PP", name = "probability", dscr = "Blackboard-bold probability" }, t [[\mathbb{P}]], math_only),
    s({ trig = "xx", name = "bold x", dscr = "Bold math x" }, t [[\mathbf{x}]], math_only),
    s({ trig = "yy", name = "bold y", dscr = "Bold math y" }, t [[\mathbf{y}]], math_only),
    s({ trig = "zz", name = "bold z", dscr = "Bold math z" }, t [[\mathbf{z}]], math_only),
    s({ trig = "uu", name = "bold u", dscr = "Bold math u" }, t [[\mathbf{u}]], math_only),
    s({ trig = "in", name = "set membership", dscr = "LaTeX set-membership relation" }, t [[\in]], math_only),
    s(
      { trig = "\\bmat", name = "bmatrix", dscr = "LaTeX bracketed matrix", wordTrig = false },
      fmta(
        [[
          \begin{bmatrix}
            <>
          \end{bmatrix}<>
        ]],
        { i(1), i(0) }
      ),
      math_only
    ),
    s({ trig = "bf", name = "mathbf", dscr = "Bold math symbol" }, fmta([[\mathbf{<>}<>]], { i(1), i(0) }), math_only),
    s(
      { trig = "frac", name = "fraction", dscr = "LaTeX fraction" },
      fmta([[\frac{<>}{<>}<>]], { i(1), i(2), i(0) }),
      math_only
    ),
  }

  table.insert(
    snippets,
    s({ trig = "rm", name = "mathrm", dscr = "Upright math text" }, fmta([[\mathrm{<>}<>]], { i(1), i(0) }), math_only)
  )

  -- Unary operators: bare triggers leave an editable argument; postfix forms
  -- wrap one letter or a TeX command (e.g. xhat, Ybar, or \alphatilde).
  local wrappers = {
    { "hat", "hat" },
    { "bar", "bar" },
    { "tilde", "tilde" },
    { "vec", "vec" },
    { "dot", "dot" },
    { "ddot", "ddot" },
    { "widehat", "widehat" },
    { "widetilde", "widetilde" },
    { "overline", "overline" },
    { "underline", "underline" },
    { "sqrt", "sqrt" },
    { "cal", "mathcal" },
    { "bb", "mathbb" },
    { "bs", "boldsymbol" },
    { "bf", "mathbf", false }, -- Standalone bf/rm are already defined above.
    { "rm", "mathrm", false },
  }

  for _, wrapper in ipairs(wrappers) do
    local trigger, command = wrapper[1], wrapper[2]
    if wrapper[3] ~= false then
      table.insert(
        snippets,
        s(
          { trig = trigger, name = command, dscr = "Math " .. command, priority = 1100 + 10 * #trigger },
          fmta("\\" .. command .. "{<>}<>", { i(1), i(0) }),
          math_only
        )
      )
    end

    -- Also accept an already typed command without leaving an extra backslash.
    table.insert(
      snippets,
      s(
        { trig = "\\" .. command, name = command .. " argument", priority = 1100 + 10 * #command + 3 },
        fmta("\\" .. command .. "{<>}<>", { i(1), i(0) }),
        math_only
      )
    )

    for operand_index, operand in ipairs { "([A-Za-z])", "(\\[A-Za-z]+)" } do
      table.insert(
        snippets,
        s({
          trig = operand .. trigger,
          regTrig = true,
          wordTrig = true,
          -- Prefer ddot over dot and widehat over hat for TeX-command operands.
          priority = 1100 + 10 * #trigger + operand_index,
          name = "postfix " .. command,
          dscr = "Wrap a letter or TeX command in \\" .. command,
        }, {
          ls.function_node(function(_, snip)
            return "\\" .. command .. "{" .. snip.captures[1] .. "}"
          end, {}),
          i(0),
        }, math_only)
      )
    end
  end

  -- Standard LaTeX uses Latin glyphs for omicron and several Greek capitals.
  -- q = theta, f = phi, c = chi, y = psi, w = omega; uppercase the key for capitals.
  local greek = {
    { "a", "alpha", [[\alpha]], [[\mathrm{A}]] },
    { "b", "beta", [[\beta]], [[\mathrm{B}]] },
    { "g", "gamma", [[\gamma]], [[\Gamma]] },
    { "d", "delta", [[\delta]], [[\Delta]] },
    { "e", "epsilon", [[\epsilon]], [[\mathrm{E}]] },
    { "z", "zeta", [[\zeta]], [[\mathrm{Z}]] },
    { "h", "eta", [[\eta]], [[\mathrm{H}]] },
    { "q", "theta", [[\theta]], [[\Theta]] },
    { "i", "iota", [[\iota]], [[\mathrm{I}]] },
    { "k", "kappa", [[\kappa]], [[\mathrm{K}]] },
    { "l", "lambda", [[\lambda]], [[\Lambda]] },
    { "m", "mu", [[\mu]], [[\mathrm{M}]] },
    { "n", "nu", [[\nu]], [[\mathrm{N}]] },
    { "x", "xi", [[\xi]], [[\Xi]] },
    { "o", "omicron", "o", [[\mathrm{O}]] },
    { "p", "pi", [[\pi]], [[\Pi]] },
    { "r", "rho", [[\rho]], [[\mathrm{P}]] },
    { "s", "sigma", [[\sigma]], [[\Sigma]] },
    { "t", "tau", [[\tau]], [[\mathrm{T}]] },
    { "u", "upsilon", [[\upsilon]], [[\Upsilon]] },
    { "f", "phi", [[\phi]], [[\Phi]] },
    { "c", "chi", [[\chi]], [[\mathrm{X}]] },
    { "y", "psi", [[\psi]], [[\Psi]] },
    { "w", "omega", [[\omega]], [[\Omega]] },
  }

  for _, letter in ipairs(greek) do
    for _, upper in ipairs { false, true } do
      local key = upper and letter[1]:upper() or letter[1]
      local name = (upper and "capital " or "") .. letter[2]
      table.insert(
        snippets,
        s(
          { trig = "@" .. key, name = name, dscr = "Greek " .. name, wordTrig = false },
          t(letter[upper and 4 or 3]),
          math_only
        )
      )
    end
  end

  for code = string.byte "A", string.byte "Z" do
    local letter = string.char(code)
    table.insert(
      snippets,
      s({
        trig = "\\" .. letter .. "cal",
        name = "mathcal " .. letter,
        dscr = "Calligraphic " .. letter,
        wordTrig = false,
      }, t("\\mathcal{" .. letter .. "}"), math_only)
    )
  end

  return snippets
end

return M
