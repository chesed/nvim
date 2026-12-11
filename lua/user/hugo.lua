-- lua/user/hugo.lua
-- Hugo blog workflow for ~/Nephos/Writing/signandshadow
--
-- Global (works anywhere):
--   <leader>fsn   New post: hugo new posts/<year>/<date>-<slug>.md, open the draft
--   <leader>fsl   List all posts (published + drafts), open one
--   <leader>fsr   List recent published posts, open one
--
-- Local (any buffer under the site root):
--   <localleader>t   Toggle draft: true/false in frontmatter
--   <localleader>p   Publish: un-draft open post, hugo build, git add/commit/push
--   <localleader>s   hugo server -D in a bottom terminal, open browser
--   <localleader>b   Production build; failure output in a scratch buffer
--
-- Publishing model: public/ is committed, so publish = build + commit + push.

local M = {}

-- Resolve symlinks: ~/Nephos -> /mnt/sd/Nephos. nvim stores buffer names as
-- fully resolved paths, so in_site() must compare against the resolved root.
local ROOT = vim.fn.resolve(vim.fn.expand("~/Nephos/Writing/signandshadow"))
local BASE_URL = "http://localhost:1313"
local RECENT_LIMIT = 10

--------------------------------------------------
-- small utilities
--------------------------------------------------

--- Run a command in the site root and wait for it to finish.
---@param args string[]
---@return integer code
---@return string output  stdout + stderr
local function run(args)
   local result = vim.system(args, { cwd = ROOT }):wait()
   return result.code, (result.stdout or "") .. (result.stderr or "")
end

local function slugify(text)
   text = text:lower():gsub("%.md$", "")
   text = text:gsub("[^%w]+", "-"):gsub("-+", "-"):gsub("^-+", ""):gsub("-+$", "")
   return text
end

-- NOTE: use the Nvim API for buffer access, not vim.fn.getbufline(0, ...).
-- In this nvim build, getbufline(0, n) does not resolve to the current
-- buffer (it reads a stale one) — verified 2026-11-17. The API with buffer
-- 0 = current is reliable.

--- Frontmatter range (1-based, inclusive) of the current buffer, or nil.
---@return integer? start
---@return integer? finish
local function fm_range()
   local l1 = vim.api.nvim_buf_get_lines(0, 0, 1, false)
   if #l1 == 0 or not l1[1]:match("^%s*---") then
      return nil
   end
   local n = vim.api.nvim_buf_line_count(0)
   for i = 2, math.min(n, 100) do
      if vim.api.nvim_buf_get_lines(0, i - 1, i, false)[1]:match("^%s*---") then
         return 1, i
      end
   end
   return nil
end

--- Set `draft:` to the given value in the current buffer's frontmatter.
--- Inserts the field after the opening fence if it is missing.
---@param value boolean
---@return boolean ok
local function set_draft(value)
   local s, e = fm_range()
   if not s then
      return false
   end
   local field = string.format("draft: %s", value and "true" or "false")
   local lines = vim.api.nvim_buf_get_lines(0, s - 1, e, false)
   for idx, l in ipairs(lines) do
      if l:match("^%s*draft:") then
         vim.api.nvim_buf_set_lines(0, s + idx - 2, s + idx - 1, false, { field })
         return true
      end
   end
   vim.api.nvim_buf_set_lines(0, s, s, false, { field })
   return true
end

--- Draft state of the current buffer: true/false, or nil if no frontmatter.
local function current_draft()
   local s, e = fm_range()
   if not s then
      return nil
   end
   for _, l in ipairs(vim.api.nvim_buf_get_lines(0, s - 1, e, false)) do
      local v = l:match("^%s*draft:%s*(%S+)")
      if v then
         return v ~= "false"
      end
   end
   return false
end

local function strip_quotes(s)
   return s:gsub("^['\"]", ""):gsub("['\"]$", "")
end

--------------------------------------------------
-- actions
--------------------------------------------------

