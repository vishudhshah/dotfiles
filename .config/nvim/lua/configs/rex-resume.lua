-- Autosave the Neovim workspace and report its session to Rex via OSC 7577 for server restart recovery.
local token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil

if not token or token == "" or vim.uv.guess_handle(2) ~= "tty" then
  return
end

local session_dir = vim.fn.expand "~/.local/state/nvim/sessions"
local group = vim.api.nvim_create_augroup("RexResume", { clear = true })

local function save()
  require("persistence").save()
end

vim.api.nvim_create_user_command("RexSaveSession", save, { desc = "Save the current workspace for Rex resume" })

local function report()
  local session = vim.uv.fs_realpath(vim.v.this_session)
  if not session or not vim.startswith(session, session_dir .. "/") then
    return
  end

  local argv = vim.tbl_map(vim.base64.encode, { "nvim", "-S", session })
  -- Neovim's terminal UI is the parent process that Rex sees.
  local body = ("pid=%d:time=%d:argv=%s"):format(vim.uv.os_getppid(), os.time(), table.concat(argv, ","))
  local mac = vim.fn.sha256(body .. ":" .. token)
  io.stderr:write("\27]7577;", body, ":mac=", mac, "\27\\")
  io.stderr:flush()
end

vim.api.nvim_create_autocmd({ "SessionWritePost", "SessionLoadPost" }, {
  group = group,
  callback = report,
})

local pending_save
vim.api.nvim_create_autocmd({
  "VimEnter", "BufAdd", "BufDelete", "BufEnter", "WinEnter", "WinClosed", "WinResized", "TabEnter", "DirChanged",
}, {
  group = group,
  callback = function()
    if pending_save then
      pending_save:close()
    end
    pending_save = vim.defer_fn(function()
      pending_save = nil
      local persistence = package.loaded.persistence
      if not persistence or not persistence.active() then
        return
      end
      for _, buffer in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buffer].buflisted and vim.bo[buffer].buftype == "" and vim.api.nvim_buf_get_name(buffer) ~= "" then
          save()
          return
        end
      end
    end, 750)
  end,
})
