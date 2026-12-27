-- Extra autostart processes.
-- Lock immediately on boot so the Omarchy Quickshell lock screen acts as the login screen.
o.launch_on_start("sh -c \"sleep 0.8 && omarchy-system-lock\"")
