-- Ember palette (see dotfiles/ember/README.md). Values are "rrggbb" without '#'.
local c = {
    black     = "000000",
    base      = "0a0a0a",
    surface   = "120f0e",
    raised    = "1c1817",
    border    = "2a2524",
    border_hi = "3a3433",
    faint     = "6f6e6e",
    muted     = "989898",
    fg        = "e7e7e7",
    bright    = "f8f8f8",
    accent    = "d2b5ab",
    accent_hi = "ffe6d5",
    rose      = "8f6f6e",
    blood     = "483938",
    red       = "c25b56",
    amber     = "c9a26b",
    green     = "8fa98a",
}

-- rgba("accent", "ff") -> "rgba(d2b5abff)"
function c.rgba(name, alpha)
    return "rgba(" .. c[name] .. (alpha or "ff") .. ")"
end

return c
