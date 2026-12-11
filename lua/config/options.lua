local options = {

   -- GENERAL
   timeoutlen = 500, -- time to wait for a mapped sequence to complete (in milliseconds)
   -- updatetime = 200, -- faster completion (4000ms default)
   -- SWAP, RECOVERY, SESSIONS
   swapfile = true, -- creates a swapfile
   directory = "./.swap//", -- place swapfile in same subdirectory with the edited file
   undofile = true, -- enable persistent undo
   writebackup = true, -- changed this (original :if a file is being edited by another program, it is not allowed to be edited
   updatecount = 150, -- how many char before swp is updated
   updatetime = 2000, -- how often swp files is updated in ms
   -- autochdir = true,               -- changes the working directory to the directory of the current file
   sessionoptions = "buffers,curdir,folds,help,tabpages,winsize,terminal,localoptions",
   scrolloff = 0, -- 999 centers the current line when moving (after experimenting with this, it creates all kinds of problems and artifacts, leave disabled)

   -- APPEARANCE
   number = true, -- set numbered lines
   relativenumber = true, -- set relative numbered lines
   numberwidth = 4, -- set number column width to 2 {default 4}
   signcolumn = "yes", -- always show the sign column, otherwise it would shift the text each time
   cursorline = true, -- highlight the current line
   wrap = true, -- display lines as one long line
   showbreak = " ", -- set indent of wrapped lines

   -- INDENT
   tabstop = 3, -- insert 3 spaces for a tab
   shiftwidth = 3, -- the number of spaces inserted for each indentation
   softtabstop = 3, -- insert 3 spaces for a tab
   expandtab = true, -- convert tabs to spaces
   smartindent = true,
   breakindent = true, -- tab wrapped lines
   linebreak = true, -- companion to wrap, don't split words
}

-- turns on all values in options table above
for k, v in pairs(options) do
   vim.opt[k] = v
end
