-- Rex config — reload with `rex config reload`, validate with `rex config check`
-- Docs: https://www.superlogical.com/rex/docs/customize/config

-- ——— Keybindings ———

-- Option+Delete Hermes hack. Remove once PR #152193 is merged and Hermes is updated.
rex.bind("alt+backspace", "pane.send_key", { key = "ctrl+w" })

-- Allow Rex to reopen Neovim from the session directory.
rex.set("resume.trust.nvim", {
  command = { "nvim", "-S", rex.match.under("~/.local/state/nvim/sessions") },
})

-- Allow Rex to resume Hermes CLI or TUI chats in the default profile.
rex.set("resume.trust.hermes", {
  command = {
    "/Users/vishudh/.hermes/hermes-agent/.hermes/bin/hermes",
    "-p", "default", { "--cli", "--tui" },
  },
  -- Hermes also uses session IDs with a local- prefix.
  flags = { ["--resume"] = { "keep", values = 1 } },
})
