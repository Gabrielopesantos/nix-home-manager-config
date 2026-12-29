-- tmux-style keys for Rex. The prefix is Ctrl+A, as in tmux (home/terminal.nix).
local function bind(key, action, args)
	rex.bind("ctrl+a>" .. key, action, args)
end

-- Tabs (tmux windows)
bind("c", "client.tab.new")
bind("n", "client.tab.next")
bind("p", "client.tab.previous")
bind(",", "client.tab.rename")
bind("shift+7", "client.tab.close") -- &
bind("ctrl+a", "client.history.back") -- last window
for i = 1, 9 do
	bind(tostring(i), "client.tab.goto", { index = i })
end

-- Panes
bind("shift+5", "pane.split", { direction = "right" }) -- %
bind("shift+'", "pane.split", { direction = "down" }) -- "
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	bind(key, "pane.focus", { direction = direction })
	bind("shift+" .. key, "pane.resize", { direction = direction })
end
bind("z", "pane.zoom")
bind("x", "pane.close")

-- Copy, paste, config
bind("[", "pane.copy_mode")
bind("shift+p", "pane.paste")
bind("shift+r", "client.config.reload")

-- Send Ctrl+A to the program in the pane
bind("a", "pane.send_key", { key = "ctrl+a" })

-- Resize mode: Ctrl+A r, then h/j/k/l as often as necessary. Esc or Enter leaves.
rex.mode("resize", { exclusive = true })
bind("r", "client.mode.enter", { name = "resize" })
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("resize/" .. key, "pane.resize", { direction = direction })
end
rex.bind("resize/enter", "client.mode.exit")

-- Session mode: Ctrl+A s, then j/k as often as necessary. Esc or Enter leaves.
rex.mode("session", { exclusive = true })
bind("s", "client.mode.enter", { name = "session" })
rex.bind("session/j", "session.next")
rex.bind("session/k", "session.previous")
rex.bind("session/enter", "client.mode.exit")
