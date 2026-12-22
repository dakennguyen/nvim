vim.pack.add { { src = "https://github.com/dont-be-evil-company/kulala.nvim", version = "v6.31.1" } }

vim.keymap.set("n", "<space>ro", require("kulala").open, { silent = true })
vim.keymap.set("n", "<space>rl", require("kulala").replay, { silent = true })

-- The upstream macOS arm64 build has an invalid signature. Use our signed copy.
local platform = vim.uv.os_uname()
local core_path
if platform.sysname == "Darwin" and platform.machine == "arm64" then
  core_path = vim.fs.joinpath(vim.fn.stdpath "config", "bin", "kulala-core.arm64")
end

require("kulala").setup {
  kulala_core = { path = core_path },
  global_keymaps = false,
  display_mode = "float",
  kulala_keymaps = {
    ["Show verbose"] = { "D", function() require("kulala.ui").show_verbose() end },
  },
}
