" Equation wrappers enter math mode from text, like \ensuremath.
" Use VimTeX's math cluster so nested braces, \text{}, and labels keep their
" normal context rules. Do not consume subsequent arguments as math.
call vimtex#syntax#core#new_arg('texMathZoneCustomEquation', {
      \ 'contains': '@texClusterMath',
      \ })
call vimtex#syntax#core#new_opt('texCustomEquationOpt', {
      \ 'next': 'texMathZoneCustomEquation',
      \ })

syntax match texCmdCustomEquation "\v\\%(eqn|neqn)>"
      \ nextgroup=texMathZoneCustomEquation skipwhite skipnl
syntax match texCmdCustomSubEquation "\v\\%(seqn|seqnat)>"
      \ nextgroup=texCustomEquationOpt,texMathZoneCustomEquation skipwhite skipnl

highlight def link texCmdCustomEquation texCmdMath
highlight def link texCmdCustomSubEquation texCmdMath
highlight def link texCustomEquationOpt texOpt
highlight def link texMathZoneCustomEquation texMathZone
