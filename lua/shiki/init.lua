local M = {}

local defaults = {
  cmd = { "shiki", "lsp", "--stdio" },
  root_markers = { "shiki.toml", ".git" },
  lsp = {
    enabled = true,
    on_attach = nil,
    capabilities = nil,
    settings = nil,
  },
  treesitter = {
    register = true,
    url = "https://github.com/ks250206/tree-sitter-shiki",
    queries = "queries",
  },
  format_on_save = false,
}

M.config = vim.deepcopy(defaults)

local function register_treesitter(ts_opts)
  if not ts_opts or not ts_opts.register then
    return
  end

  local function apply()
    local ok, parsers = pcall(require, "nvim-treesitter.parsers")
    if not ok then
      return
    end
    local entry = {
      install_info = {
        url = ts_opts.url,
        files = { "src/parser.c", "src/scanner.c" },
        queries = ts_opts.queries,
        branch = "main",
      },
      filetype = "shiki",
    }
    if type(parsers.get_parser_configs) == "function" then
      local configs = parsers.get_parser_configs()
      if type(configs) == "table" then
        configs.shiki = entry
      end
    elseif type(parsers) == "table" then
      parsers.shiki = entry
    end
  end

  apply()
  local group = vim.api.nvim_create_augroup("ShikiTreesitter", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "TSUpdate",
    callback = apply,
  })
end

local function setup_lsp(opts)
  if not opts.lsp or not opts.lsp.enabled then
    return
  end

  local lsp_cfg = {
    cmd = opts.cmd,
    filetypes = { "shiki" },
    root_markers = opts.root_markers,
  }
  if opts.lsp.on_attach then
    lsp_cfg.on_attach = opts.lsp.on_attach
  end
  if opts.lsp.capabilities then
    lsp_cfg.capabilities = opts.lsp.capabilities
  end
  if opts.lsp.settings then
    lsp_cfg.settings = opts.lsp.settings
  end

  if vim.fn.has("nvim-0.11") == 1 and vim.lsp and vim.lsp.config and type(vim.lsp.enable) == "function" then
    vim.lsp.config("shiki", lsp_cfg)
    vim.lsp.enable("shiki")
    return
  end

  -- Fallback for Neovim 0.10
  local group = vim.api.nvim_create_augroup("ShikiLsp", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "shiki",
    callback = function(args)
      local root_dir = vim.fs.root(args.buf, opts.root_markers) or vim.fn.getcwd()
      vim.lsp.start({
        name = "shiki",
        cmd = opts.cmd,
        root_dir = root_dir,
        on_attach = opts.lsp.on_attach,
        capabilities = opts.lsp.capabilities,
        settings = opts.lsp.settings,
      })
    end,
  })
end

local function run_shiki_cli(subcommand, extra_args)
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    vim.notify("shiki.nvim: buffer has no file path", vim.log.levels.WARN)
    return
  end

  local bin = (M.config.cmd and M.config.cmd[1]) or "shiki"
  local cmd = { bin, subcommand, file }
  if extra_args then
    for _, arg in ipairs(extra_args) do
      table.insert(cmd, arg)
    end
  end

  vim.system(cmd, { text = true }, function(result)
    vim.schedule(function()
      local out = ((result.stdout or "") .. (result.stderr or "")):gsub("%s+$", "")
      if result.code == 0 then
        vim.notify(out ~= "" and out or ("shiki " .. subcommand .. ": OK"), vim.log.levels.INFO)
      else
        vim.notify(out ~= "" and out or ("shiki " .. subcommand .. " failed (exit " .. tostring(result.code) .. ")"), vim.log.levels.ERROR)
      end
    end)
  end)
end

function M.format(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "shiki" })
  if #clients > 0 then
    vim.lsp.buf.format({ bufnr = bufnr, name = "shiki" })
    return
  end

  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" then
    vim.notify("shiki.nvim: cannot format unnamed buffer without attached LSP", vim.log.levels.WARN)
    return
  end

  local bin = (M.config.cmd and M.config.cmd[1]) or "shiki"
  local res = vim.system({ bin, "fmt", file }, { text = true }):wait()
  if res.code ~= 0 then
    local msg = ((res.stderr or "") .. (res.stdout or "")):gsub("%s+$", "")
    vim.notify(msg ~= "" and msg or "shiki fmt failed", vim.log.levels.ERROR)
    return
  end
  vim.cmd("checktime")
end

function M.restart_lsp()
  local clients = vim.lsp.get_clients({ name = "shiki" })
  for _, client in ipairs(clients) do
    client:stop()
  end
  if vim.lsp and type(vim.lsp.enable) == "function" then
    vim.defer_fn(function()
      vim.lsp.enable("shiki", true)
    end, 200)
  end
end

local function setup_commands()
  vim.api.nvim_create_user_command("ShikiFmt", function()
    M.format(0)
  end, { desc = "Format the current Shiki buffer" })

  vim.api.nvim_create_user_command("ShikiCheck", function()
    run_shiki_cli("check")
  end, { desc = "Run `shiki check` on the current file" })

  vim.api.nvim_create_user_command("ShikiTest", function()
    run_shiki_cli("test")
  end, { desc = "Run `shiki test` on the current file" })

  vim.api.nvim_create_user_command("ShikiRun", function()
    run_shiki_cli("run")
  end, { desc = "Run `shiki run` on the current file" })

  vim.api.nvim_create_user_command("ShikiRestart", function()
    M.restart_lsp()
  end, { desc = "Restart the Shiki LSP client" })
end

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})

  register_treesitter(M.config.treesitter)
  setup_lsp(M.config)
  setup_commands()

  if M.config.format_on_save then
    local group = vim.api.nvim_create_augroup("ShikiFormatOnSave", { clear = true })
    vim.api.nvim_create_autocmd("BufWritePre", {
      group = group,
      pattern = "*.shiki",
      callback = function(args)
        local clients = vim.lsp.get_clients({ bufnr = args.buf, name = "shiki" })
        if #clients > 0 then
          vim.lsp.buf.format({ bufnr = args.buf, name = "shiki", async = false })
        end
      end,
    })
  end
end

return M
