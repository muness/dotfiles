-- The shell reserves the camera strip on this MacBook. Hyprland's true
-- fullscreen ignores reservations; maximized geometry honors them.
local panel = "eDP-1"
local safe, fromMax = "cutout-fullscreen", "cutout-fullscreen-from-max"
local lastMax = {}

local function onPanel(w)
  local m = w.monitor
  -- Supersampling scales both dimensions, with up to two rows of rounding.
  -- A cropped 16:10 mode does not include the camera strip.
  return m and m.name == panel and m.width >= 3024 and
    math.abs(m.height - 1964 * m.width / 3024) <= 2
end

local function state(w, internal, client)
  hl.dispatch(hl.dsp.window.fullscreen_state({
    window = w, internal = internal, client = client, layout_aware = false,
  }))
end

local function tag(w, change)
  hl.dispatch(hl.dsp.window.tag({ window = w, tag = change }))
end

-- Only strip decorations from our split fullscreen, not ordinary maximization.
for _, marker in ipairs({ safe, fromMax }) do
  local rule = { match = { tag = marker, fullscreen_state_internal = 1, fullscreen_state_client = 2 },
    decorate = false, border_size = 0, rounding = 0, no_shadow = true }
  if hl.plugin.hyprbars then rule["hyprbars:no_bar"] = true end
  hl.window_rule(rule)
end

local function reconcile(w)
  if not w or not w.mapped then return end
  local internal, client = w.fullscreen, w.fullscreen_client
  local restore = o.has_tag(w, fromMax)
  local managed = restore or o.has_tag(w, safe)
  if onPanel(w) and internal == 2 and client == 2 then
    if not managed then tag(w, "+" .. (lastMax[w.address] and fromMax or safe)) end
    state(w, 1, 2)
    -- fullscreen_state decouples future requests too. Resync them so that
    -- an application's own unfullscreen request leaves maximized geometry.
    hl.dispatch(hl.dsp.window.set_prop({ window = w, prop = "sync_fullscreen", value = "1" }))
  elseif managed and internal == 1 and client == 2 and not onPanel(w) then
    state(w, 2, 2)
  elseif managed and client ~= 2 then
    tag(w, "-" .. (restore and fromMax or safe))
    if restore and internal == 0 and client == 0 then state(w, 1, 1) end
  end
  lastMax[w.address] = w.fullscreen == 1 and w.fullscreen_client == 1 or nil
end

-- Fullscreen and move events are emitted mid-transition. Work with the
-- committed state, never whichever window happens to have keyboard focus.
local function afterTransition(w)
  hl.timer(function() reconcile(w) end, { type = "oneshot", timeout = 1 })
end
local function refresh()
  for _, w in ipairs(hl.get_windows()) do afterTransition(w) end
end
hl.on("window.fullscreen", afterTransition)
hl.on("window.open", afterTransition)
hl.on("window.move_to_workspace", afterTransition)
hl.on("window.close", function(w) lastMax[w.address] = nil end)
hl.on("workspace.move_to_monitor", function(ws)
  for _, w in ipairs(ws:get_windows()) do afterTransition(w) end
end)
hl.on("monitor.layout_changed", refresh)
hl.on("config.reloaded", refresh)

local function toggle(w)
  if not w then return end
  if onPanel(w) and w.fullscreen == 1 and w.fullscreen_client == 2 and
     (o.has_tag(w, safe) or o.has_tag(w, fromMax)) then
    local previous = o.has_tag(w, fromMax) and 1 or 0
    state(w, previous, previous)
  else
    hl.dispatch(hl.dsp.window.fullscreen({ window = w, mode = "fullscreen" }))
  end
end
o.rebind("SUPER + F", "Full screen", function() toggle(hl.get_active_window()) end)
return toggle