local function new_post()
   local name = vim.fn.input("Post title: ")
   if not name or name == "" then
      return
   end
   local slug = slugify(name)
   if slug == "" then
      vim.notify("Hugo: empty title", vim.log.levels.WARN)
      return
   end

   -- Respect an existing YYYY-MM-DD- prefix; otherwise use today's date.
   local year, month, day, rest = slug:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)%-(.+)$")
   if not year then
      local t = os.date("!*t")
      year, month, day = t.year, t.month, t.day
      rest = slug
   end
   local fname = string.format("%04d-%02d-%02d-%s.md", tonumber(year), tonumber(month), tonumber(day), rest)
   local rel = "posts/" .. year .. "/" .. fname
   local target = ROOT .. "/content/" .. rel

   if vim.fn.filereadable(target) == 1 then
      vim.notify("Hugo: already exists: " .. target, vim.log.levels.WARN)
      return
   end

   vim.fn.mkdir(vim.fn.fnamemodify(target, ":p:h"), "p")
   local code, out = run({ "hugo", "new", rel })
   if code == 0 then
      vim.cmd("edit " .. vim.fn.fnameescape(target))
      vim.notify("Hugo: created " .. rel, vim.log.levels.INFO)
   else
      vim.notify("Hugo new failed:\n" .. out, vim.log.levels.ERROR)
   end
end

local function toggle_draft()
   local d = current_draft()
   if d == nil then
      vim.notify("Hugo: no YAML frontmatter in this buffer", vim.log.levels.WARN)
      return
   end
   local next = not d
   set_draft(next)
   vim.notify("Hugo: draft: " .. tostring(next))
end

local function publish()
   local is_post = vim.fn.bufname(0):find("/content/posts/") ~= nil

   if is_post then
      if set_draft(false) then
         vim.cmd("silent! write")
      end
   end

   local default_msg = "publish"
   if is_post then
      local s, e = fm_range()
      if s then
         for _, l in ipairs(vim.api.nvim_buf_get_lines(0, s - 1, e, false)) do
            local t = l:match("^%s*title:%s*(.+)")
            if t then
               default_msg = "publish: " .. strip_quotes(t)
               break
            end
         end
      end
   end

   if vim.fn.confirm("Publish? Runs hugo build, then git add + commit + push.", "&Yes\n&No", 2) ~= 1 then
      return
   end
   local msg = vim.fn.input("Commit message: ", default_msg)
   if msg == "" then
      msg = default_msg
   end

   local code, out = run({ "hugo" })
   if code ~= 0 then
      vim.notify("Hugo build failed — publish aborted:\n" .. out, vim.log.levels.ERROR)
      return
   end

   run({ "git", "add", "-A" })
   code, out = run({ "git", "commit", "-m", msg })
   if code ~= 0 and not out:find("nothing to commit") then
      vim.notify("git commit failed:\n" .. out, vim.log.levels.ERROR)
      return
   end

   code, out = run({ "git", "push" })
   if code ~= 0 then
      vim.notify("git push failed:\n" .. out, vim.log.levels.ERROR)
   else
      vim.notify("Hugo: published — " .. msg, vim.log.levels.INFO)
   end
end

local function serve()
   local running = vim.fn.system({ "pgrep", "-f", "hugo server" }):match("%d+") ~= nil
   if not running then
      Snacks.terminal.open("hugo server -D --renderToDisk", {
         cwd = ROOT,
         win = { position = "bottom", height = 0.3 },
      })
      vim.defer_fn(function()
         vim.ui.open(BASE_URL)
      end, 1500)
   else
      vim.ui.open(BASE_URL)
   end
end

local function build()
   local code, out = run({ "hugo" })
   if code == 0 then
      vim.notify("Hugo: build OK — public/ refreshed", vim.log.levels.INFO)
   else
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(out, "\n", { plain = true }))
      vim.api.nvim_buf_set_name(buf, "[hugo-build]")
      vim.api.nvim_set_current_buf(buf)
      vim.notify("Hugo: build failed — see [hugo-build]", vim.log.levels.ERROR)
   end
