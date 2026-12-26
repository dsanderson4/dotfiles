 return {
  "seblj/roslyn.nvim",
  ft = "cs",
  dependencies = {
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    -- roslyn.nvim only remembers the `:Roslyn target` choice for the current
    -- session (in vim.g). Persist it per solution directory instead, so a
    -- folder with several solutions doesn't prompt on every start.
    local state_file = vim.fs.joinpath(vim.fn.stdpath("data"), "roslyn-targets.json")

    local function read_state()
      local f = io.open(state_file, "r")
      if not f then return {} end
      local ok, data = pcall(vim.json.decode, f:read("*a"))
      f:close()
      return ok and type(data) == "table" and data or {}
    end

    local function key(path)
      return vim.fs.normalize(path):lower()
    end

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("dsa-roslyn-remember-target", { clear = true }),
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client or client.name ~= "roslyn" then return end
        local target = require("roslyn.store").get(client.id)
        if not target then return end
        local state = read_state()
        if state[key(vim.fs.dirname(target))] == target then return end
        state[key(vim.fs.dirname(target))] = target
        local f = io.open(state_file, "w")
        if f then
          f:write(vim.json.encode(state))
          f:close()
        end
      end,
    })

    require("roslyn").setup({
      -- With several candidate solutions, reuse the one last picked in that
      -- directory; returning nil falls back to the usual prompt.
      choose_target = function(targets)
        local state = read_state()
        for _, t in ipairs(targets) do
          if state[key(vim.fs.dirname(t))] and key(state[key(vim.fs.dirname(t))]) == key(t) then
            return t
          end
        end
      end,

      -- If Mason installs the server, this may not be needed.
      -- If you installed Roslyn manually via easy-dotnet's checkhealth command,
      -- point this at the same binary:
      -- exe = "path/to/Microsoft.CodeAnalysis.LanguageServer",

      -- When multiple .sln files exist, search broadly and prompt to pick
      broad_search = true,

      -- lock_target is left off: it only lasts for the session and applies
      -- the one chosen solution to C# files from every repo.

      settings = {
        ["csharp|background_analysis"] = {
          dotnet_analyzer_diagnostics_scope = "fullSolution",
          dotnet_compiler_diagnostics_scope = "fullSolution",
        },
        ["csharp|inlay_hints"] = {
          csharp_enable_inlay_hints_for_implicit_object_creation = true,
          csharp_enable_inlay_hints_for_implicit_variable_types = true,
          csharp_enable_inlay_hints_for_lambda_parameter_types = true,
          csharp_enable_inlay_hints_for_types = true,
          dotnet_enable_inlay_hints_for_indexer_parameters = true,
          dotnet_enable_inlay_hints_for_literal_parameters = true,
          dotnet_enable_inlay_hints_for_object_creation_parameters = true,
          dotnet_enable_inlay_hints_for_other_parameters = true,
          dotnet_enable_inlay_hints_for_parameters = true,
          dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
          dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
          dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
        },
        ["csharp|code_lens"] = {
          dotnet_enable_references_code_lens = true,
        },
      },
    })
  end,
}
