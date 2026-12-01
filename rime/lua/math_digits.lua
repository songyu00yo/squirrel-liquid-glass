-- The native selector claims digits even when the current segment has no candidates.
return function(key, env)
  local ctx = env.engine.context
  local code = key.keycode
  if code >= 48 and code <= 57 and ctx:is_composing() and not ctx:has_menu()
      and not (key:release() or key:ctrl() or key:alt() or key:super() or key:shift()) then
    ctx:push_input(string.char(code))
    return 1
  end
  return 2
end