end

--------------------------------------------------
-- post listing
--------------------------------------------------

---@param include_drafts boolean
---@return table[] posts  { path, title, date, draft }
local function gather(include_drafts)
   local posts = {}
   for _, file in ipairs(vim.fn.glob(ROOT .. "/content/posts/**/*.md", false, true)) do
      local lines = vim.fn.readfile(file)
      if lines[1] and lines[1]:match("^%s*---") then
         local title, date, draft
         for i = 2, math.min(#lines, 80) do
            local l = lines[i] or ""
            if l:match("^%s*---") then
               break
            end
            title = title or l:match("^%s*title:%s*(.+)")
            date = date or l:match("^%s*date:%s*(.+)")
            draft = draft or l:match("^%s*draft:%s*(%S+)")
         end
         local is_draft = draft ~= nil and draft ~= "false"
         if not (include_drafts or not is_draft) then
            goto continue
         end
         posts[#posts + 1] = {
            path = file,
            title = title and strip_quotes(title) or vim.fn.fnamemodify(file, ":t"),
            date = date,
            draft = is_draft,
         }
         ::continue ::
      end
   end
   table.sort(posts, function(a, b)
      return (a.date or "") > (b.date or "")
   end)
   return posts
end

local function pick(posts, empty_msg)
   if #posts == 0 then
      vim.notify(empty_msg, vim.log.levels.WARN)
      return
   end
   vim.ui.select(posts, {
      prompt_title = "Hugo posts",
      format_item = function(p)
         return string.format("%-60s %s", p.title, p.draft and "[draft]" or "")
      end,
   }, function(choice)
      vim.cmd("edit " .. vim.fn.fnameescape(choice.path))
   end)
end

local function list_all()
   pick(gather(true), "No posts found under content/posts/")
end

local function list_recent()
   pick(vim.list_slice(gather(false), 1, RECENT_LIMIT), "No published posts found")
end

--------------------------------------------------
-- setup
--------------------------------------------------

local function in_site(name)
   if not name or name == "" then
      return false
   end
   return vim.fn.fnamemodify(name, ":p"):sub(1, #ROOT + 1) == ROOT .. "/"
end

---@param buf integer
local function attach(buf)
   if not buf or buf < 0 then
      return
   end
   vim.keymap.set("n", "<localleader>t", toggle_draft, { desc = "Hugo: Toggle draft:", buffer = buf })
   vim.keymap.set("n", "<localleader>p", publish, { desc = "Hugo: Publish (build + commit + push)", buffer = buf })
   vim.keymap.set("n", "<localleader>s", serve, { desc = "Hugo: Server + browser (bottom)", buffer = buf })
   vim.keymap.set("n", "<localleader>b", build, { desc = "Hugo: Production build", buffer = buf })
end

function M.setup()
   vim.keymap.set("n", "<leader>fsn", new_post, { desc = "Hugo: New Post" })
   vim.keymap.set("n", "<leader>fsl", list_all, { desc = "Hugo: List Posts, open one" })
   vim.keymap.set("n", "<leader>fsr", list_recent, { desc = "Hugo: Recent Published Posts, open one" })

   local function maybe_attach(args)
      local buf = args.buf or 0
      if buf > 0 and in_site(vim.api.nvim_buf_get_name(buf)) then
         attach(buf)
      end
   end
   attach(vim.api.nvim_get_current_buf())
   vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile", "BufAdd", "BufEnter" }, {
      callback = maybe_attach,
   })
end

-- Exposed for headless testing (`:lua print(require("user.hugo").debug.slugify("..."))`).
M.debug = {
   root = ROOT,
   slugify = slugify,
   gather = gather,
   set_draft = set_draft,
   current_draft = current_draft,
}

return M
