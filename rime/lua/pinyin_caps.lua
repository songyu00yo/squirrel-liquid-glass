-- Dismiss a next-word suggestion before Caps Lock changes the input mode.
return function(key, env)
  if key.keycode == 0xffe5 and not key:release() then
    local ctx = env.engine.context
    if ctx.input == "" and ctx:has_menu() then
      env.engine:process_key(KeyEvent("Escape"))
    end
  end
  return 2
end
