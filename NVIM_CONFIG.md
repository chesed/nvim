# NVIM_CONFIG.md — Neovim Configuration Record & Maintenance Log

**Document control**

| Field | Value |
|---|---|
| Workspace | `~/.config/nvim` (Tommy's Neovim config, LazyVim 8) |
| Role | Deep technical reference + append-only change log |
| Entry point | `AGENTS.md` (same directory) — hard rules, conventions, quick map |
| Audience | Any AI agent (OpenCode, Antigravity / `agy`, Claude, Cline, …) and the user |
| Section refs | `§1`…`§9` in this file; "§n" in `AGENTS.md` always means this file |
| Last updated | 2026-11-23 (bible_ref.nvim v1.0 published) |

**Purpose:** This is the standing record of Tommy's Neovim setup. It documents
*what* the setup does (§1–§6), *how to maintain it* (§7), *what changed and when*
(§8), and *what is still wrong with it* (§9 — the issues checklist, kept last by
design so it is the final thing any reader sees).

**Precedence:** code > this file > `AGENTS.md`. If documentation disagrees with the
code, the code is right and the documentation is a defect to fix in the same session.

**Rules of engagement:**
- Read `AGENTS.md` (hard rules, conventions) and this file before touching anything.
- No code changes without explicit approval. Destructive or privileged shell
  commands require confirmation first.
- After any approved change: verify it works, then append a dated entry to §8.
- Keep this file and `AGENTS.md` in sync. Stale documentation is a lie, and lies
  are for other people's theses.

---

## 1. Environment & Stack

| Item | Value |
|---|---|
| OS | Linux (Ubuntu-family, user `tommy`) |
| Neovim config | `~/.config/nvim` (LazyVim 8, install_version 8) |
| Plugin manager | lazy.nvim (checker enabled, `version = false` — always latest git commit) |
| Primary work | Academic writing: LaTeX (LuaLaTeX, KOMA-Script `scrbook`, `biblatex-sbl`), Markdown, Typst, Python |
| Blog | Hugo site `~/Nephos/Writing/signandshadow` (posts under `content/posts/`) |
| AI backend | LM Studio local server at `http://localhost:1234` (OpenAI-compatible) |
| PDF viewer | Zathura (Synctex forward-search from VimTeX) |
| Compiler | latexmk via VimTeX (`-lualatex -shell-escape -synctex=1`) |
| Bibliography | Zotero → `~/texmf/bibtex/bib/Zotero.bib` |
| Custom LaTeX stack | Crucial to the LaTeX workflow; lives in `~/texmf` (see `~/texmf/LATEX_STACK.md`) |
| Personal spell dict | `spell/en.utf-8.add` (`en.utf-8.add.spl`) |

### LazyVim extras (from `lazyvim.json`)
blink, luasnip, nvim-cmp (compat), yanky, neo-tree, outline, docker, markdown,
python, tex, typst, yaml, dashboard-nvim, treesitter-context, gh, gitui, project.

---

## 2. Directory Map

```
~/.config/nvim
├── init.lua                    # fileformat + bootstrap lazy.nvim + require("user")
├── lazyvim.json                # enabled LazyVim extras
├── lazy-lock.json              # pinned plugin commits
├── lua/
│   ├── config/
│   │   ├── lazy.lua            # lazy.nvim bootstrap (default: custom plugins NOT lazy)
│   │   ├── options.lua         # global options (see §6)
│   │   ├── keymaps.lua         # global keymaps (see §5)
│   │   └── autocommands.lua    # (empty — no custom autocmds)
│   ├── plugins/                # one file per custom plugin (see §3)
│   └── user/
│       ├── init.lua            # auto-loader: requires every lua/user/*.lua and calls .setup()
│       ├── agents.lua          # CLI agent terminals via Snacks.terminal (see §4.7)
│       └── hugo.lua            # Hugo blog workflow: new/list posts, draft, publish (see §4.6)
├── after/ftplugin/
│   ├── tex.lua                 # buffer-local tex: VimTeX remaps, quick-snips, \bref wrap
│   ├── markdown.lua            # buffer-local md: <leader>po MD→PDF pipeline
│   └── typst.lua               # buffer-local typst: <localleader>c/w/l compile modes
├── snippets/tex/               # ACTIVE SnipMate snippets (loaded by LuaSnip)
│   ├── standard.snippets       # pointyparagraphs, bref, fixme, notes-list, …
│   ├── retcs.snippets          # RETCS exegesis-specific (verse subsections, mynotes)
│   └── templates.snippets      # full document templates (handouts, etc.)
├── lua_filters/outlinelist.lua # Pandoc Lua filter: normalize ordered-list styles
├── spell/                      # personal spell dictionary
├── .swap/                      # swapfile directory (see §9 — swapfile item)
├── all_tex_snippets.snippets   # ⚠ orphaned snippet file (not loaded; see §9)
├── tex.snippets.deprecated     # ⚠ orphaned snippet file (not loaded; see §9)
└── AGENTS.md                   # AI-agent entry point: rules, conventions, persona
```

---

## 3. Plugin Inventory (custom files in `lua/plugins/`)

| File | Plugin(s) | Role |
|---|---|---|
| `vimtex.lua` | lervag/vimtex | LaTeX engine glue: latexmk/lualatex, zathura viewer, ToC, folding, spell rules, custom commands (`\el`, `\he`, `\bref` concealment), LanguageTool |
| `texlab.lua` | nvim-lspconfig (texlab) | LSP; ignores "Unused label" diagnostics |
| `blink.lua` | saghen/blink.cmp + blink.compat + cmp-vimtex | Completion; `<S-CR>` select-and-accept; ghost text off; sources: lsp, path, snippets, buffer, vimtex |
| `cmp-vimtex.lua` | micangl/cmp-vimtex | ⚠ also listed in `blink.lua` dependencies (see §9 — duplicate registration) |
| `luasnip.lua` | L3MON4D3/LuaSnip | SnipMate loader pointed at `snippets/` |
| `references.lua.bak` | telescope-bibtex.nvim | ⚠ renamed to `.bak` on 2026-11-17 (user) — no longer loaded; `zotero.lua` is the sole bibtex spec (see §9) |
| `zotero.lua` | telescope-bibtex.nvim | Active bibtex setup: pandoc format `@citekey`, `<C-z>` (n/i), `<leader>fz` |
| `bible_ref.nvim.lua` | chesed/bible_ref.nvim (own plugin; `dev = true`, local dir) | v1.0 (2026-11-23): Bible reference hover (`:BibleHover`), fuzzy verse picker (`:BiblePick`, fzf-lua), Logos open (`:BibleOpenLogos`); multi-version datasets, span-aware multi-citation hover; `default_version = "NIV"`; licensed sets in `data/user/` (gitignored) |
| `latex-to-markdown.lua` | (virtual, no plugin) | `<leader>pm` (v): selection → Pandoc LaTeX→MD w/ citeproc → clipboard |
| `codecompanion.lua` | olimorris/codecompanion.nvim | AI chat/inline via LM Studio; `<leader>aC` chat, `<leader>ae` inline |
| `autolist.nvim` | gaoDean/autolist.nvim | Smart lists for markdown/text/typst/norg/plaintex (NOT tex) |
| `semantic-diagrams.lua` | chesed/nvim.semantic-diagrams | User's own plugin; calls `require("bracketing").setup()` |
| `flow-diagrams.lua` | chesed/nvim.flow-diagrams | User's own plugin |
| `latex-words-since.lua` | chesed/latex-words-since.nvim | User's own plugin; tex filetype |
| `sentence-chopper.lua` | Konfekt/vim-sentence-chopper | Sentence-level navigation |
| `autosave.lua` | tmillr/sos.nvim | Autosave: 2 min debounce, save on bufleave/focuslost, autowrite on |
| `persistence.lua` | folke/persistence.nvim | Sessions: `need = 2`, branch-aware; `<leader>qs/qS/ql/qd` |
| `disable.lua` | vim-illuminate | Disabled — conflicts with `]]`/`[[` keymaps |
| `dashboard.lua` | nvimdev/dashboard-nvim | Custom "Zzzz" sleep-themed logo; project/session/recent buttons |
| `colorsaver.lua` | ~swaits/colorsaver.nvim + 15 themes | LazyVim colorscheme forced to "default"; colorsaver auto-restores last scheme |
| `pdfreader.lua` | r-pletnev/pdfreader.nvim | PDF rendering in editor (snacks + telescope deps) |
| `nvim-docx.lua` | DaanHessen/nvim-docx | Word .docx support |
| `nvim-surround.lua` | kylechui/nvim-surround | Surround text objects |
| `todo-comments.lua` | folke/todo-comments.nvim | Custom tags: `READ` 📖, `WAITING` ⏳ |
| `outline.lua` | hedyhli/outline.nvim | `<leader>uo` toggle, left-positioned (replaces default `<leader>cs`, which is unmapped) |
| `neo-tree.lua` | nvim-neo-tree/neo-tree.nvim | `open_files_do_not_replace_types` tweak |
| `treesitter.lua` | nvim-treesitter | Disables treesitter indent for `latex` (VimTeX owns indentation) |

**Also in `lazy-lock.json` (LazyVim-managed, no custom file):** snacks.nvim,
noice, lualine, bufferline, flash, gitsigns, trouble, telescope, yanky,
conform.nvim, nvim-lint, mason, grug-far.nvim (git client), gh.nvim,
project.nvim, markdown-preview, render-markdown, typst-preview, venv-selector,
litee.nvim, mini.ai/pairs/icons, ts-autotag, ts-comments, friendly-snippets.

---

## 4. Workflows

### 4.1 LaTeX (primary)
- Engine: VimTeX + texlab; latexmk `-lualatex -shell-escape -synctex=1 -file-line-error`,
  aux dir `~/.cache/latex_aux/<project>`, output dir `build/`.
- Viewer: Zathura, Synctex forward-search.
- Quickfix suppressed on save; `Underfull/Overfull` log noise filtered.
- Folding by KOMA sections (`addchap`, `addsec`, `part`, …); preamble not folded.
- Spellcheck on (`en_us`), LanguageTool via `vimtex_grammar_vlty`.
- Buffer-local (tex.lua): `<C-b/e/u/k>` → `\textbf/\textit/\underline/\textsc`,
  `<C-S-i>` → `\item`; `<leader>csc` → VimTeX command create (was F7);
  `<leader>rb` (n/x) → wrap selection/inner-`()` in `\bref{}`.
- Custom concealed commands: `\el{}`, `\he{}`, `\bref{}` (args not spellchecked).

### 4.2 Citations
- Single source of truth: `~/texmf/bibtex/bib/Zotero.bib` (Zotero export).
- telescope-bibtex, pandoc format, insert `@citekey` — `<leader>fz` (n) and `<C-z>` (n/i).

### 4.3 LaTeX → Markdown
- `<leader>pm` in visual mode: selection → `pandoc -f latex -t markdown-citations --citeproc --bibliography=<Zotero.bib>` → system clipboard.
- Fallback if citeproc fails: strips `\cite{key}` to `[key]`, plain `-t markdown`.
  (See §9 — fallback-format item: the two paths produce different citation markup.)

### 4.4 Markdown → PDF
- `<leader>po` (markdown buffers): pandoc → `~/texmf/tex/latex/mdnotes.tex` template +
  `lua_filters/outlinelist.lua` (normalizes ordered lists so Pandoc omits `\def\labelenumi`) →
  lualatex, biber, lualatex → PDF next to source → Zathura.

### 4.5 Typst
- `<localleader>c` one-shot compile; `<localleader>w` watch-on-write; `<localleader>l`
  live-on-type (auto-`write` on TextChanged); all → Zathura.

### 4.6 Hugo blog (`lua/user/hugo.lua`)
- Site: `~/Nephos/Writing/signandshadow` (Hugo v0.170, blowfish). Posts:
  `content/posts/<year>/<YYYY-MM-DD-slug>.md`; front matter: title, date, draft,
  description, image, tags, categories, series. Older drafts parked in
  `content/posts/_drafts/`.
- Publish model: `public/` is **committed** to git (`chesed/signandshadow`), so
  publish = `hugo` build → `git add -A` → `git commit` → `git push`.
- Global (works anywhere):
  - `<leader>fsn` new post: prompt for title → `hugo new posts/<year>/<date>-<slug>.md` → open the draft.
  - `<leader>fsl` list all posts (published + drafts, `vim.ui.select`) → open one.
  - `<leader>fsr` recent published posts (10) → open one.
- Site-local (buffers under the site root, attached via autocmd):
  - `<localleader>t` toggle `draft: true/false` in front matter (inserts the field if missing).
  - `<localleader>p` publish: un-draft the open post → `hugo` build (abort on failure) → commit → push.
  - `<localleader>s` `hugo server -D --renderToDisk` in a bottom Snacks.terminal; open `http://localhost:1313`.
  - `<localleader>b` production build; failure output in a `[hugo-build]` scratch buffer.
- Path gotcha: `~/Nephos` is a symlink to `/mnt/sd/Nephos`; nvim buffer names are
  fully resolved paths, so the module compares against the `vim.fn.resolve()`d root.
- `<leader>fsp` retired 2026-11-17 (hardcoded path logic, see §8).

### 4.7 AI agents
| Key | What |
|---|---|
| `<leader>aC` | CodeCompanion chat (LM Studio) |
| `<leader>ae` | CodeCompanion inline edit (LM Studio) |
| `<leader>aa` | `claude --model google/gemma-4-31b-qat` (via LM Studio base URL) |
| `<leader>ag` | `agy` (Antigravity) |
| `<leader>ac` | `cline` |
| `<leader>ao` | `opencode` |

All open in a Snacks.terminal drawer, right side, 40% width, cwd = current file's dir.

### 4.8 Housekeeping
- Autosave: sos.nvim, 2 min debounce; also saves on BufLeave and focus loss.
- Sessions: persistence.nvim, ≥2 buffers required, branch-aware;
  `<leader>qs` restore, `<leader>qS` select, `<leader>ql` last, `<leader>qd` don't save.
- Dashboard: "Zzzz" logo; New/Projects/Sessions/Recent/Find/Config/Lazy/Health/Quit.
- Spelling: personal dict `spell/en.utf-8.add`.

---

## 5. Keymap Map (custom)

| Key | Mode | Action | Defined in |
|---|---|---|---|
| `<Down>` / `<Up>` | n, x | `jzz` / `kzz` (center line) | `lua/config/keymaps.lua` |
| `<leader>uk` | n | Toggle `showbreak` on/off | keymaps.lua |
| `<leader>uB` | n | Toggle light/dark background | keymaps.lua |
| `<leader>uo` | n | Toggle Outline | outline.lua |
| `<leader>fz` | n | BibTeX citation search | keymaps.lua |
| `<C-z>` | n, i | Insert `@citekey` | zotero.lua |
| `<C-b>h` / `<C-b>p` / `<C-b>l` | n | Bible: hover verse / pick & insert / open in Logos (default `<leader>b*/p/l` overridden) | bible_ref.nvim.lua |
| `<leader>pm` | v | LaTeX selection → MD (clipboard) | latex-to-markdown.lua |
| `<leader>po` | n | MD → PDF (pandoc/lualatex/biber) | after/ftplugin/markdown.lua |
| `<leader>fsn` | n | Hugo: new post | lua/user/hugo.lua |
| `<leader>fsl` | n | Hugo: list all posts, open one | lua/user/hugo.lua |
| `<leader>fsr` | n | Hugo: recent published posts, open one | lua/user/hugo.lua |
| `<localleader>t` | n (site) | Hugo: toggle `draft:` | lua/user/hugo.lua |
| `<localleader>p` | n (site) | Hugo: publish (build + commit + push) | lua/user/hugo.lua |
| `<localleader>s` | n (site) | Hugo: server + browser | lua/user/hugo.lua |
| `<localleader>b` | n (site) | Hugo: production build | lua/user/hugo.lua |
| `<leader>fsp` | — | **retired** 2026-11-17 (suite moved to `lua/user/hugo.lua`) | keymaps.lua |
| `<leader>csc` | n, x | VimTeX: wrap with command | after/ftplugin/tex.lua |
| `<leader>rb` | n, x | Wrap in `\bref{}` | after/ftplugin/tex.lua |
| `<C-b>/<C-e>/<C-u>/<C-k>/<C-S-i>` | i (tex) | `\textbf`/`\textit`/`\underline`/`\textsc`/`\item` | after/ftplugin/tex.lua |
| `<leader>aC` / `<leader>ae` | n, v | CodeCompanion chat / inline | codecompanion.lua |
| `<leader>aa/ag/ac/ao` | n | Agent terminals | lua/user/agents.lua |
| `<leader>qs/qS/ql/qd` | n | Sessions: restore/select/last/stop | persistence.lua |
| `<localleader>c/w/l` | n (typst) | Compile / watch-on-write / live | after/ftplugin/typst.lua |
| `<tab>`, `<CR>`, `o`, `O`, `<C-r>`, `>>`, `<<`, `dd`, `d`(v), `<leader>cn/cp` | md/text/typst/norg/plaintex | Autolist behaviors | autolist.lua |
| `<S-CR>` | i | Blink: select_and_accept | blink.lua |
| `<leader>cs` | — | **unmapped** (LazyVim default outline binding removed) | keymaps.lua |

**Keymap convention:** global bindings go in `lua/config/keymaps.lua` (or the owning
plugin file), buffer-local in `after/ftplugin/<ft>.lua` or the plugin's config.
Every binding carries an explicit `desc`. Never dump raw `vim.keymap.set` calls
into which-key configuration.

---

## 6. Global Options of Note (`lua/config/options.lua`)

- `scrolloff = 0` — deliberately. `999` was tried and produced "all kinds of problems
  and artifacts"; line centering is done per-keystroke via `jzz`/`kzz` instead.
- `wrap + linebreak + breakindent + showbreak = " "` — writing-mode defaults.
- `tabstop/shiftwidth/softtabstop = 3` globally; markdown buffers override to 4.
- `swapfile` on, `directory = "./.swap//"`, `undofile`, `writebackup` on.
- `updatetime = 2000`, `updatecount = 150`, `timeoutlen = 300`.
- `sessionoptions = "buffers,curdir,folds,help,tabpages,winsize,terminal,localoptions"`.
- `init.lua`: `fileformats = unix,dos,mac`, `fileformat = unix`.

---

## 7. Maintenance Checklist (run each session, in order)

1. **Read** this file and `AGENTS.md`. Disagreements: code wins; update the doc.
2. **No surprises:** confirm what changed since the last Change Log entry
   (`lazy-lock.json` diffs, `:Lazy` status) before proposing new changes.
3. **Check the open issues** in §9 before proposing fixes; respect any recorded
   user deferral (e.g. items marked "deferred" stay deferred until the user says otherwise).
4. **Plugin changes:**
   - New plugin → own file in `lua/plugins/`, follow existing style
     (spec table, `opts`/`config`, explicit `desc` on every keymap).
   - Remember `lazy.lua` defaults: custom plugins load at startup unless the
     spec opts out with `lazy`/`event`/`ft`/`keys`.
   - After adding: check keymap/option conflicts against §5, run
     `:Lazy check` / health check, and update §3.
5. **Keymap changes:** global → `lua/config/keymaps.lua`; buffer-local →
   `after/ftplugin/<ft>.lua`. Always with `desc`. Update §5.
6. **Snippet changes:** SnipMate format, into `snippets/tex/` (standard/retcs/
   templates). Never add root-level `.snippets` files again (see §9 — orphaned
   snippet files).
7. **Verification:** syntax-check touched Lua (`luac -p <file>` or headless
   `nvim --headless` load), then functionally test the affected workflow.
8. **Log it:** append a dated entry to §8. State what changed, why, and the test
   result. Tick the matching box(es) in §9.
9. **Sync:** if the change invalidates any other section of this file (or of
   `AGENTS.md`), update it in the same session.
10. **Destructive/privileged commands:** never run without explicit confirmation.

---

## 8. Change Log

Append-only. Newest first. Format: `### YYYY-MM-DD — <summary>`.

### 2026-11-24 — bible_ref.nvim: PLANS.md keybinding decision recorded

- Committed the only outstanding change on `feature/f2-float-keymaps`:
  `PLANS.md` now records the user's 2026-11-23 keybinding decision as
  *resolved* (`o` = open, `h`/`l` = prev/next citation display, `j`/`k` =
  prev/next canonical verse, `H`/`L` = jump), replacing the old
  "Open decision (user)" line under F2.
- Commit `7c933eb`, docs-only, on top of tag `v1.1` (`6e41eed`); the tag was
  left untouched (user confirmed). Branch is one commit ahead of
  `origin/feature/f2-float-keymaps` until pushed.
- No Lua touched; suite state unchanged (125/125 as of `6e41eed`).

### 2026-11-24 — bible_ref.nvim v1.1 shipped on feature/f2-float-keymaps

- **F2** citation navigation + `<leader>r*` keymaps committed (`4942c18`, suite 125/125).
- Hover fallback to the **first reference on the line** when none under cursor.
- `<C-y>` verse-text insertion in picker (F1), replacing `<S-Return>`.
- Docs pass: README, AGENT_INSTRUCTIONS, PLANS.md updated; B4 carry-over parsing filed as top priority (ttop attempt failed catastrophically — see §8.9).
- Branch: `feature/f2-float-keymaps` @ `6e41eed`; remote origin synced.
- Verified: luac clean, **125/125**, both smokes green.
- R5 (v1.0 publish) closed; R6 (v1.1 handoff) opened for user commit/push.

### 2026-11-23 — bible_ref.nvim v1.0 released & published
- Release pass completed in `~/Nephos/Code/neovim/bible_ref.nvim` (feature
  branch merged to `master`, published to `chesed/bible_ref.nvim`):
  - **B1 fixed** — multi-citation hover: `parse.ref_at_cursor()` is now
    span-aware (cursor-in-span wins, else nearest span, leftmost on ties);
    +6 regression tests.
  - **R4 closed** — the `bible.json`→ESV fossil removed; tags are filename-only
    (`bible_<tag>.json`); a stray bare `bible.json` is no longer discovered.
  - **Built-in default dataset**: `default_version` unset ⇒ tag WEB if present,
    else index 1 (tag-based, since KJV sorts first); `append_version` compares
    the active version against the *resolved* default; unknown explicit tags
    warn and fall back to the built-in default.
  - **R3** — MIT LICENSE (© 2026 Thomas Keene); README License section.
  - Shipped `data/`: KJV + **WEB (built-in default)** + WLC-SBLGNT. The user's
    licensed translations (ESV, CSB, NIV, NLT) live in `data/user/` as
    `bible_<tag>.json` — **gitignored; must never be committed.**
- Verification: `luac -p` clean on all modules; hermetic unit suite **84/84**;
  real-data sanity across all 7 datasets (CSB, ESV, KJV, NIV, NLT, WEB,
  WLC-SBLGNT) including WEB-default selection and `default_version = "NIV"`.
- User commit `c263293`, tagged `v1.0`, pushed; `master` = `v1.0`, tree clean.
  The lazy spec (`lua/plugins/bible_ref.nvim.lua`, `dev = true`) tracks this
  local checkout.
- Docs: README, `data/README.md`, AGENT_INSTRUCTIONS.md, PLANS.md all updated
  to v1.0 framing; post-release backlog (F1–F3 picker/float/corpora, Open-logic
  decoupled from Logos) parked in PLANS.md.
- This file: §3 inventory and §5 keymap table gained the bible_ref.nvim rows
  (both were missing); §8 header date updated.

### 2026-11-22 — Reconciled bible_ref.nvim contract mismatch & purged stray lazy draft
- User reported startup crash: `bible_ref.nvim/lua/bible_ref/init.lua:134: attempt to call field 'set_path' (a nil value)` via `lua/plugins/bible_ref.nvim.lua:6`.
- Root cause: `bible_ref.nvim` on branch `feature/bible-hover-version-select` underwent partial refactoring in `db.lua` (renamed `set_path` to `set_paths`, added `version_index` parameter to all lookup functions), but `init.lua`, `picker.lua`, and `float.lua` were left speaking the old single-dataset protocol.
- Repaired `~/Nephos/Code/neovim/bible_ref.nvim/lua/bible_ref/db.lua`:
  - Added backward-compatible `M.set_path(path)` mapping to `set_paths({ [1] = path })`.
  - Replaced single boolean `_loaded` with per-version table `_loaded[version_index]`.
  - Made `lookup`, `lookup_range`, `all_entries`, and `is_loaded` dual-signature: accept both single-dataset calls (`lookup(book, ch, v)`) and versioned calls (`lookup(ver, book, ch, v)`).
- Repaired `~/Nephos/Code/neovim/bible_ref.nvim/lua/bible_ref/ui/float.lua`:
  - Made `M.show` accept either `(ref_str, verse_text)` or `(ref_str, book, ch, v, ver)`.
  - Replaced non-existent `nvim_bufsetprop`/`nvim_bufgetprop` calls with standard `vim.b[buf]` metadata.
  - Fixed buffer replacement syntax during version cycling (`vim.api.nvim_buf_set_lines`).
- Repaired `~/Nephos/Code/neovim/bible_ref.nvim/lua/bible_ref/config.lua`:
  - Fixed inverted bounds check in `current_version_name`.
  - Cleaned function names to avoid overwriting table properties.
- Purged stray duplicate spec directory `lua/config/lazy/lazy/`.
- Verification: `luac -p` on all touched Lua files → SYNTAX OK.

### 2026-11-17 — Hugo workflow: `lua/user/hugo.lua` (replaces `<leader>fsp`)
- New user module `lua/user/hugo.lua` (auto-loaded via `lua/user/init.lua`), per
  approved design: global `<leader>fsn/fsl/fsr` + site-local `<localleader>t/p/s/b`,
  all with `desc`.
  - `fsn` new post (`hugo new posts/<year>/<date>-<slug>.md`, then open the draft);
    `fsl` list all posts; `fsr` recent published posts (10) — `vim.ui.select`,
    open on pick.
  - `t` toggle `draft:` in front matter (inserts the field if missing); `p` publish
    (un-draft → `hugo` build, abort on failure → `git add -A` / commit / push);
    `s` `hugo server -D --renderToDisk` in a bottom Snacks.terminal + open browser;
    `b` production build (failure output in a `[hugo-build]` scratch buffer).
- Retired `<leader>fsp` from `lua/config/keymaps.lua` (its hardcoded
  `content/posts/<name>` path did not match the year-based layout, and it had left
  a stray `content/posts/.md` in the blog repo). Replaced by a comment pointing at
  `hugo.lua`.
- Three environment traps found while verifying, all handled: (1) `~/Nephos` is a
  symlink to `/mnt/sd/Nephos` and nvim buffer names are resolved paths — the site
  root is now compared via `vim.fn.resolve()`; (2) `vim.fn.getbufline(0, n)` reads
  a stale buffer in this nvim build — front-matter helpers use
  `vim.api.nvim_buf_get_lines` instead; (3) this build reports keymap lhs with
  `<leader>` already expanded to a literal space (tests use `maparg`, which
  expands the leader itself).
- Test: headless suite, **25/25 PASS** — maps present in-site and absent out-of-site,
  `<leader>fsp` gone, slugify, gather/sort/draft-filter, draft toggle incl.
  insert-if-missing, root resolved. No real files touched.
- Synced §2, §4.6, §5 of this file and the `AGENTS.md` quick map.

### 2026-11-17 — Deleted orphaned `full_nvim_config.lua`
- Deleted `full_nvim_config.lua` (886 lines) from the repo root, per explicit
  user approval. Profiled before deletion: it was a pre-split monolithic
  `init.lua` snapshot — inline lazy.nvim self-install, stale keymaps
  (`<Down>`/`<Up>` remaps, a `scrolloff` 0↔999 toggle contradicting the
  current policy), the old `nvim-cmp` + 15-theme stack. Every live plugin it
  references exists in `lua/plugins/` today; **nothing unique found**.
  Caveat recorded: the repo is not git-tracked, so this was a permanent
  deletion.
- Updated §2 file map (row removed) and §9 (item marked resolved).
- Left open per user decision: the LaTeX→MD fallback fix (§9) — the pandoc
  test results stand in the earlier 2026-11-17 entry; awaiting approval.

### 2026-11-17 — Removed stray `<D-Bslash>`; logged user resolutions; tested fallback
- Removed the trailing `<D-Bslash>` pasted into the line-69 comment of
  `after/ftplugin/tex.lua` (approved). Verified: `loadfile` syntax check →
  SYNTAX OK. Comment-only, no behavior change.
- Logged user's own resolutions: `references.lua` → `references.lua.bak`
  (duplicate bibtex resolved; `zotero.lua` is now the sole bibtex spec) and the
  cmp-vimtex double-registration closed as non-issue (lazy.nvim installs a
  plugin once even if listed as a dependency and as a spec).
- Noted: 6 inert `*.lua.bak` files now sit in `lua/plugins/` (avante, edgy,
  lualine, luasnip, references, whichkey) — not loaded by lazy.nvim, clutter
  pending a cleanup decision.
- Ran a pandoc A/B test of the LaTeX→MD fallback: success path emits
  `(Smith and Jones 2020)` + references div; current fallback emits escaped
  `\[key\]` (defect); gsub to `@key` + `-t markdown-citations` emits a clean
  `@key` (recommended). Decision pending — see §9.

### 2026-11-17 — Restructure: issues moved to end of file, checklist format
Moved the known-issues list to the **last** section (§9) and converted it from a
numbered list to a Markdown checklist (`- [x]` resolved / `- [ ]` open).
Renumbered: maintenance checklist → §7, change log → §8, issues → §9.
Corrected every cross-reference in this file and in `AGENTS.md`. Per user
decision, the orphaned-snippets work is **deferred**: no rescue, no deletion;
the §9 item now records the 2026-11-17 diff result (37 live snippets exist only
in the orphan files) and the deferral. No code touched.

### 2026-11-16 — Rewrote `AGENTS.md` as multi-agent entry point
Rewrote `AGENTS.md` (was stale + malformed: leftover heredoc line, false
`scrolloff = 999` claim, missing workflows). It is now the entry point for any
AI agent: hard rules, conventions, environment summary, quick file map, persona.
Added a document-control header to `NVIM_CONFIG.md` and cross-referenced the
two files via §-numbers. The stale-docs issue in §9 marked resolved. No code
touched. Test: new `AGENTS.md` loads and is cited verbatim by the agent runtime
in-session.

### 2026-11-16 — Initial review & creation of this file
Full read-through of the config (`init.lua`, `lua/config/`, `lua/plugins/`,
`lua/user/`, `after/ftplugin/`, `snippets/`, `lua_filters/`, `lazyvim.json`,
`lazy-lock.json`). Findings recorded in the issues checklist (now §9). No code
changed. Established this file as the standing record and the maintenance
checklist (now §7) as the standing procedure.

---

## 9. Open Issues & Known Defects (checklist)

**Last section by design** — the final thing any reader (human or agent) sees.
`- [x]` = resolved (a dated §8 entry marks it); `- [ ]` = open. No numbering:
refer to items by their bolded title, not a position.

- [x] **`AGENTS.md` stale and malformed.** Line 1 was a leftover shell heredoc,
  and its "Critical Custom Rules" section claimed `scrolloff = 999` with a
  mouse-autocmd override — the actual config is `scrolloff = 0` + `jzz`/`kzz`
  keymaps. It also omitted most workflows (MD→PDF, Typst, Hugo, agents).
  *Resolved 2026-11-16: rewritten as the multi-agent entry point (hard rules,
  conventions, environment summary, quick map, persona), cross-referenced with
  this file. See §8.*
- [x] **Duplicate, conflicting bibtex configurations.** Both `references.lua` and
  `zotero.lua` call `telescope.setup` with different opts (`references`:
  `{{author}} ({{year}}), {{title}}.` format; `zotero`: pandoc `@citekey` + `<C-z>`
  binding). Files load alphabetically, so `zotero.lua` won and `references.lua`
  was dead weight. *Resolved 2026-11-17 (user action): `references.lua` renamed
  to `references.lua.bak` — no longer a live spec; `zotero.lua` is the sole
  bibtex setup. See §8.*
- [x] **cmp-vimtex registered twice.** `blink.lua` lists it as a dependency *and*
  `cmp-vimtex.lua` exists as its own spec. *Closed 2026-11-17 (user): listing a
  plugin both as a `dependencies` entry and as its own spec is normal — lazy.nvim
  dedupes and installs it once. Non-issue; leave as is. See §8.*
- [x] **`full_nvim_config.lua` (886 lines) was an orphaned snapshot** of an older,
  monolithic config (stale keymaps like `<Down>"j"`, no Hugo/agent bindings).
  Not required by anything. *Resolved 2026-11-17 (user): deleted after full
  profile confirmed nothing unique (old keymaps, inline lazy.nvim bootstrap,
  pre-blink plugin stack, 15+ themes now consolidated in `colorsaver.lua`).
  Note: repo is not git-tracked — deletion was permanent. See §8.*
- [ ] **Orphaned snippet files in the repo root — 37 live snippets exist only
  there.** `all_tex_snippets.snippets` (794 lines) and `tex.snippets.deprecated`
  (649 lines). LuaSnip only loads `snippets/`, so these are never active.
  **Diff result (2026-11-17):** 37 snippets exist only in the orphans — `greek`
  (`\el{}`), all theorem environments (`Cthm Dthm Lthm Mthm Pthm Rthm Tthm
  customthm thrm def example lemma prob prop fproof prf`), `tikz`, `turabian`,
  `sermon`, `fig`, `fn`, `lab`, `aref`, `eref`, `corl`, `rule`, `sec`, `sub`,
  `ssub`, `academic-standards`, `factoidbox`, `notes-list-item`,
  `retcs-verse-subsection-scripture` (ESV + Greek + `\mytranslation` block),
  `mc`, `mf`, `ms`. **User decision (2026-11-17): deferred — do nothing with the
  snippets for now. Do NOT delete the files until a rescue decision is made.**
- [x] **Stray junk at end of `after/ftplugin/tex.lua`.** Line 69 ended with a
  literal `<D-Bslash>` pasted into a comment. *Resolved 2026-11-17: removed the
  trailing `<D-Bslash>`; syntax-checked via `loadfile` (SYNTAX OK). See §8.*
- [ ] **LaTeX→MD fallback emits broken citation markup.** Success path
  (`-t markdown-citations --citeproc`) resolves to `(Author Year)` + a
  references section. The fallback (gsub `\cite{key}` → `[key]`, then
  `-t markdown`) emits escaped `\[key\]` — literal backslashes land in the
  clipboard. *Tested 2026-11-17: switching the fallback to gsub `\cite{key}` →
  `@key` + `-t markdown-citations` emits a clean `@key`, matching the
  pandoc/Zotero `@citekey` convention. Recommendation: make `@key` the fallback
  form. Awaiting approval.*
- [ ] **`spelllang = "en_us"` set globally inside `vimtex.lua`'s `init()`** — a
  side effect outside its own plugin. Move to `options.lua` or make it
  buffer-local.
- [ ] **`sessionoptions` includes `help`** — help buffers are restored into every
  session. Usually unwanted.
- [ ] **`colorsaver.lua` installs 15+ colorschemes** as hard dependencies. If only
  a few are in active rotation, trim the list to cut plugin bloat. (Deliberate
  choice to keep as-is is also acceptable — note the decision.)
- [ ] **Swapfile dir `./.swap//` is relative and double-slashed.** Swapfiles land
  in a `.swap` under whatever the CWD is, which for a file opened from another
  directory may be elsewhere. Also `.swap/` is not in `.gitignore` (repo isn't
  git-tracked currently, so this is a latent problem).
- [ ] **`updatetime = 2000`** — the comment claims it controls swapfile updates; it
  actually delays CursorHold, diagnostics, and highlight updates. 2000 ms makes
  texlab diagnostics feel sluggish. Reconsider (e.g. 300–500) if that matters.
- [ ] **`<C-z>` in insert mode (zotero.lua)** — verify it doesn't collide with
  blink.cmp or LSP defaults before relying on it. (No known collision at time
  of writing; flagging as a check, not a defect.)
