-- Xiaomi Pad 5 Pro (elish) display: 1600x2560@120 rotated right (transform 3), scale 1.6
hl.monitor({ output = "DSI-1", mode = "1600x2560@120", position = "0x0", scale = 1.6, transform = 3 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local omarchy_gdk_scale = 2
hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.env("GTK_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
