-- Change the default Omarchy look'n'feel.

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
hl.config({
  general = {
    -- Set default layout to monocle instead of dwindle (tiled).
    layout = "monocle",
    -- Reduce inner gap (3 per side = 6px between windows) to match 6px outer gap.
    gaps_in = 3,
    gaps_out = 6,
    -- Remove border color when a window is active.
    col = {
      active_border = "rgba(00000000)",
    },
  },

  decoration = {
    -- Use rounded window corners.
    rounding = 10,
    active_opacity = 1.0,
    inactive_opacity = 0.8,
    blur = {
      enabled = true,
      size = 6,
      passes = 3,
    },
  },

  group = {
    col = {
      border_active = "rgba(00000000)",
    },
  },

  cursor = {
    no_warps = true,
    warp_on_change_workspace = 0,
  },
})

-- Enable slide/swipe animation when switching workspaces.
hl.animation({ leaf = "workspaces", enabled = true, speed = 4.5, bezier = "easeOutQuint", style = "slide" })

-- hl.config({
--   general = {
--     -- No gaps between windows or borders.
--     gaps_in = 0,
--     gaps_out = 0,
--     border_size = 0,
--
--     -- Change to niri-like side-scrolling layout.
--     layout = "scrolling",
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- hl.config({
--   decoration = {
--     -- Use round window corners.
--     rounding = 8,
--
--     -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
--     dim_inactive = true,
--     dim_strength = 0.15,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })
