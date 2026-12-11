-- Helper to open an agent terminal with consistent styling and directory resolution
local function open_agent_terminal(cmd, env)
   local dir = vim.fn.expand("%:p:h")
   if dir == "" or vim.fn.isdirectory(dir) == 0 then
      dir = vim.fn.getcwd()
   end

   Snacks.terminal.open(cmd, {
      cwd = dir,
      env = env,
      win = {
         position = "right",
         width = 0.4,
      },
   })
end

-- Agent configurations: key, command, environment, and description
local agents = {
   {
      key = "<leader>aa",
      cmd = { "claude", "--model", "google/gemma-4-31b-qat" },
      env = {
         ANTHROPIC_BASE_URL = "http://localhost:1234",
         ANTHROPIC_AUTH_TOKEN = "lmstudio",
      },
      desc = "Open Side Claude-Ollama Session",
   },
   {
      key = "<leader>ag",
      cmd = { "agy" },
      desc = "Open Side Antigravity Session",
   },
   {
      key = "<leader>ac",
      cmd = { "cline" },
      desc = "Open Side Cline Session",
   },
   {
      key = "<leader>ao",
      cmd = { "opencode" },
      desc = "Open Side OpenCode Session",
   },
}

local M = {}

-- Public setup function to register the keymaps
function M.setup()
   for _, agent in ipairs(agents) do
      vim.keymap.set("n", agent.key, function()
         open_agent_terminal(agent.cmd, agent.env)
      end, { desc = agent.desc })
   end
end

return M
