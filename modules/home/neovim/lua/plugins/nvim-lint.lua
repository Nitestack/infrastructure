---@type LazyPluginSpec
return {
  "mfussenegger/nvim-lint",
  opts = function(_, opts)
    opts.events = { "BufWritePost", "BufReadPost" }
    if os.getenv("WSL_DISTRO_NAME") == nil then
      table.insert(opts.events, "InsertLeave")
    end
  end,
}
