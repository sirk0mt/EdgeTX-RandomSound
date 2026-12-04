-- RandomSound: wspolna logika dla skryptow funkcyjnych rs1..rs8
-- Wywolanie: loadScript("/SCRIPTS/RNDSND/core.lua")(numer_slotu)

local slot = ...
local cfg = loadScript("/SCRIPTS/RNDSND/cfg.lua")()

local played = false
local seeded = false
local lastFile = nil

local function isWav(name)
  return string.sub(name, 1, 1) ~= "."           -- pomija ukryte, np. "._a.wav" z macOS
     and string.lower(string.sub(name, -4)) == ".wav"
end

-- Buduje liste plikow do losowania wedlug trybu slotu
local function collect()
  local s = cfg.load(slot)[slot]
  local list = {}
  if s.mode == "list" then
    for i = 1, #s.files do
      if fstat(s.files[i]) then list[#list + 1] = s.files[i] end  -- tylko istniejace
    end
  elseif s.folder then
    pcall(function()
      for name in dir(s.folder) do
        if isWav(name) then list[#list + 1] = s.folder .. "/" .. name end
      end
    end)
  end
  return list
end

local function run()
  if played then return end
  played = true
  local list = collect()            -- swieza lista: zmiany z narzedzia dzialaja od razu
  if #list == 0 then return end
  if not seeded then
    math.randomseed(getTime())
    seeded = true
  end
  local f
  repeat
    f = list[math.random(#list)]
  until #list < 2 or f ~= lastFile  -- bez powtorki dwa razy z rzedu
  lastFile = f
  playFile(f)
end

local function background()
  played = false
end

return { run = run, background = background }
