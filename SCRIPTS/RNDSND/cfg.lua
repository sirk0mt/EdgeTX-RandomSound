-- RandomSound: odczyt i zapis konfiguracji (wspolne dla narzedzia i skryptow rsN)
--
-- Format /SCRIPTS/RNDSND/config.txt:
--   1.mode=folder              tryb slotu: folder | list
--   1.folder=/SOUNDS/pl/moje   folder do losowania (tryb folder)
--   1.file=/SOUNDS/pl/a.wav    plik na liscie (tryb list), kazdy w osobnej linii

local CONFIG = "/SCRIPTS/RNDSND/config.txt"
local M = {}

function M.newSlot()
  return { mode = "folder", folder = nil, files = {} }
end

local function readAll(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local parts = {}
  while true do
    local chunk = io.read(f, 1024)
    if not chunk or #chunk == 0 then break end
    parts[#parts + 1] = chunk
  end
  io.close(f)
  return table.concat(parts)
end

-- Zwraca tabele slotow 1..n
function M.load(n)
  local slots = {}
  for i = 1, n do slots[i] = M.newSlot() end
  local data = readAll(CONFIG)
  if not data then return slots end
  for line in string.gmatch(data, "[^\r\n]+") do
    local i, key, val = string.match(line, "^(%d+)%.(%a+)=(.+)$")
    if not i then                                  -- stary format "1=/folder"
      i, val = string.match(line, "^(%d+)=(.+)$")
      key = "folder"
    end
    local s = slots[tonumber(i or "")]
    if s then
      if key == "mode" then
        s.mode = (val == "list") and "list" or "folder"
      elseif key == "folder" then
        s.folder = val
      elseif key == "file" then
        s.files[#s.files + 1] = val
      end
    end
  end
  return slots
end

-- Zapisuje wszystkie sloty; zwraca true przy powodzeniu
function M.save(slots)
  local f = io.open(CONFIG, "w")
  if not f then return false end
  for i = 1, #slots do
    local s = slots[i]
    if s.folder or #s.files > 0 then
      io.write(f, i .. ".mode=" .. s.mode .. "\n")
      if s.folder then io.write(f, i .. ".folder=" .. s.folder .. "\n") end
      for j = 1, #s.files do io.write(f, i .. ".file=" .. s.files[j] .. "\n") end
    end
  end
  io.close(f)
  return true
end

return M
