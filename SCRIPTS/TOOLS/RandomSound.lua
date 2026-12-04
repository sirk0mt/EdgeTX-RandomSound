local toolName = "TNS|Random Sound|TNE"
-- Konfiguracja RandomSound: sloty 1..8, kazdy w trybie FOLDER albo LISTA PLIKOW.
-- Slot N odpowiada skryptowi funkcyjnemu rsN (Funkcje specjalne -> Lua Script).

local START = "/SOUNDS"
local SLOTS = 8

local cfg = loadScript("/SCRIPTS/RNDSND/cfg.lua")()
local slots = {}

local screen = "slots"        -- slots | menu | list | browse
local pos = { slots = { 1, 1 }, menu = { 1, 1 }, list = { 1, 1 }, browse = { 1, 1 } }
local curSlot = 1
local browseKind = "folder"   -- folder: wybor folderu, file: wybor plikow
local browsePath = START
local browseDirs, browseWavs = {}, {}
local lastFileDir = START

local items, title, dirty = {}, "", true
local message, messageTime = nil, 0
local lineH, maxChars, rows

---------------------------------------------------------------- pomocnicze

local function msg(t)
  message, messageTime = t, getTime()
end

local function save()
  if not cfg.save(slots) then msg("Blad zapisu! Brak /SCRIPTS/RNDSND?") end
end

local function join(path, name)
  if path == "/" then return "/" .. name end
  return path .. "/" .. name
end

local function parent(path)
  local p = string.match(path, "^(.*)/[^/]+$")
  if not p or p == "" then return "/" end
  return p
end

local function isDir(path)
  local st = fstat(path)
  if not st or not st.attrib then return false end
  return math.floor(st.attrib / 16) % 2 == 1   -- bit AM_DIR (0x10)
end

