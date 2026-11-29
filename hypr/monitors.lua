-- Samsung LF24T35 (secundário), à esquerda
hl.monitor({
    output = "DP-1",
    mode = "1920x1080@74.97",
    position = "0x0",
    scale = 1,
})

-- AOC 27G2G5 (principal), à direita
hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@74.97",
    position = "1920x0",
    scale = 1,
})

-- Fallback para outros monitores
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

-- Monitor principal: AOC 27G2G5 (HDMI-A-1)
hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-1", default = true })
hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "5", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "7", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "9", monitor = "HDMI-A-1" })

-- Monitor secundário: Samsung LF24T35 (DP-1), à esquerda
hl.workspace_rule({ workspace = "2", monitor = "DP-1" })
hl.workspace_rule({ workspace = "4", monitor = "DP-1" })
hl.workspace_rule({ workspace = "6", monitor = "DP-1" })
hl.workspace_rule({ workspace = "8", monitor = "DP-1" })

-- Workspace especial
hl.workspace_rule({ workspace = "special:magic" })
