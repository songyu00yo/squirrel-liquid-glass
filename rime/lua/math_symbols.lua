-- The upstream rime_latex table is read unchanged. Local rows have priority.
local styles = {
  { "Bbb", "mathbb" }, { "mscr", "mathcal" }, { "mscr", "mathscr" },
  { "mit", "mathit" }, { "mbf", "mathbf" }, { "mfrak", "mathfrak" },
  { "msans", "mathsf" }, { "mtt", "mathtt" },
}
local digits = {
  zero = "0", one = "1", two = "2", three = "3", four = "4",
  five = "5", six = "6", seven = "7", eight = "8", nine = "9",
}

local function add(env, glyph, code, comment)
  local key = code:sub(2, 2)
  local bucket = env.entries[key] or {}
  env.entries[key] = bucket
  bucket[#bucket + 1] = { glyph, code, comment or code }
end

local function load(env, filename, upstream)
  local file, err = io.open(env.directory .. filename, "r")
  if not file then
    log.error(err)
    return
  end
  for line in file:lines() do
    local glyph, code, comment = line:match("^([^\t]+)\t(\\[^\t\r]+)\t?([^\t\r]*)")
    if glyph and glyph:sub(1, 1) ~= "#" then
      add(env, glyph, code, comment ~= "" and comment or nil)
      if not upstream and comment ~= code and comment:match("^\\[!-~]+$") then
        add(env, glyph, comment, comment)
      end
      if upstream then
        for _, style in ipairs(styles) do
          local argument = code:match("^\\" .. style[1] .. "(%a+)$")
          if argument then
            argument = digits[argument] or argument
            local command = "\\" .. style[2]
            add(env, glyph, command .. "{" .. argument .. "}", command .. "{" .. argument .. "}")
            if not argument:match("^%d$") then
              add(env, glyph, command .. argument, command .. "{" .. argument .. "}")
            end
          end
        end
      end
    end
  end
  file:close()
end

local function init(env)
  env.directory = rime_api.get_user_data_dir() .. "/math-data/"
  env.entries = {}
  load(env, "local.tsv", false)
  load(env, "upstream.tsv", true)
end

local function translate(input, seg, env)
  if input:sub(1, 1) ~= "\\" then return end
  -- Leave these prefixes open for literal digits before enabling number selection.
  if input == "\\" or input == "\\_" or input == "\\^" or input:sub(-1):match("[_{]") then
    return
  end
  local bucket = env.entries[input:sub(2, 2)] or {}
  local seen = {}
  for _, exact in ipairs({ true, false }) do
    for _, entry in ipairs(bucket) do
      local glyph, code, comment = table.unpack(entry)
      local matches = exact and code == input
        or not exact and code:sub(1, #input) == input
      if matches and not seen[glyph] then
        seen[glyph] = true
        yield(Candidate("math", seg.start, seg._end, glyph, comment))
      end
    end
  end
end

return { init = init, func = translate }
