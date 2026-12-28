" Fallback Vim syntax highlighting for Shiki (used when Tree-sitter is not installed).
if exists("b:current_syntax")
  finish
endif

syn keyword shikiKeyword module import as pub const type newtype struct enum trait impl
syn keyword shikiKeyword effect effects extern macro fn let mut local affine dyn where
syn keyword shikiKeyword use defer errdefer comptime assert requires ensures decreases invariant
syn keyword shikiKeyword theorem axiom by exact apply trans rfl symm simp forall exists
syn keyword shikiKeyword derive attributes linear once
syn keyword shikiConditional if else match
syn keyword shikiRepeat for in while loop break continue
syn keyword shikiReturn return yield
syn keyword shikiAsync async await generator ghost lemma
syn keyword shikiBoolean true false
syn keyword shikiBuiltinVar self result

syn keyword shikiType Int I8 I16 I32 I64 I128 U8 U16 U32 U64 U128 F16 BF16 F32 F64
syn keyword shikiType Bool Char String Unit Never Self
syn keyword shikiType Array Option Result Map Set Deque Iterator Cell Slice StrView Bytes Nat Fin Matrix Tensor
syn keyword shikiEffect Async Clock Console Database Environment FileSystem LLM Network Process Random Serial State Unsafe

syn match shikiAttribute /@[A-Za-z_][A-Za-z0-9_]*/
syn match shikiHole /?[A-Za-z_][A-Za-z0-9_]*/
syn match shikiLabel /'[A-Za-z_][A-Za-z0-9_]*/
syn match shikiTypeName /\<[A-Z][A-Za-z0-9_]*\>/
syn match shikiFunction /\<[a-z_][A-Za-z0-9_]*\>\ze\s*(/
syn match shikiNumber /\<\(0[xX][0-9a-fA-F_]\+\|0[oO][0-7_]\+\|0[bB][01_]\+\|[0-9][0-9_]*\(\.[0-9][0-9_]*\)\?\([eE][+-]\?[0-9][0-9_]*\)\?\)\([iu]\(8\|16\|32\|64\|128\)\|bf16\|f\(16\|32\|64\)\)\?\>/

syn match shikiEscape contained /\\\([nrt0\\'"$]\|u{[0-9a-fA-F]\+}\)/
syn region shikiInterpolation contained matchgroup=shikiDelimiter start=/{/ end=/}/ contains=shikiString,shikiChar,shikiNumber,shikiFunction,shikiTypeName,shikiInterpolation
syn match shikiFormatBrace contained /{{\|}}/
syn region shikiString start=/"/ skip=/\\./ end=/"/ contains=shikiEscape
syn region shikiMultilineString start=/"""/ skip=/\\./ end=/"""/ contains=shikiEscape
syn region shikiRawString start=/\<r\z(#*\)"/ end=/"\z1/
syn region shikiFormatString start=/\<f"/ skip=/\\./ end=/"/ contains=shikiEscape,shikiFormatBrace,shikiInterpolation
syn match shikiChar /'\([^'\\\n]\|\\\(.\|u{[0-9a-fA-F]\+}\)\)'/

syn match shikiLineComment /\/\/.*$/
syn region shikiBlockComment start=+/\*+ end=+\*/+ contains=shikiBlockComment

hi def link shikiKeyword Keyword
hi def link shikiConditional Conditional
hi def link shikiRepeat Repeat
hi def link shikiReturn Keyword
hi def link shikiAsync Keyword
hi def link shikiBoolean Boolean
hi def link shikiBuiltinVar Special
hi def link shikiType Type
hi def link shikiEffect Type
hi def link shikiTypeName Type
hi def link shikiAttribute PreProc
hi def link shikiHole Special
hi def link shikiLabel Label
hi def link shikiFunction Function
hi def link shikiNumber Number
hi def link shikiEscape SpecialChar
hi def link shikiString String
hi def link shikiMultilineString String
hi def link shikiRawString String
hi def link shikiChar Character
hi def link shikiFormatString String
hi def link shikiFormatBrace SpecialChar
hi def link shikiDelimiter Special
hi def link shikiLineComment Comment
hi def link shikiBlockComment Comment

let b:current_syntax = "shiki"
