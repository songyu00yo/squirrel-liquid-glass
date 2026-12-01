local noop, accepted = 2, 1
local backslash, space, tab, shift_tab, caps_lock = 92, 32, 0xff09, 0xfe20, 0xffe5

local function init(env)
  env.page_size = env.engine.schema.page_size
end

local function process(key, env)
  if key:release() or key:ctrl() or key:alt() or key:super() then
    return noop
  end

  local ctx = env.engine.context
  local code = key.keycode
  if ctx.input == "" and code == backslash then
    ctx:push_input("\\")
    return accepted
  end
  if ctx.input:sub(1, 1) ~= "\\" or code == caps_lock then
    return noop
  end

  if ctx:has_menu() then
    if code == tab or code == shift_tab then
      local backwards = key:shift() or code == shift_tab
      env.engine:process_key(KeyEvent(backwards and "Up" or "Down"))
      return accepted
    end
    if not key:shift() and code >= 49 and code < 49 + env.page_size then
      local selected = ctx.composition:back().selected_index
      local page_start = selected - selected % env.page_size
      ctx:select(page_start + code - 49)
      return accepted
    end
  end

  if code == space and not key:shift() then
    if not ctx:confirm_current_selection() then
      ctx:commit()
    end
    return accepted
  end
  if code > space and code <= 126 then
    local character = string.char(code)
    if key:caps() and character:match("%a") then
      -- Caps Lock selects English mode. Shift still controls LaTeX command case.
      character = key:shift() and character:upper() or character:lower()
    end
    ctx:push_input(character)
    return accepted
  end
  if key:caps() and code >= 0xff08 and code < 0xffe1 then
    -- Let the native selector and editor handle navigation, deletion and Return.
    local modifiers = key:shift() and 1 or 0
    if env.engine:process_key(KeyEvent(code, modifiers)) then
      return accepted
    end
  end
  return noop
end

local function segment(segmentation)
  local input = segmentation.input
  if segmentation:get_current_start_position() ~= 0 or input:sub(1, 1) ~= "\\" then
    return true
  end
  local math = Segment(0, #input)
  math.tags = Set({ "math" })
  segmentation:add_segment(math)
  return false
end

return {
  processor = { init = init, func = process },
  segmentor = segment,
}
