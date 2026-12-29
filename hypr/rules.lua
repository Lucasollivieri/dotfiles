-- Layer rules
hl.layer_rule({
    name = "swaync-cc",
    match = { namespace = "swaync-control-center" },
    blur = true,
    ignore_alpha = 0.5,
    animation = "slide right",
})

hl.layer_rule({
    name = "swaync-notif",
    match = { namespace = "swaync-notification-window" },
    blur = true,
    ignore_alpha = 0.5,
    animation = "slide right",
})

hl.layer_rule({
    name = "rofi",
    match = { namespace = "rofi" },
    blur = true,
    ignore_alpha = 0.0,
})

-- Window rules
hl.window_rule({
    name = "no-blur-xwayland",
    match = { xwayland = true },
    no_blur = true,
})

hl.window_rule({
    name = "center-file-pickers",
    match = { class = "^([Xx]dg-desktop-portal-gtk|[Xx]dg-desktop-portal-gnome|[Xx]dg-desktop-portal-kde|[Xx]dg-desktop-portal-hyprland)$" },
    float = true,
    center = true,
    no_shadow = true,
    no_blur = true,
    border_size = 0,
    rounding = 10,
    -- Preserve the file chooser's native size; fixed sizing causes oversized dialogs.
})

hl.window_rule({
    name = "center-file-dialog-titles",
    match = { title = "^(Abrir arquivo|Open File|Salvar como|Save As|Selecionar arquivo|Select a File|Escolher arquivo|Choose Files|Abrir pastas?|Open Folder|Enviar arquivo|File Upload|.*wants to open.*|.*wants to save.*|.*quer abrir.*|.*quer salvar.*)$" },
    float = true,
    center = true,
    -- Preserve the file chooser's native size; fixed sizing causes oversized dialogs.
})

hl.window_rule({
    name = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin = true,
    opacity = "1.0 override",
})

local browsers = { "firefox", "google-chrome", "chromium", "brave", "zen-browser" }
for _, b in ipairs(browsers) do
    hl.window_rule({
        name = "browser-opacity-" .. b,
        match = { class = "^(" .. b .. ")$" },
        opacity = "1.0 override",
    })
end

hl.window_rule({
    name = "kitty-opacity",
    match = { class = "^(kitty)$" },
    opacity = "0.96 override",
})

hl.window_rule({
    name = "neovide-opacity",
    match = { class = "^(neovide)$" },
    opacity = "0.95 override",
})
