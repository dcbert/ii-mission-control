-- ii-mission-control: square windows, hard borders, no blur or shadow.
hl.config({
    general = {
        border_size = 1,
        col = {
            active_border = "rgba(ffffffff)",
            inactive_border = "rgba(3a3a3aff)",
        },
    },
    decoration = {
        rounding = 0,
        rounding_power = 2,
        blur = { enabled = false },
        shadow = { enabled = false },
    },
    misc = {
        background_color = "rgba(000000ff)",
    },
})

hl.window_rule({ match = { pin = 1 }, border_color = "rgba(ffffffff) rgba(8a8a8aff)" })
