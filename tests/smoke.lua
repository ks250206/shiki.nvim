-- Headless smoke test for shiki.nvim
local ok, err = pcall(function()
  vim.opt.rtp:prepend(vim.fn.getcwd())
  vim.cmd("filetype plugin indent on")

  -- 1. Load ftdetect & check .shiki filetype detection
  vim.cmd("runtime! ftdetect/*.lua")
  local ft = vim.filetype.match({ filename = "example.shiki" })
  assert(ft == "shiki", "expected filetype 'shiki', got: " .. tostring(ft))

  -- 2. Verify native Neovim 0.11+ lsp/shiki.lua spec
  local lsp_spec = dofile(vim.fn.getcwd() .. "/lsp/shiki.lua")
  assert(type(lsp_spec) == "table", "lsp/shiki.lua must return a table")
  assert(lsp_spec.cmd[1] == "shiki" and lsp_spec.cmd[2] == "lsp" and lsp_spec.cmd[3] == "--stdio", "unexpected lsp cmd")
  assert(lsp_spec.filetypes[1] == "shiki", "unexpected lsp filetypes")

  -- 3. Verify setup() registers commands and configures LSP without errors
  local shiki = require("shiki")
  shiki.setup({
    lsp = { enabled = true },
    treesitter = { register = true },
    format_on_save = false,
  })

  if vim.lsp and type(vim.lsp.is_enabled) == "function" then
    assert(vim.lsp.is_enabled("shiki"), "expected shiki LSP to be enabled")
    -- Avoid spawning missing `shiki` binary in CI environments without CLI installed
    if vim.fn.executable("shiki") == 0 then
      vim.lsp.enable("shiki", false)
    end
  end

  for _, cmd_name in ipairs({ "ShikiFmt", "ShikiCheck", "ShikiTest", "ShikiRun", "ShikiRestart" }) do
    assert(vim.fn.exists(":" .. cmd_name) == 2, "missing user command :" .. cmd_name)
  end

  -- 4. Open a buffer with .shiki extension and check ftplugin + fallback syntax
  vim.cmd("enew")
  vim.api.nvim_buf_set_name(0, "test_smoke.shiki")
  vim.cmd("setfiletype shiki")
  assert(vim.bo.filetype == "shiki", "buffer filetype mismatch")
  assert(vim.bo.shiftwidth == 2, "expected shiftwidth=2, got: " .. tostring(vim.bo.shiftwidth))
  assert(vim.bo.commentstring == "// %s", "expected commentstring '// %s'")

  vim.cmd("syntax on")
  assert(vim.b.current_syntax == "shiki", "expected fallback syntax 'shiki'")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { [[let s = f"{a.or("?")} {{x}}" linear]] })
  local function group(col)
    return vim.fn.synIDattr(vim.fn.synID(1, col, 1), "name")
  end
  local line = vim.api.nvim_get_current_line()
  assert(group(9) == "shikiFormatString", "f-string prefix: " .. group(9))
  assert(group(line:find("?", 1, true)) == "shikiString", "nested string in interpolation")
  assert(group(line:find("{{", 1, true)) == "shikiFormatBrace", "escaped brace")
  assert(group(#line) == "shikiKeyword", "keyword after f-string: " .. group(#line))
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { [[trait Handler[effect e] { async fn run() { fetch().await? } }]] })
  local line2 = vim.api.nvim_get_current_line()
  assert(group(line2:find("effect", 1, true)) == "shikiKeyword", "effect param keyword: " .. group(line2:find("effect", 1, true)))
  assert(group(line2:find("await", 1, true)) == "shikiAsync", "postfix .await keyword: " .. group(line2:find("await", 1, true)))
end)

if not ok then
  io.stderr:write("shiki.nvim smoke test FAILED: " .. tostring(err) .. "\n")
  vim.cmd("cquit 1")
end

print("shiki.nvim smoke test PASSED")
vim.cmd("qall!")
