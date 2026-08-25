local keymap = function(tbl)
  local opts = { noremap = true, silent = true }
  local mode = tbl["mode"]
  tbl["mode"] = nil
  local bufnr = tbl["bufnr"]
  tbl["bufnr"] = nil

  for k, v in pairs(tbl) do
    if tonumber(k) == nil then
      opts[k] = v
    end
  end

  if bufnr ~= nil then
    vim.api.nvim_buf_set_keymap(bufnr, mode, tbl[1], tbl[2], opts)
  else
    vim.api.nvim_set_keymap(mode, tbl[1], tbl[2], opts)
  end
end

local imap = function(tbl)
  tbl["mode"] = "i"
  keymap(tbl)
end

local nmap = function(tbl)
  tbl["mode"] = "n"
  keymap(tbl)
end

local vmap = function(tbl)
  tbl["mode"] = "v"
  keymap(tbl)
end

local xmap = function(tbl)
  tbl["mode"] = "x"
  keymap(tbl)
end

local tmap = function(tbl)
  tbl["mode"] = "t"
  keymap(tbl)
end

-- Fast save
nmap({ "<leader>w", ":w<cr>" })

-- Select all do not map due to increment
-- nmap({ "<C-a>", "gg<S-v>G" })

-- Split window
nmap({ "ss", ":split<Return><C-w>w" })
nmap({ "sv", ":vsplit<Return><C-w>w" })

-- Move window
nmap({ "<Space>", "<C-w>w" })

-- Resize window
nmap({ "<C-w><left>", "<C-w><" })
nmap({ "<C-w><right>", "<C-w>>" })
nmap({ "<C-w><up>", "<C-w>+" })
nmap({ "<C-w><down>", "<C-w>-" })

-- no arrow keys
nmap({ "<Left>", ':echo "Use h"<CR>' })
nmap({ "<Right>", ':echo "Use l"<CR>' })
nmap({ "<Up>", ':echo "Use k"<CR>' })
nmap({ "<Down>", ':echo "Use j"<CR>' })

imap({ "<Left>", "" })
imap({ "<Right>", "" })
imap({ "<Up>", "" })
imap({ "<Down>", "" })

nmap({ "J", "mzJ`z" })

nmap({ "<C-d>", "<c-d>zz" })
nmap({ "<C-u>", "<c-u>zz" })
nmap({ "n", "nzzzv" })
nmap({ "N", "Nzzzv" })

-- open definition in vert split
nmap({ "vgd", "<C-w>v<C-]>" })

-- Relace in visual mode without changing register
xmap({ "<leader>p", [["_dP]] })

nmap({ "<leader>y", [["+y]] })
vmap({ "<leader>y", [["+y]] })

nmap({ "<leader>Y", [["+Y]] })
vmap({ "<leader>Y", [["+Y]] })

nmap({ "<leader>c", [["_c]] })
vmap({ "<leader>c", [["_c]] })

vmap({ "J", ":m '>+1<CR>gv=gv" })
vmap({ "K", ":m '<-2<CR>gv=gv" })

tmap({ "<Esc>", "<C-\\><C-n>" })
