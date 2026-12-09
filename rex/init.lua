-- tmux (~/.tmux.conf), prefix ctrl+t
rex.bind("ctrl+t>t", "pane.send_key", { key = "ctrl+t" })
rex.bind("ctrl+t>shift+r", "client.config.reload")
rex.bind("ctrl+t>c", "client.tab.new")
rex.bind("ctrl+t>x", "pane.close")
rex.bind("ctrl+t>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+t>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+t>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+t>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+t>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+t>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+t>n", "client.tab.next")
rex.bind("ctrl+t>p", "client.tab.previous")
rex.bind("ctrl+t>shift+n", "session.next")
rex.bind("ctrl+t>shift+p", "session.previous")
rex.bind("ctrl+t>ctrl+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+t>ctrl+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+t>ctrl+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+t>ctrl+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+t>ctrl+w", "pane.split", { direction = "down" })

-- tmux `bind -r`: Rex has no repeat timer, so ctrl+t then r enters a mode
-- where these keys repeat without the prefix; enter or escape leaves it.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+t>r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/h", "pane.focus", { direction = "left" })
rex.bind("repeat/j", "pane.focus", { direction = "down" })
rex.bind("repeat/k", "pane.focus", { direction = "up" })
rex.bind("repeat/l", "pane.focus", { direction = "right" })
rex.bind("repeat/n", "client.tab.next")
rex.bind("repeat/p", "client.tab.previous")
rex.bind("repeat/shift+n", "session.next")
rex.bind("repeat/shift+p", "session.previous")
rex.bind("repeat/ctrl+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/ctrl+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/ctrl+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/ctrl+l", "pane.resize", { amount = 5, direction = "right" })

-- Herdr (~/.config/herdr/config.toml), prefix ctrl+t
rex.bind("ctrl+t>down", "session.next")
rex.bind("ctrl+t>up", "session.previous")

-- Start or find work in Rex.
rex.bind("cmd+r", "pane.view_activity")

-- Some machines only have the dotfiles checkout.
local launcher_loaded, launcher_error = pcall(require, "rex_ghq_session")
if launcher_loaded then
  rex.bind("shift+cmd+k", "ghq_start_session")
elseif not tostring(launcher_error):find("module rex_ghq_session not found:", 1, true) then
  error(launcher_error, 0)
end
