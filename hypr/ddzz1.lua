-- ddzz1 keybinds, autostart and window look for the Lua Hyprland config.
local bin = os.getenv("HOME") .. "/.local/bin/"
local ddzz1 = bin .. "ddzz1"

hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd(ddzz1 .. " run --replace")
    hl.exec_cmd("wl-paste --watch cliphist store")
end)

hl.bind("SUPER + Space", hl.dsp.exec_cmd(ddzz1 .. " launcher"))
hl.bind("SUPER + G", hl.dsp.exec_cmd(ddzz1 .. " wallpaper"))
hl.bind("SUPER + K", hl.dsp.exec_cmd(ddzz1 .. " power"))
hl.bind("SUPER + L", hl.dsp.exec_cmd(ddzz1 .. " lock"))
hl.bind("SUPER + V", hl.dsp.exec_cmd(ddzz1 .. " clipboard"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -q set 5%+; " .. ddzz1 .. " osd bright"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -q set 5%-; " .. ddzz1 .. " osd bright"), { locked = true, repeating = true })
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd(ddzz1 .. " lock"), { locked = true })

-- window look
hl.config({decoration={rounding=10,blur={enabled=true,size=10,passes=4,new_optimizations=true,xray=false,ignore_opacity=true}},general={border_size=2,gaps_in=4,gaps_out=4}})
hl.workspace_rule({workspace="w[tv1]s[false]",gaps_out=14})
hl.workspace_rule({workspace="f[1]s[false]",gaps_out=14})
hl.layer_rule({ match = { namespace = "ddzz1-(bar|toasts)" }, blur = true, ignore_alpha = 0.05 })
