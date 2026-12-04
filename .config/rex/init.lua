-- Rex config — reload with `rex config reload`, validate with `rex config check`
-- Docs: https://www.superlogical.com/rex/docs/customize/config


-- ——— Keybindings ———

-- Option+Delete Hermes hack. Remove once PR #152193 is merged and Hermes is updated.
rex.bind("alt+backspace", "pane.send_key", { key = "ctrl+w" })


-- ——— Rex Program Resume ———

-- NeoVim (default profile)
rex.set("resume.trust.nvim", {
  command = { "nvim", "-S", rex.match.under("~/.local/state/nvim/sessions") },
})

-- Hermes (default profile)
rex.set("resume.trust.hermes", {
  command = {
    "/Users/vishudh/.hermes/hermes-agent/.hermes/bin/hermes",
    "-p", "default", { "--cli", "--tui" },
  },
  -- Hermes also uses session IDs with a local- prefix.
  flags = { ["--resume"] = { "keep", values = 1 } },
})

-- Yazi
rex.set("resume.trust.yazi", {
  command = { "yazi" },
  detect = true,
  -- The y shell wrapper uses a temporary file to receive Yazi's final directory.
  flags = { ["--cwd-file"] = { "drop", values = 1 } },
})

-- Lazygit
rex.set("resume.trust.lazygit", { command = { "lazygit" }, detect = true })

-- Spotify Player
rex.set("resume.trust.spotify-player", { command = { "spotify_player" }, detect = true })

-- Lig
rex.set("resume.trust.lig", {
  command = { { "lig", "/opt/homebrew/Cellar/lig/1.4.8/bin/lig" }, "shell" },
  flags = { ["--shell"] = { "keep", values = 1 }, ["--login"] = "keep" },
})