local function nice(path)
  if string.sub(path, 1, #START + 1) == START .. "/" then
    return string.sub(path, #START + 2)
  end
  return path
end

local function shorten(s, n)
  if #s <= n then return s end
  return ".." .. string.sub(s, -(n - 2))
end

local function indexOf(list, v)
  for i = 1, #list do
    if list[i] == v then return i end
  end
  return nil
end

local function lowerSort(t)
  table.sort(t, function(a, b) return string.lower(a) < string.lower(b) end)
end

local function setScreen(s)
  screen = s
  dirty = true
end

local function openBrowse(kind, path)
  browseKind, browsePath = kind, path
  browseDirs, browseWavs = {}, {}
  pcall(function()
    for name in dir(path) do
      if string.sub(name, 1, 1) ~= "." then
        if string.lower(string.sub(name, -4)) == ".wav" then
          browseWavs[#browseWavs + 1] = name
        elseif isDir(join(path, name)) then
          browseDirs[#browseDirs + 1] = name
        end
      end
    end
  end)
  lowerSort(browseDirs)
  lowerSort(browseWavs)
  if kind == "file" then lastFileDir = path end
  pos.browse = { 1, 1 }
  setScreen("browse")
end

local function summary(s)
  if s.mode == "list" then
    return "lista (" .. #s.files .. ")"
  end
  return s.folder and nice(s.folder) or "---"
end

---------------------------------------------------------------- ekrany

local function add(label, act)
  items[#items + 1] = { label = label, act = act }
end

local function build()
  items = {}
  local s = slots[curSlot]

  if screen == "slots" then
    title = "Random Sound"
    for i = 1, SLOTS do
      add("rs" .. i .. ": " .. summary(slots[i]), function()
        curSlot = i
        pos.menu = { 1, 1 }
        setScreen("menu")
      end)
    end

  elseif screen == "menu" then
    title = "rs" .. curSlot
    add("Tryb: " .. (s.mode == "list" and "LISTA PLIKOW" or "FOLDER"), function()
      s.mode = (s.mode == "list") and "folder" or "list"
      save()
      dirty = true
    end)
    add("Folder: " .. (s.folder and nice(s.folder) or "---"), function()
      local start = (s.folder and isDir(s.folder)) and s.folder or START
      openBrowse("folder", start)
    end)
    add("Lista plikow: " .. #s.files, function()
      pos.list = { 1, 1 }
      setScreen("list")
    end)
    add("Wyczysc slot", function()
      slots[curSlot] = cfg.newSlot()
      save()
      msg("Wyczyszczono")
      dirty = true
    end)

  elseif screen == "list" then
    title = "rs" .. curSlot .. " lista (" .. #s.files .. ")"
    add("[+ Dodaj pliki]", function()
      openBrowse("file", isDir(lastFileDir) and lastFileDir or START)
    end)
    for i = 1, #s.files do
      add(nice(s.files[i]), function()
        table.remove(s.files, i)
        save()
        msg("Usunieto z listy")
        dirty = true
      end)
    end

  elseif screen == "browse" then
    title = browsePath
    if browseKind == "folder" then
      add("[Wybierz: " .. #browseWavs .. " wav]", function()
        s.folder = browsePath
        s.mode = "folder"
        save()
        msg("Tryb: folder")
        setScreen("menu")
      end)
    end
    if browsePath ~= "/" then
      add("..", function() openBrowse(browseKind, parent(browsePath)) end)
    end
    for i = 1, #browseDirs do
      add(browseDirs[i] .. "/", function()
        openBrowse(browseKind, join(browsePath, browseDirs[i]))
      end)
    end
    if browseKind == "file" then
      for i = 1, #browseWavs do
        local p = join(browsePath, browseWavs[i])
        local mark = indexOf(s.files, p) and "[x] " or "[ ] "
        add(mark .. browseWavs[i], function()
          local k = indexOf(s.files, p)
          if k then
            table.remove(s.files, k)
          else
            s.files[#s.files + 1] = p
            if s.mode ~= "list" then
              s.mode = "list"
              msg("Tryb: lista plikow")
            end
          end
          save()
          dirty = true
        end)
      end
    end
  end
  dirty = false
end

---------------------------------------------------------------- rysowanie

local function draw()
  local p = pos[screen]
  lcd.clear()
  lcd.drawFilledRectangle(0, 0, LCD_W, lineH, SOLID)
  lcd.drawText(2, 1, shorten(title, maxChars), INVERS)
  for r = 0, rows - 1 do
    local idx = p[2] + r
    if idx > #items then break end
    local flags = (idx == p[1]) and INVERS or 0
    lcd.drawText(2, lineH * (r + 1) + 1, shorten(items[idx].label, maxChars), flags)
  end
  if message then
    if getTime() - messageTime < 150 then
      lcd.drawText(2, LCD_H - lineH, message, INVERS)
    else
      message = nil
    end
  end
end

local function fixPos()
  local p, n = pos[screen], #items
  if p[1] > n then p[1] = n end
  if p[1] < 1 then p[1] = 1 end
  if p[1] < p[2] then p[2] = p[1] end
  if p[1] > p[2] + rows - 1 then p[2] = p[1] - rows + 1 end
end

---------------------------------------------------------------- glowna petla

local function init()
  if LCD_W >= 320 then
    lineH, maxChars = 22, math.floor(LCD_W / 10)
  else
    lineH, maxChars = 9, math.floor(LCD_W / 6) - 1
  end
  rows = math.floor(LCD_H / lineH) - 1
  slots = cfg.load(SLOTS)
end

local function run(event)
  if dirty then build() end

  if event == EVT_VIRTUAL_EXIT then
    if screen == "slots" then return 1 end
    if screen == "menu" then setScreen("slots")
    elseif screen == "list" then setScreen("menu")
    elseif screen == "browse" then
      setScreen(browseKind == "file" and "list" or "menu")
    end
  elseif event == EVT_VIRTUAL_NEXT or event == EVT_VIRTUAL_NEXT_REPT then
    local p = pos[screen]
    p[1] = p[1] % #items + 1
  elseif event == EVT_VIRTUAL_PREV or event == EVT_VIRTUAL_PREV_REPT then
    local p = pos[screen]
    p[1] = (p[1] - 2) % #items + 1
  elseif event == EVT_VIRTUAL_ENTER then
    local it = items[pos[screen][1]]
    if it then it.act() end
  end

  if dirty then build() end
  fixPos()
  draw()
  return 0
end

return { init = init, run = run }
