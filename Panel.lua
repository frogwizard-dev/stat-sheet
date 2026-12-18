local _, ns = ...

-- The panel: a row of tabs (Tabs.lua) and the chosen tab's blocks laid out top to bottom. "replace" puts it
-- over Blizzard's stats list, invisible but in place so the panel follows its tab switching; "beside" hangs
-- it off the character window. Two looks, following the sheet: EllesmereUI's (dark, Expressway, coloured
-- header lines) and Forever's (its bronze header bars and shaded rows, Friz Quadrata and Arial Narrow).
local Panel = {}
ns.Panel = Panel

local PAD = 10          -- left and right margin inside the panel
local GAP = 12          -- between the two columns of a section
local TILE_GAP = 6
local BLOCK_GAP = 12     -- between blocks, so each header starts a clear group
local NARROW = 280      -- inner widths below this get the narrow layout

-- EllesmereUI's character sheet colours, and the overrides from its options page when it's
-- installed, so the panel matches the rest of the sheet.
local DEFAULT_COLORS = {
    General             = { r = 0.30,  g = 0.80,  b = 0.95 },
    Attributes          = { r = 0.047, g = 0.824, b = 0.616 },
    Attack              = { r = 1,     g = 0.48,  b = 0.24 },
    ["Secondary Stats"] = { r = 0.65,  g = 0.52,  b = 0.96 },
    Defense             = { r = 0.35,  g = 0.70,  b = 1 },
    Insights            = { r = 1,     g = 0.78,  b = 0.25 },
    Gear                = { r = 0.75,  g = 0.78,  b = 0.80 },
}

local function SectionColor(key)
    local db = _G.EllesmereUIDB
    local custom = db and db.statCategoryUseColor and db.statCategoryUseColor[key]
        and db.statCategoryColors and db.statCategoryColors[key]
    local color = (type(custom) == "table" and custom.r and custom) or DEFAULT_COLORS[key] or DEFAULT_COLORS.General
    return color.r, color.g, color.b
end

local LOOKS = {
    ellesmere = {
        text = { 0.90, 0.91, 0.92 }, label = { 0.65, 0.69, 0.72 }, note = { 0.60, 0.64, 0.67 },
        caption = { 0.55, 0.58, 0.62 }, colourValues = true,
        rowShade = { 1, 1, 1, 0.03 }, accent = true, switchEdge = { 0.22, 0.26, 0.30, 1 },
        cardBg = { 0.086, 0.106, 0.125, 1 }, cardEdge = { 0.137, 0.165, 0.192, 1 },
        track = { 0.137, 0.165, 0.192, 1 }, tabIdle = { 0.55, 0.58, 0.62 },
        sizes = { body = 1, note = 0, caption = -1, number = 9, header = 2, tab = 1 },
        thumb = { 1, 1, 1, 0.25 }, thumbWidth = 2, thumbInset = 2,
        fade = { 0.035, 0.043, 0.051, 0.85 },
    },
    -- Sized and shadowed as Blizzard's own stats list (GameFontNormal: Friz Quadrata 12, a black drop
    -- shadow), since its text sits on textured art: at the default text size (10) names, values and
    -- headers are 12, small print 11.
    blizzard = {
        text = { 1, 1, 1 }, label = { 1, 0.82, 0 }, note = { 0.80, 0.75, 0.64 },
        caption = { 1, 0.82, 0 }, value = { 1, 1, 1 },
        headerAtlas = "UI-Character-Info-Title", rowAtlas = "UI-Character-Info-Line-Bounce",
        border = "common-insideframe", bar = { 0.79, 0.60, 0.18 },
        cardBg = { 0, 0, 0, 0.45 }, cardEdge = { 0.42, 0.32, 0.19, 1 },
        track = { 0, 0, 0, 0.5 }, tabIdle = { 0.79, 0.66, 0.42 }, switchEdge = { 0.42, 0.32, 0.19, 1 },
        sizes = { body = 2, note = 2, caption = 0, number = 7, header = 2, tab = 1 },
        shadow = true,
        -- A scroll bar that shows on the art, so it's plain there's more below; inside the frame's border.
        thumb = { 0.79, 0.60, 0.18, 0.95 }, thumbWidth = 4, thumbInset = 5, thumbTrack = { 0, 0, 0, 0.5 },
        fade = { 0, 0, 0, 0.6 },
    },
}

-- Which look the sheet has. EllesmereUI's skin fades the stone backdrop behind the stats; with
-- that faded, the sheet is EllesmereUI's.
function ns.Theme()
    local choice = ns.db.theme
    if choice == "ellesmere" or choice == "blizzard" then return choice end
    local host = _G.CharacterFrame and _G.CharacterFrame.RightPaneHost
    local stone = host and host.StoneBg
    if _G.EllesmereUI and stone and stone:GetAlpha() < 0.05 then return "ellesmere" end
    return "blizzard"
end

-- The fonts for each role. EllesmereUI's look: Expressway (bold for numbers and headers), by the name it had
-- before EllesmereUI 10.1 called it EUI Highway: FrogLib's Media finds it under either.
-- Forever's: the game's own, read from its font objects (Friz Quadrata, and Arial Narrow small print).
local EXPRESSWAY = "Interface\\AddOns\\EllesmereUI\\media\\fonts\\Expressway.TTF"
local EXPRESSWAY_BOLD = "Interface\\AddOns\\EllesmereUI\\media\\fonts\\Expressway Bold.ttf"

local function FontOf(objectName, fallback)
    local fontObject = _G[objectName]
    local path = fontObject and fontObject.GetFont and fontObject:GetFont()
    return path or fallback
end

function ns.Fonts(theme)
    local font = ns.db.font
    if font and font ~= "auto" then
        return { body = font, bold = font, number = font, note = font }
    end
    if theme == "ellesmere" then
        return { body = EXPRESSWAY, bold = EXPRESSWAY_BOLD, number = EXPRESSWAY_BOLD, note = EXPRESSWAY }
    end
    local friz = FontOf("GameFontNormal", STANDARD_TEXT_FONT)
    return { body = friz, bold = friz, number = friz, note = FontOf("NumberFontNormal", "Fonts\\ARIALN.TTF") }
end

-- The look's text edge for this layout: "SHADOW" (Blizzard's drop shadow) or none. Set by Panel:Layout.
local outline = ""

local function SetFont(text, path, size)
    -- Only when it changes (FrogLib's Media notes the font it set on the text).
    if FrogLib.Media.Wanted(text) ~= path .. "|" .. size .. "|" .. outline then
        ns.Media:SetFont(text, path, size, outline)
    end
end

-- One screen pixel in the frame's units, for hairlines.
local function OnePixel(frame)
    local ok, pixel = pcall(FrogLib.Pixel, frame)
    return (ok and pixel and pixel > 0) and pixel or 1
end

local function SetColor(text, color, alpha) text:SetTextColor(color[1], color[2], color[3], alpha or 1) end

-- A text's drawn width, or nil while it can't be read (a secret in combat).
local function Width(text)
    local width = text:GetStringWidth()
    if FrogLib.issecret(width) then return nil end
    return width
end

-- A name on the left and its number on the right of one line: the name ends in "..." short of the
-- number instead of running under it (big text, a narrow pane), and otherwise keeps its own width.
local function KeepApart(left, right, room)
    left:SetWidth(0)
    local leftWidth, rightWidth = Width(left), Width(right)
    if leftWidth and rightWidth and leftWidth > room - rightWidth - 8 then
        left:SetWidth(math.max(10, room - rightWidth - 8))
    end
end

------------------------------------------------------------------------------
-- Reading values
------------------------------------------------------------------------------

-- Per cell or tile: text, label, zero flag, note and bar last read, and stale (couldn't be read
-- this time: secret in combat, so the last readable values stay, dimmed).
local readings = {}

-- A cell's get() returns its text (false: leave it out), whether it's a zero "Hide zeros" may drop,
-- a note (whole-row cells) and a bar's fill (0-1).
local function Read(item, labelKey)
    local reading = readings[item]
    if not reading then
        reading = {}
        readings[item] = reading
    end
    local ok, text, zero, note, bar = pcall(item.get)
    if ok then
        reading.stale = false
        if text then
            reading.text, reading.zero, reading.note, reading.bar = text, zero, note, bar
        else
            reading.text = nil
        end
    else
        reading.stale = true
    end
    local label = item[labelKey or "label"]
    if type(label) == "function" then
        local okLabel, worked = pcall(label)
        if okLabel and worked then reading.label = worked end
    else
        reading.label = label
    end
    return reading
end

-- A block's computed rows (bars, chips, worth): the last good result when it can't be read now.
local cache = {}
local function Rows(key, Compute)
    local ok, rows = pcall(Compute)
    if ok and type(rows) == "table" then
        cache[key] = rows
        return rows, false
    end
    return cache[key], true
end

local sectionShown = {}
local function SectionShown(section)
    if ns.db.sections[section.key] == false then return false end
    if not section.show then return true end
    local ok, shown = pcall(section.show)
    if ok then sectionShown[section] = shown and true or false end
    return sectionShown[section] ~= false
end

------------------------------------------------------------------------------
-- Pins: shift-clicking a stat row puts it in "Pinned" at the top of the Overview. Saved as
-- "<section key>:<label>" in db.pins, in the order they were pinned.
------------------------------------------------------------------------------

-- Where each pinned key's row is: filled in as rows are laid out, and by one look through every
-- section (ns.PinSections, Tabs.lua) for keys not seen yet.
local pinIndex, pinSourceOf = {}, {}
local pinScanned = false

local function Pins()
    if type(ns.db.pins) ~= "table" then ns.db.pins = {} end
    return ns.db.pins
end

local function IsPinned(key)
    if not key then return false end
    for _, pinned in ipairs(Pins()) do
        if pinned == key then return true end
    end
    return false
end

local function TogglePin(key)
    if not key then return end
    local pins = Pins()
    for i, pinned in ipairs(pins) do
        if pinned == key then
            table.remove(pins, i)
            return
        end
    end
    pins[#pins + 1] = key
    pinScanned = false
end

-- A row's key: its section's and its name (the name it showed, for names that are worked out).
local function PinKey(section, cell, reading)
    if cell.pinKey then return cell.pinKey end
    local label = cell.label
    if type(label) ~= "string" then label = reading and reading.label end
    if type(label) ~= "string" or label == "" or FrogLib.issecret(label) then return nil end
    return section.key .. ":" .. label
end

local function ShowTip(button)
    local item = button.item
    if not item then return end
    local reading = readings[item]
    if not (item.tip or button.pinKey) then return end
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:AddDoubleLine(reading and reading.label or "", reading and reading.text or "", 1, 1, 1, 1, 1, 1)
    if item.tip then pcall(item.tip, GameTooltip) end
    if reading and reading.stale then
        GameTooltip:AddLine("Last value read; it can't be read in combat.", 0.6, 0.6, 0.6, true)
    end
    if button.pinKey then
        GameTooltip:AddLine(IsPinned(button.pinKey) and "Shift-click to unpin" or "Shift-click to pin to the Overview",
            0.5, 0.5, 0.5)
    end
    GameTooltip:Show()
end

local function HideTip() GameTooltip:Hide() end

local function CellClick(button)
    if not (button.pinKey and IsShiftKeyDown()) then return end
    TogglePin(button.pinKey)
    Panel:Layout()
    if GameTooltip:IsOwned(button) then ShowTip(button) end
end

local function Text(parent, layer)
    local text = parent:CreateFontString(nil, layer or "OVERLAY")
    text:SetWordWrap(false)
    return text
end

local function Edges(frame, color, pixel)
    if not frame.edges then
        frame.edges = {}
        for i = 1, 4 do frame.edges[i] = frame:CreateTexture(nil, "BORDER") end
    end
    local edges = frame.edges
    for i = 1, 4 do
        edges[i]:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
        edges[i]:ClearAllPoints()
    end
    edges[1]:SetPoint("TOPLEFT") edges[1]:SetPoint("TOPRIGHT") edges[1]:SetHeight(pixel)
    edges[2]:SetPoint("BOTTOMLEFT") edges[2]:SetPoint("BOTTOMRIGHT") edges[2]:SetHeight(pixel)
    edges[3]:SetPoint("TOPLEFT") edges[3]:SetPoint("BOTTOMLEFT") edges[3]:SetWidth(pixel)
    edges[4]:SetPoint("TOPRIGHT") edges[4]:SetPoint("BOTTOMRIGHT") edges[4]:SetWidth(pixel)
end

------------------------------------------------------------------------------
-- Widgets (pooled; each layout reuses them in order)
------------------------------------------------------------------------------

-- A tab's title; a function's (the Offense tab is Healing as a healer) can't be read while the game
-- hides your mana, and then the plain one stands.
local function TabTitle(tab)
    if type(tab.title) ~= "function" then return tab.title end
    local ok, title = pcall(tab.title)
    return ok and title or (tab.key:gsub("^%l", string.upper))
end

local MAKERS = {}

-- The switch's names. Which you get (three to five) is ns.Roles, and what Auto picks is ns.WorthRole (Tabs.lua).
local ROLE_NAMES = { auto = "Auto", tank = "Tank", melee = "Melee", ranged = "Ranged", caster = "Caster", healer = "Healer" }
local ROLE_BUTTONS = 5

-- One switch button: the choice lit, and under Auto what it picked lit faintly. The buttons sit
-- edge to edge inside one outline, as a segmented control.
local function PaintRole(button, look, gold)
    local choice = ns.RoleChoice()
    if button.role == choice then
        button.bg:SetColorTexture(gold[1], gold[2], gold[3], 1)
        button.text:SetTextColor(0.06, 0.07, 0.08)
    elseif choice == "auto" and button.role == ns.WorthRole() then
        button.bg:SetColorTexture(gold[1], gold[2], gold[3], 0.28)
        SetColor(button.text, look.text)
    else
        button.bg:SetColorTexture(0, 0, 0, 0.25)
        SetColor(button.text, look.tabIdle)
    end
end

-- A row of switch buttons on `parent`; each layout gives them their roles.
local function RoleButtons(parent)
    local buttons = {}
    for i = 1, ROLE_BUTTONS do
        local button = CreateFrame("Button", nil, parent)
        button.bg = button:CreateTexture(nil, "BACKGROUND")
        button.bg:SetAllPoints()
        button.text = Text(button)
        button.text:SetPoint("CENTER")
        button:SetScript("OnClick", function(self)
            ns.SetRole(self.role)
            Panel:Layout()
        end)
        buttons[i] = button
    end
    return buttons
end

function MAKERS.cell(self)
    local cell = CreateFrame("Button", nil, self.content)
    cell.shade = cell:CreateTexture(nil, "BACKGROUND")
    cell.label = Text(cell)
    cell.label:SetPoint("TOPLEFT", 0, 0)
    cell.label:SetJustifyH("LEFT")
    cell.value = Text(cell)
    cell.value:SetPoint("TOPRIGHT", 0, 0)
    cell.value:SetJustifyH("RIGHT")
    cell.note = Text(cell)
    cell.note:SetJustifyH("LEFT")
    cell.barBg = cell:CreateTexture(nil, "ARTWORK")
    cell.barFill = cell:CreateTexture(nil, "ARTWORK", nil, 1)
    cell.barFill:SetPoint("TOPLEFT", cell.barBg, "TOPLEFT")
    cell.barFill:SetPoint("BOTTOMLEFT", cell.barBg, "BOTTOMLEFT")
    local highlight = cell:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetPoint("TOPLEFT", -4, 0)
    highlight:SetPoint("BOTTOMRIGHT", 4, 0)
    highlight:SetColorTexture(1, 1, 1, 0.05)
    cell:SetScript("OnEnter", ShowTip)
    cell:SetScript("OnLeave", HideTip)
    cell:SetScript("OnClick", CellClick)
    return cell
end

-- Block headers fold their block away when clicked anywhere on the row (remembered per block).
-- An arrow before the name shows which way it is: right folded, down open.
local FOLD_ARROW = "Interface\\ChatFrame\\ChatFrameExpandArrow"

function MAKERS.header(self)
    local header = CreateFrame("Button", nil, self.content)
    header.bg = header:CreateTexture(nil, "BACKGROUND")
    header.bg:SetAllPoints()
    header.title = Text(header)
    header.right = header:CreateTexture(nil, "ARTWORK")
    header.arrow = header:CreateTexture(nil, "OVERLAY")
    header.arrow:SetTexture(FOLD_ARROW)
    local highlight = header:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.07)
    header:SetScript("OnClick", function(self)
        local collapsed = ns.db.collapsed
        collapsed[self.key] = not collapsed[self.key] or nil
        Panel:Layout()
    end)
    return header
end

function MAKERS.tile(self)
    local tile = CreateFrame("Button", nil, self.content)
    tile.bg = tile:CreateTexture(nil, "BACKGROUND")
    tile.bg:SetAllPoints()
    -- A thin bar in the tile's colour along its top edge (EllesmereUI's look).
    tile.accent = tile:CreateTexture(nil, "ARTWORK")
    tile.accent:SetPoint("TOPLEFT")
    tile.accent:SetPoint("TOPRIGHT")
    tile.accent:SetHeight(2)
    tile.caption = Text(tile)
    tile.caption:SetPoint("TOPLEFT", 8, -10)
    tile.caption:SetPoint("TOPRIGHT", -6, -10)
    tile.caption:SetJustifyH("LEFT")
    tile.value = Text(tile)
    tile.value:SetJustifyH("LEFT")
    tile.sub = Text(tile)
    tile.sub:SetJustifyH("LEFT")
    tile.sub:SetJustifyV("TOP")
    tile.sub:SetWordWrap(true)
    if tile.sub.SetMaxLines then tile.sub:SetMaxLines(2) end
    tile:SetScript("OnEnter", ShowTip)
    tile:SetScript("OnLeave", HideTip)
    return tile
end

-- One stacked bar row: an optional line of label and right-hand text, the bar, a legend.
function MAKERS.barRow(self)
    local row = CreateFrame("Frame", nil, self.content)
    row.label = Text(row)
    row.label:SetPoint("TOPLEFT", 0, 0)
    row.label:SetJustifyH("LEFT")
    row.right = Text(row)
    row.right:SetPoint("TOPRIGHT", 0, 0)
    row.track = row:CreateTexture(nil, "BACKGROUND")
    row.segs, row.keys = {}, {}
    row.foot = Text(row)
    row.foot:SetJustifyH("LEFT")
    return row
end

function MAKERS.card(self)
    local card = CreateFrame("Frame", nil, self.content)
    card.bg = card:CreateTexture(nil, "BACKGROUND")
    card.bg:SetAllPoints()
    card.title = Text(card)
    card.title:SetPoint("TOPLEFT", 10, -10)
    card.rows = {}
    return card
end

function MAKERS.chip(self)
    local chip = CreateFrame("Frame", nil, self.content)
    chip.bg = chip:CreateTexture(nil, "BACKGROUND")
    chip.bg:SetAllPoints()
    chip.text = Text(chip)
    chip.text:SetPoint("CENTER")
    return chip
end

-- A small card: icon, title, a number on the right, and lines under the title.
function MAKERS.entry(self)
    local entry = CreateFrame("Frame", nil, self.content)
    entry.bg = entry:CreateTexture(nil, "BACKGROUND")
    entry.bg:SetAllPoints()
    entry.icon = entry:CreateTexture(nil, "ARTWORK")
    entry.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    entry.title = Text(entry)
    entry.title:SetJustifyH("LEFT")
    entry.right = Text(entry)
    entry.right:SetJustifyH("RIGHT")
    entry.lines = {}
    return entry
end

-- The switch on its own line: a label, and the buttons in one outlined group.
function MAKERS.roleBar(self)
    local bar = CreateFrame("Frame", nil, self.content)
    bar.label = Text(bar)
    bar.label:SetPoint("LEFT", 0, 0)
    bar.group = CreateFrame("Frame", nil, bar)
    bar.buttons = RoleButtons(bar.group)
    return bar
end

-- A small line graph: a name and its change above, the line in a shaded box.
function MAKERS.graph(self)
    local graph = CreateFrame("Frame", nil, self.content)
    graph.label = Text(graph)
    graph.label:SetPoint("TOPLEFT", 0, 0)
    graph.label:SetJustifyH("LEFT")
    graph.right = Text(graph)
    graph.right:SetPoint("TOPRIGHT", 0, 0)
    graph.box = graph:CreateTexture(nil, "BACKGROUND")
    graph.lines = {}
    return graph
end

function MAKERS.foot(self)
    local text = self.content:CreateFontString(nil, "OVERLAY")
    text:SetJustifyH("LEFT")
    return text
end

function Panel:Get(kind)
    local pool, used = self.pools[kind], self.used
    used[kind] = (used[kind] or 0) + 1
    local widget = pool[used[kind]]
    if not widget then
        widget = MAKERS[kind](self)
        pool[used[kind]] = widget
    end
    widget:ClearAllPoints()
    widget:Show()
    return widget
end

------------------------------------------------------------------------------
-- The frame
------------------------------------------------------------------------------

function Panel:Create()
    if self.frame then return end
    local frame = CreateFrame("Frame", "StatSheetPanel", UIParent, "BackdropTemplate")
    frame:EnableMouse(true)
    frame:Hide()
    self.frame = frame

    -- Blizzard's inner frame edge, which the hidden list would otherwise have drawn.
    frame.border = frame:CreateTexture(nil, "BORDER")
    frame.border:SetPoint("TOPLEFT", 1, 1)
    frame.border:SetPoint("BOTTOMRIGHT", -4, 2)

    -- Tabs along the top.
    self.tabs = {}
    for i, tab in ipairs(ns.Tabs) do
        local button = CreateFrame("Button", nil, frame)
        button.text = Text(button)
        button.text:SetPoint("CENTER", 0, 1)
        button.line = button:CreateTexture(nil, "ARTWORK")
        button.line:SetPoint("BOTTOMLEFT", 4, 0)
        button.line:SetPoint("BOTTOMRIGHT", -4, 0)
        button.line:SetHeight(2)
        button.key = tab.key
        button:SetScript("OnClick", function(self)
            ns.db.tab = self.key
            Panel.scroll:SetVerticalScroll(0)
            Panel:Layout()
        end)
        self.tabs[i] = button
    end
    frame.tabRule = frame:CreateTexture(nil, "ARTWORK")

    local scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("BOTTOMRIGHT", 0, 4)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    self.scroll, self.content = scroll, content
    scroll:SetScript("OnSizeChanged", function()
        if frame:IsVisible() then Panel:Layout() end
    end)

    -- Fades at the top and bottom of the scroll area while there's more that way. On a frame of
    -- their own above the content (a parent's textures draw under its children); no mouse.
    local over = CreateFrame("Frame", nil, frame)
    over:SetAllPoints(scroll)
    self.over = over

    -- A bar (on a track, in Blizzard's look) that only shows when there's more than fits; over the
    -- fades and the rows' stripes.
    self.thumbTrack = over:CreateTexture(nil, "OVERLAY", nil, 1)
    self.thumbTrack:Hide()
    self.thumbInset = 2
    self.thumb = over:CreateTexture(nil, "OVERLAY", nil, 2)
    self.thumb:SetColorTexture(1, 1, 1, 0.25)
    self.thumb:SetWidth(2)
    self.fadeTop = over:CreateTexture(nil, "OVERLAY")
    self.fadeTop:SetPoint("TOPLEFT")
    self.fadeTop:SetPoint("TOPRIGHT")
    self.fadeTop:SetHeight(16)
    self.fadeBottom = over:CreateTexture(nil, "OVERLAY")
    self.fadeBottom:SetPoint("BOTTOMLEFT")
    self.fadeBottom:SetPoint("BOTTOMRIGHT")
    self.fadeBottom:SetHeight(22)
    self.fadeTop:Hide()
    self.fadeBottom:Hide()

    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        local range = scroll:GetVerticalScrollRange()
        local position = math.max(0, math.min(range, scroll:GetVerticalScroll() - delta * 40))
        scroll:SetVerticalScroll(position)
        Panel:PlaceThumb()
    end)

    self.pools, self.used = {}, {}
    for kind in pairs(MAKERS) do self.pools[kind] = {} end
    frame:SetScript("OnShow", function() Panel:OnShow() end)
    frame:SetScript("OnHide", function() Panel:OnHide() end)
    frame:SetScript("OnEvent", function(_, event, unit) Panel:OnEvent(event, unit) end)
end

-- The look's scroll bar, and the fades in its background colour: solid at the edge, clear toward the middle.
-- 12.x's SetGradient takes colour objects; VERTICAL runs from the bottom (first) to the top.
function Panel:PaintFades(look)
    if self.fadeLook == look then return end
    self.thumb:SetColorTexture(unpack(look.thumb))
    self.thumb:SetWidth(look.thumbWidth)
    self.thumbTrack:SetColorTexture(unpack(look.thumbTrack or look.thumb))
    self.thumbTrack:SetWidth(look.thumbWidth)
    self.thumbInset = look.thumbInset
    self.thumbTrack:ClearAllPoints()
    self.thumbTrack:SetPoint("TOPRIGHT", self.scroll, "TOPRIGHT", -look.thumbInset, 0)
    self.thumbTrack:SetPoint("BOTTOMRIGHT", self.scroll, "BOTTOMRIGHT", -look.thumbInset, 0)
    local fade = look.fade
    local solid, clear = CreateColor(fade[1], fade[2], fade[3], fade[4]), CreateColor(fade[1], fade[2], fade[3], 0)
    for _, texture in ipairs({ self.fadeTop, self.fadeBottom }) do texture:SetColorTexture(1, 1, 1, 1) end
    self.fadeTop:SetGradient("VERTICAL", clear, solid)
    self.fadeBottom:SetGradient("VERTICAL", solid, clear)
    self.fadeLook = look
end

function Panel:PlaceThumb()
    local scroll, thumb = self.scroll, self.thumb
    local range = scroll:GetVerticalScrollRange()
    self.thumbTrack:SetShown(range > 0.5 and self.fadeLook and self.fadeLook.thumbTrack ~= nil)
    if range <= 0.5 then
        thumb:Hide()
        scroll:SetVerticalScroll(0)
        self.fadeTop:Hide()
        self.fadeBottom:Hide()
        return
    end
    local position = math.min(scroll:GetVerticalScroll(), range)
    if position ~= scroll:GetVerticalScroll() then scroll:SetVerticalScroll(position) end
    self.fadeTop:SetShown(position > 1)
    self.fadeBottom:SetShown(position < range - 1)
    local height = scroll:GetHeight()
    local size = math.max(20, height * height / (height + range))
    local offset = (height - size) * (position / range)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", -self.thumbInset, -offset)
    thumb:SetHeight(size)
    thumb:Show()
end

local function CurrentTab()
    for _, tab in ipairs(ns.Tabs) do
        if tab.key == ns.db.tab then return tab end
    end
    return ns.Tabs[1]
end

-- The tab row; returns its height.
function Panel:LayTabs(context)
    local frame, look = self.frame, context.look
    local current = CurrentTab()
    local _, class = UnitClass("player")
    local classR, classG, classB = FrogLib.Color.Class(class)
    if not classR then classR, classG, classB = 1, 0.82, 0 end
    local height = context.size + 14
    -- Room for the row: tighter padding, then smaller text (down to 7), until all the tabs fit.
    local room = (frame:GetWidth() or 0) - 2 * (PAD - 4)
    local size, pad = context.size + look.sizes.tab, 14
    for _ = 1, 20 do
        local total = 0
        for i, button in ipairs(self.tabs) do
            local tab = ns.Tabs[i]
            SetFont(button.text, tab == current and context.fonts.bold or context.fonts.body, size)
            button.text:SetText(TabTitle(tab))
            total = total + button.text:GetStringWidth() + pad
        end
        if room <= 0 or total <= room then break end
        if pad > 6 then
            pad = pad - 4
        elseif size > 7 then
            size = size - 1
        else
            break
        end
    end
    local x = PAD - 4
    for i, button in ipairs(self.tabs) do
        local tab = ns.Tabs[i]
        local width = button.text:GetStringWidth() + pad
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -4)
        button:SetSize(width, height)
        x = x + width
        if tab == current then
            if look.headerAtlas then
                button.text:SetTextColor(1, 0.82, 0)
                button.line:SetColorTexture(1, 0.82, 0, 0.9)
            else
                SetColor(button.text, look.text)
                button.line:SetColorTexture(classR, classG, classB, 1)
            end
            button.line:Show()
        else
            SetColor(button.text, look.tabIdle)
            button.line:Hide()
        end
    end
    frame.tabRule:ClearAllPoints()
    frame.tabRule:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD - 4, -(4 + height))
    frame.tabRule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -(PAD - 4), -(4 + height))
    frame.tabRule:SetHeight(context.pixel)
    frame.tabRule:SetColorTexture(1, 1, 1, 0.08)
    return height + 6
end

------------------------------------------------------------------------------
-- Blocks
------------------------------------------------------------------------------

local LAYOUTS = {}

-- A block's header; returns the y under it and whether the block is folded away.
function Panel:Header(context, y, key, title, colorKey)
    local look = context.look
    local r, g, b = SectionColor(colorKey)
    local collapsed = ns.db.collapsed[key]
    local header = self:Get("header")
    header.key = key
    local height = look.headerAtlas and context.size + 14 or context.size + 10
    header:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD, y)
    header:SetSize(context.inner, height)
    local titleSize = context.size + look.sizes.header
    local arrow, arrowSize = header.arrow, math.floor(titleSize + 2)
    -- A long title on a narrow pane steps down a size or two (Blizzard's look centres it, the arrow before it).
    local titleRoom = context.inner - (look.headerAtlas and 2 * arrowSize + 24 or arrowSize + 12)
    -- The font before the text: a new font string has none, and the game won't take text without one.
    SetFont(header.title, context.fonts.bold, titleSize)
    header.title:SetText(title)
    header.title:SetWidth(0)
    local width = Width(header.title)
    for step = 1, 3 do
        if not width or width <= titleRoom then break end
        SetFont(header.title, context.fonts.bold, titleSize - step)
        width = Width(header.title)
    end
    -- Still too long three sizes down: it ends in "...".
    if width and width > titleRoom then header.title:SetWidth(math.max(20, titleRoom)) end
    header.folded = collapsed and true or false
    -- The arrow: pointing right while folded, down while open.
    arrow:SetSize(arrowSize, arrowSize)
    arrow:SetRotation(collapsed and 0 or -math.pi / 2)
    arrow:ClearAllPoints()
    header.title:ClearAllPoints()
    if look.headerAtlas then
        header.title:SetPoint("CENTER", arrowSize / 2, 1)
        arrow:SetPoint("RIGHT", header.title, "LEFT", -3, 0)
        arrow:SetVertexColor(1, 0.82, 0)
        header.bg:SetAtlas(look.headerAtlas)
        header.bg:Show()
        header.right:Hide()
        header.title:SetTextColor(1, 1, 1)
    else
        -- EllesmereUI: the title on the left, a thin line in its colour running to the right.
        arrow:SetPoint("LEFT", -3, 0)
        arrow:SetVertexColor(r, g, b, 0.9)
        header.title:SetPoint("LEFT", arrow, "RIGHT", 1, 0)
        header.bg:Hide()
        header.title:SetTextColor(r, g, b)
        header.right:ClearAllPoints()
        header.right:SetPoint("LEFT", header.title, "RIGHT", 8, 0)
        header.right:SetPoint("RIGHT", header, "RIGHT", 0, 0)
        header.right:SetColorTexture(r, g, b, 0.25)
        header.right:SetHeight(context.pixel)
        header.right:Show()
    end
    return y - height - 4, collapsed
end

function Panel:Foot(context, y, text)
    local foot = self:Get("foot")
    SetFont(foot, context.fonts.note, context.size + context.look.sizes.note - 1)
    SetColor(foot, context.look.note)
    foot:SetWidth(context.inner)
    foot:SetWordWrap(true)
    foot:SetText(text)
    foot:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD, y)
    return y - foot:GetStringHeight() - 4
end

function LAYOUTS.tiles(self, block, y, context)
    local look = context.look
    -- A titled row of tiles heads a block of its own (and folds it, with block.key), and goes
    -- with the section of that key in the settings.
    if block.key and ns.db.sections[block.key] == false then return y end
    local items = {}
    for _, tile in ipairs(block.tiles) do
        local reading = Read(tile, "caption")
        if reading.text then items[#items + 1] = tile end
    end
    if #items == 0 then return y end
    if block.title then
        local collapsed
        y, collapsed = self:Header(context, y, block.key, block.title, block.colorKey)
        if collapsed then return y - BLOCK_GAP end
    end
    -- Narrow: two to a row (a row with one left over gives it the whole width).
    local perRow = (context.narrow and #items > 2) and 2 or #items
    local captionSize = context.size + look.sizes.caption
    local numberSize = context.size + look.sizes.number
    local noteSize = context.size + look.sizes.note - 1
    local rows = {}
    for first = 1, #items, perRow do
        local row = {}
        for index = first, math.min(#items, first + perRow - 1) do row[#row + 1] = items[index] end
        rows[#rows + 1] = row
    end
    for _, row in ipairs(rows) do
        local width = (context.inner - TILE_GAP * (#row - 1)) / #row
        -- The line under the number wraps onto a second line when it needs to; the whole row
        -- grows to the tallest.
        local frames, noteHeight = {}, noteSize
        for i, tile in ipairs(row) do
            local reading = readings[tile]
            local frame = self:Get("tile")
            frames[i] = frame
            frame.item = tile
            SetFont(frame.sub, context.fonts.note, noteSize)
            frame.sub:SetWidth(math.max(10, width - 12))
            frame.sub:SetText(reading.note or "")
            noteHeight = math.max(noteHeight, math.min(frame.sub:GetStringHeight(), noteSize * 2 + 4))
        end
        local height = 10 + captionSize + 4 + numberSize + 4 + noteHeight + 8
        for i, tile in ipairs(row) do
            local reading = readings[tile]
            local frame = frames[i]
            frame:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD + (i - 1) * (width + TILE_GAP), y)
            frame:SetSize(width, height)
            frame.bg:SetColorTexture(unpack(look.cardBg))
            Edges(frame, look.cardEdge, context.pixel)
            if look.accent then
                local r, g, b = SectionColor(tile.colorKey)
                frame.accent:SetColorTexture(r, g, b, 0.85)
                frame.accent:Show()
            else
                frame.accent:Hide()
            end
            SetFont(frame.caption, context.fonts.bold, captionSize)
            SetFont(frame.value, context.fonts.number, numberSize)
            frame.caption:SetText(reading.label or "")
            SetColor(frame.caption, look.caption)
            frame.value:ClearAllPoints()
            frame.value:SetPoint("TOPLEFT", frame.caption, "BOTTOMLEFT", 0, -4)
            frame.value:SetPoint("RIGHT", frame, "RIGHT", -4, 0)
            frame.value:SetText(reading.text)
            -- A number too wide for its tile (big text, a narrow pane) steps down in size rather than
            -- ending in "...", down to the caption's size.
            local size = numberSize
            for _ = 1, 8 do
                local full = frame.value.GetUnboundedStringWidth and frame.value:GetUnboundedStringWidth()
                    or Width(frame.value)
                if not full or FrogLib.issecret(full) or full <= width - 12 or size <= captionSize then break end
                size = size - 1
                SetFont(frame.value, context.fonts.number, size)
            end
            if look.colourValues then
                local r, g, b = SectionColor(tile.colorKey)
                frame.value:SetTextColor(r, g, b, reading.stale and 0.45 or 1)
            else
                SetColor(frame.value, look.value, reading.stale and 0.45 or 1)
            end
            frame.sub:ClearAllPoints()
            frame.sub:SetPoint("TOPLEFT", frame.value, "BOTTOMLEFT", 0, -4)
            frame.sub:SetHeight(noteHeight)
            SetColor(frame.sub, look.note)
            frame:EnableMouse(tile.tip ~= nil)
        end
        y = y - height - TILE_GAP
    end
    return y + TILE_GAP - BLOCK_GAP
end

-- Fills one cell and returns its height: the name and value line, then a bar and a note (whole-row
-- cells only; half a row keeps to one line). A note that fits goes beside the name instead.
function Panel:FillCell(cell, reading, context, width, wide, r, g, b)
    local look, rowHeight = context.look, context.rowHeight
    SetFont(cell.label, context.fonts.body, context.size + look.sizes.body)
    SetFont(cell.value, context.fonts.bold, context.size + look.sizes.body)
    SetFont(cell.note, context.fonts.note, context.size + look.sizes.note - 1)
    cell.label:SetHeight(rowHeight)
    cell.value:SetHeight(rowHeight)
    cell.label:SetText(reading.label)
    SetColor(cell.label, look.label)
    cell.value:SetText(reading.text)
    if look.colourValues then
        cell.value:SetTextColor(r, g, b, reading.stale and 0.45 or 1)
    else
        SetColor(cell.value, look.value, reading.stale and 0.45 or 1)
    end
    -- Name and value never run into each other (big text, a narrow pane). In a whole row, a value that
    -- doesn't fit beside the name goes on a line of its own under it; half a row keeps to one line, so
    -- there the value is cut short at most and the name ends in "..." before it. A name that fits keeps
    -- its own width, which the note beside it goes by.
    cell.label:SetWidth(0)
    cell.value:SetWidth(0)
    cell.value:ClearAllPoints()
    local height = rowHeight
    local valueWidth, labelWidth = Width(cell.value), Width(cell.label)
    if not (valueWidth and labelWidth) then
        cell.value:SetPoint("TOPRIGHT", 0, 0)
    elseif wide and labelWidth + 6 + valueWidth > width then
        cell.value:SetPoint("TOPRIGHT", 0, -rowHeight)
        cell.value:SetWidth(width)
        height = 2 * rowHeight
        if labelWidth > width then cell.label:SetWidth(width) end
    else
        cell.value:SetPoint("TOPRIGHT", 0, 0)
        if not wide and valueWidth > width - 16 then
            valueWidth = width - 16
            cell.value:SetWidth(valueWidth)
        end
        if labelWidth > width - valueWidth - 6 then cell.label:SetWidth(math.max(10, width - valueWidth - 6)) end
    end

    cell.barBg:Hide()
    cell.barFill:Hide()
    if wide and type(reading.bar) == "number" then
        cell.barBg:ClearAllPoints()
        cell.barBg:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, -(height - 1))
        cell.barBg:SetPoint("TOPRIGHT", cell, "TOPRIGHT", 0, -(height - 1))
        cell.barBg:SetHeight(4)
        cell.barBg:SetColorTexture(unpack(look.track))
        cell.barFill:SetWidth(math.max(1, width * math.max(0, math.min(1, reading.bar))))
        local barColor = look.bar
        if barColor then
            cell.barFill:SetColorTexture(barColor[1], barColor[2], barColor[3], 1)
        else
            cell.barFill:SetColorTexture(r, g, b, 1)
        end
        cell.barBg:Show()
        cell.barFill:Show()
        height = height + 6
    end

    local note = cell.note
    note:ClearAllPoints()
    if not (wide and reading.note and reading.note ~= "") then
        note:Hide()
        return height
    end
    note:SetText(reading.note)
    SetColor(note, look.note, reading.stale and 0.45 or 1)
    note:Show()
    note:SetWordWrap(false)
    note:SetWidth(0)
    local room = width - (Width(cell.label) or width) - (Width(cell.value) or 0) - 20
    if height == rowHeight and (Width(note) or width) <= room then
        note:SetJustifyV("MIDDLE")
        note:SetHeight(rowHeight)
        note:SetPoint("TOPLEFT", cell.label, "TOPRIGHT", 6, 0)
        return height
    end
    note:SetJustifyV("TOP")
    note:SetWordWrap(true)
    note:SetWidth(width)
    note:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, -height)
    note:SetHeight(note:GetStringHeight())
    return height + note:GetStringHeight() + 3
end

function LAYOUTS.section(self, block, y, context)
    local section = block.section
    if not SectionShown(section) then return y end
    -- block.skip: rows the tab's tiles already show, by name (or the row itself, when its name changes).
    local skip = block.skip
    local visible = {}
    for _, cell in ipairs(section.cells) do
        if not (skip and (skip[cell] or skip[cell.label])) then
            local reading = Read(cell)
            if reading.text and not (ns.db.hideZero and reading.zero) then visible[#visible + 1] = cell end
        end
    end
    if #visible == 0 then return y end
    local r, g, b = SectionColor(section.colorKey)
    if block.noHeader then
        -- Under a titled row of tiles, which has the header (and folds this away with it).
        if ns.db.collapsed[section.key] then return y end
    else
        local collapsed
        y, collapsed = self:Header(context, y, section.key, section.title, section.colorKey)
        if collapsed then return y - BLOCK_GAP end
    end

    -- Which cells take a whole row: their own say, all of them when narrow (rows of two stack into
    -- one column), and a half-row cell with no partner (the next is a whole row, or there's none),
    -- so it doesn't leave an empty half beside it.
    local wides, half = {}, nil
    for i, cell in ipairs(visible) do
        local wide = cell.wide
        if type(wide) == "function" then wide = wide() end
        wides[i] = (context.narrow or wide) and true or false
        if wides[i] then
            if half then wides[half], half = true, nil end
        elseif half then
            half = nil
        else
            half = i
        end
    end
    if half then wides[half] = true end

    local look, rowHeight = context.look, context.rowHeight
    local column, rowIndex = 0, 0
    for index, cell in ipairs(visible) do
        local reading = readings[cell]
        local frame = self:Get("cell")
        frame.item = cell
        local wide = wides[index]
        local x, width
        if wide then
            x, width = PAD, context.inner
        else
            x, width = PAD + column * (context.half + GAP), context.half
        end
        if column == 0 then rowIndex = rowIndex + 1 end
        frame:SetPoint("TOPLEFT", self.content, "TOPLEFT", x, y)
        frame:SetWidth(width)
        local height = self:FillCell(frame, reading, context, width, wide, r, g, b)
        frame:SetHeight(height)
        -- Every other line shaded, as Blizzard's list does (a faint stripe in EllesmereUI's look),
        -- so a name and its value far across the row read as one line.
        if (look.rowAtlas or look.rowShade) and rowIndex % 2 == 1 and (wide or column == 0) then
            if look.rowAtlas then
                frame.shade:SetAtlas(look.rowAtlas)
            else
                frame.shade:SetColorTexture(unpack(look.rowShade))
            end
            frame.shade:ClearAllPoints()
            frame.shade:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD - 6, y)
            frame.shade:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", context.inner + 6, 0)
            frame.shade:Show()
        else
            frame.shade:Hide()
        end
        -- Pinned rows keep the key they were pinned by.
        frame.pinKey = (block.pinKeys and block.pinKeys[cell]) or cell.pinKey
            or PinKey(block.pinSource and block.pinSource[cell] or section, cell, reading)
        frame:EnableMouse(true)
        if frame.pinKey and not block.pinSource then
            pinIndex[frame.pinKey], pinSourceOf[cell] = cell, section
        end
        if wide then
            y = y - height
        elseif column == 1 then
            y, column = y - rowHeight, 0
        else
            column = 1
        end
    end
    return y - BLOCK_GAP
end

-- Pinned: the rows shift-clicked anywhere, in the order they were pinned. A pin whose row is
-- gone (or has nothing to show right now) is left out quietly.
local pinnedSection = { key = "pinned", title = "Pinned", colorKey = "Insights", cells = {} }

local function IndexSection(section)
    for _, cell in ipairs(section.cells or {}) do
        local reading = (type(cell.label) ~= "string" and not cell.pinKey) and (readings[cell] or Read(cell)) or nil
        local key = PinKey(section, cell, reading)
        if key and not pinIndex[key] then pinIndex[key], pinSourceOf[cell] = cell, section end
    end
end

function LAYOUTS.pinned(self, block, y, context)
    local pins = Pins()
    if #pins == 0 then return y end
    local missing = false
    for _, key in ipairs(pins) do
        if not pinIndex[key] then missing = true end
    end
    if missing and not pinScanned and ns.PinSections then
        -- In combat some names can't be read; look again once it's over.
        pinScanned = not InCombatLockdown()
        for _, section in ipairs(ns.PinSections()) do pcall(IndexSection, section) end
    end
    local cells, keys = {}, {}
    for _, key in ipairs(pins) do
        local cell = pinIndex[key]
        if cell and not keys[cell] then
            cells[#cells + 1] = cell
            keys[cell] = key
        end
    end
    if #cells == 0 then return y end
    pinnedSection.cells = cells
    return LAYOUTS.section(self, { section = pinnedSection, pinSource = pinSourceOf, pinKeys = keys }, y, context)
end

-- Stacked bars: each row's segments side by side, with a legend of coloured keys under it.
function LAYOUTS.bars(self, block, y, context)
    local rows, stale = Rows(block.key, block.rows)
    if not rows or #rows == 0 then return y end
    local collapsed
    y, collapsed = self:Header(context, y, block.key, block.title, block.colorKey)
    if collapsed then return y - BLOCK_GAP end
    local look = context.look
    local textSize = context.size + look.sizes.body
    local keySize = context.size + look.sizes.note - 1
    for _, row in ipairs(rows) do
        local frame = self:Get("barRow")
        frame:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD, y)
        frame:SetWidth(context.inner)
        local height = 0
        if row.label then
            SetFont(frame.label, context.fonts.body, textSize)
            SetFont(frame.right, context.fonts.bold, textSize)
            frame.label:SetText(row.label)
            frame.right:SetText(row.right or "")
            KeepApart(frame.label, frame.right, context.inner)
            SetColor(frame.label, look.label)
            SetColor(frame.right, look.text, stale and 0.45 or 1)
            frame.label:Show()
            frame.right:Show()
            height = textSize + 5
        else
            frame.label:Hide()
            frame.right:Hide()
        end
        -- The bar.
        local barHeight = 10
        frame.track:ClearAllPoints()
        frame.track:SetPoint("TOPLEFT", 0, -height)
        frame.track:SetSize(context.inner, barHeight)
        frame.track:SetColorTexture(unpack(look.track))
        local x, used = 0, 0
        local shown = {}
        for _, segment in ipairs(row.segs) do
            if segment.pct >= 0.05 then shown[#shown + 1] = segment end
        end
        for i, segment in ipairs(shown) do
            used = used + 1
            local texture = frame.segs[used]
            if not texture then
                texture = frame:CreateTexture(nil, "ARTWORK")
                frame.segs[used] = texture
            end
            local segmentWidth = context.inner * segment.pct / 100
            if i == #shown then segmentWidth = context.inner - x end
            texture:ClearAllPoints()
            texture:SetPoint("TOPLEFT", x, -height)
            texture:SetSize(math.max(context.pixel, segmentWidth - (i < #shown and context.pixel or 0)), barHeight)
            texture:SetColorTexture(segment.color[1], segment.color[2], segment.color[3], stale and 0.5 or 1)
            texture:Show()
            x = x + segmentWidth
        end
        for i = used + 1, #frame.segs do frame.segs[i]:Hide() end
        height = height + barHeight + 5
        -- The legend: a swatch and its text per segment, in as many columns as the widest text
        -- allows, so the keys never run into each other.
        local widest = 0
        for i, segment in ipairs(shown) do
            local key = frame.keys[i]
            if not key then
                key = { swatch = frame:CreateTexture(nil, "ARTWORK"), text = Text(frame) }
                frame.keys[i] = key
            end
            SetFont(key.text, context.fonts.note, keySize)
            key.text:SetText(segment.text)
            widest = math.max(widest, key.text:GetStringWidth())
        end
        local fit = math.max(1, math.floor(context.inner / (widest + 22)))
        local columns = math.max(1, math.min(row.cols or 4, fit, #shown))
        local columnWidth = context.inner / columns
        local lineHeight = keySize + 4
        for i, segment in ipairs(shown) do
            local key = frame.keys[i]
            local keyX = ((i - 1) % columns) * columnWidth
            local keyY = height + math.floor((i - 1) / columns) * lineHeight
            key.swatch:ClearAllPoints()
            key.swatch:SetPoint("TOPLEFT", keyX, -(keyY + 3))
            key.swatch:SetSize(7, 7)
            key.swatch:SetColorTexture(segment.color[1], segment.color[2], segment.color[3], 1)
            SetFont(key.text, context.fonts.note, keySize)
            SetColor(key.text, look.note)
            key.text:ClearAllPoints()
            key.text:SetPoint("TOPLEFT", keyX + 11, -keyY)
            key.text:SetText(segment.text)
            key.swatch:Show()
            key.text:Show()
        end
        for i = #shown + 1, #frame.keys do
            frame.keys[i].swatch:Hide()
            frame.keys[i].text:Hide()
        end
        height = height + math.ceil(#shown / columns) * lineHeight
        if row.foot then
            SetFont(frame.foot, context.fonts.note, keySize)
            SetColor(frame.foot, look.note)
            frame.foot:ClearAllPoints()
            frame.foot:SetPoint("TOPLEFT", 0, -height)
            frame.foot:SetText(row.foot)
            frame.foot:Show()
            height = height + lineHeight
        else
            frame.foot:Hide()
        end
        frame:SetHeight(height)
        y = y - height - 8
    end
    return y - BLOCK_GAP + 4
end

-- What +10 of each stat gets you, in a card (the tab's switch picks melee, ranged or caster).
function LAYOUTS.worth(self, block, y, context)
    local rows, stale = Rows("worth", ns.Worth)
    if not rows or #rows == 0 then return y end
    local look = context.look
    local card = self:Get("card")
    card:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD, y)
    card:SetWidth(context.inner)
    card.bg:SetColorTexture(unpack(look.cardBg))
    Edges(card, look.cardEdge, context.pixel)
    local gold = { SectionColor("Insights") }
    local titleSize = context.size + look.sizes.header
    SetFont(card.title, context.fonts.bold, titleSize)
    card.title:SetText("What +10 of each gets you")
    card.title:SetTextColor(gold[1], gold[2], gold[3])

    local inner = context.inner - 20
    local down = 10 + titleSize + 10
    local textSize = context.size + look.sizes.body
    local noteSize = context.size + look.sizes.note - 1
    for i, row in ipairs(rows) do
        local parts = card.rows[i]
        if not parts then
            parts = { stat = Text(card), head = Text(card), track = card:CreateTexture(nil, "ARTWORK"),
                fill = card:CreateTexture(nil, "ARTWORK", nil, 1), detail = Text(card) }
            parts.stat:SetJustifyH("LEFT")
            card.rows[i] = parts
        end
        SetFont(parts.stat, context.fonts.bold, textSize)
        SetFont(parts.head, context.fonts.bold, textSize)
        SetFont(parts.detail, context.fonts.note, noteSize)
        parts.stat:ClearAllPoints()
        parts.stat:SetPoint("TOPLEFT", 10, -down)
        parts.stat:SetText(row.stat)
        SetColor(parts.stat, look.text)
        parts.head:ClearAllPoints()
        parts.head:SetPoint("TOPRIGHT", -10, -down)
        parts.head:SetText(row.headline)
        KeepApart(parts.stat, parts.head, inner)
        local r, g, b = SectionColor(row.colorKey)
        parts.head:SetTextColor(r, g, b, stale and 0.45 or 1)
        down = down + textSize + 4
        parts.track:ClearAllPoints()
        parts.track:SetPoint("TOPLEFT", 10, -down)
        parts.track:SetSize(inner, 3)
        parts.track:SetColorTexture(unpack(look.track))
        -- Full at a 40% gain, so the bars compare across the different kinds of gain.
        local fill = row.gain and math.max(0, math.min(1, row.gain / 0.4)) or 0
        parts.fill:ClearAllPoints()
        parts.fill:SetPoint("TOPLEFT", parts.track, "TOPLEFT")
        parts.fill:SetSize(math.max(context.pixel, inner * fill), 3)
        parts.fill:SetColorTexture(r, g, b, 1)
        parts.fill:SetShown(fill > 0)
        down = down + 6
        parts.detail:ClearAllPoints()
        parts.detail:SetPoint("TOPLEFT", 10, -down)
        parts.detail:SetWidth(inner)
        parts.detail:SetWordWrap(true)
        parts.detail:SetJustifyH("LEFT")
        parts.detail:SetText(row.detail)
        SetColor(parts.detail, look.note)
        down = down + parts.detail:GetStringHeight() + 8
        for _, part in pairs(parts) do part:Show() end
        parts.fill:SetShown(fill > 0) -- after the loop, which showed it
    end
    for i = #rows + 1, #card.rows do
        for _, part in pairs(card.rows[i]) do part:Hide() end
    end
    card:SetHeight(down + 2)
    return y - down - 2 - BLOCK_GAP - 4
end

-- Short labelled values that wrap onto new lines.
function LAYOUTS.chips(self, block, y, context)
    local chips = Rows(block.key, block.chips)
    if not chips or #chips == 0 then return y end
    local collapsed
    y, collapsed = self:Header(context, y, block.key, block.title, block.colorKey)
    if collapsed then return y - BLOCK_GAP end
    local look = context.look
    local size = context.size + look.sizes.body
    local height = size + 8
    local x = 0
    for _, text in ipairs(chips) do
        local chip = self:Get("chip")
        SetFont(chip.text, context.fonts.bold, size)
        chip.text:SetText(text)
        SetColor(chip.text, look.text)
        local width = chip.text:GetStringWidth() + 14
        if x > 0 and x + width > context.inner then
            x, y = 0, y - height - 5
        end
        chip:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD + x, y)
        chip:SetSize(width, height)
        chip.bg:SetColorTexture(unpack(look.cardBg))
        Edges(chip, look.cardEdge, context.pixel)
        x = x + width + 5
    end
    y = y - height - 5
    if block.foot then y = self:Foot(context, y, block.foot) end
    return y - BLOCK_GAP
end

-- One small card: icon, title (in its colour), a number on the right, and lines underneath
-- ({ text, dim }). Returns the y under it.
function Panel:Entry(context, y, card)
    local look = context.look
    local entry = self:Get("entry")
    entry:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD, y)
    entry:SetWidth(context.inner)
    entry.bg:SetColorTexture(unpack(look.cardBg))
    Edges(entry, look.cardEdge, context.pixel)
    local pad = 7
    local titleSize = context.size + look.sizes.body
    local lineSize = context.size + look.sizes.note - 1
    local iconSize = titleSize + 12
    local textX = pad
    if card.icon then
        entry.icon:SetTexture(card.icon)
        entry.icon:ClearAllPoints()
        entry.icon:SetPoint("TOPLEFT", pad, -pad)
        entry.icon:SetSize(iconSize, iconSize)
        entry.icon:Show()
        textX = pad + iconSize + 8
    else
        entry.icon:Hide()
    end
    SetFont(entry.right, context.fonts.note, lineSize)
    entry.right:SetText(card.right or "")
    if card.rightColor then SetColor(entry.right, card.rightColor) else SetColor(entry.right, look.note) end
    entry.right:ClearAllPoints()
    entry.right:SetPoint("TOPRIGHT", -pad, -pad - 1)
    SetFont(entry.title, context.fonts.bold, titleSize)
    entry.title:SetText(card.title or "")
    if card.color then SetColor(entry.title, card.color) else SetColor(entry.title, look.text) end
    entry.title:ClearAllPoints()
    entry.title:SetPoint("TOPLEFT", textX, -pad)
    entry.title:SetWidth(math.max(20, context.inner - textX - pad - entry.right:GetStringWidth() - 8))
    local down = pad + titleSize + 4
    local lines = card.lines or {}
    for i, line in ipairs(lines) do
        local text = entry.lines[i]
        if not text then
            text = entry:CreateFontString(nil, "OVERLAY")
            text:SetJustifyH("LEFT")
            entry.lines[i] = text
        end
        SetFont(text, line.bold and context.fonts.bold or context.fonts.note, line.bold and lineSize + 1 or lineSize)
        text:SetWordWrap(true)
        text:ClearAllPoints()
        text:SetPoint("TOPLEFT", textX, -down)
        text:SetWidth(context.inner - textX - pad)
        text:SetText(line.text)
        if line.dim then SetColor(text, look.note) else SetColor(text, look.text) end
        text:Show()
        down = down + text:GetStringHeight() + 3
    end
    for i = #lines + 1, #entry.lines do entry.lines[i]:Hide() end
    local height = math.max(down, pad + iconSize) + pad
    entry:SetHeight(height)
    return y - height - 5
end

local GOOD, BAD = ns.GOOD_HEX, ns.BAD_HEX

-- One change from the tracker, as a card: what it was, what it replaced, the stats that moved
-- ("+1 Agi  -1 Sta  +6 Armor") and what they add up to ("Real DPS +0.1   Effective health -3%").
local function ChangeCard(change)
    local lines = {}
    if change.sub then lines[#lines + 1] = { text = change.sub, dim = true } end
    if change.deltas and #change.deltas > 0 then
        local parts = {}
        for _, delta in ipairs(change.deltas) do
            parts[#parts + 1] = string.format("%s%+d|r %s", delta[2] > 0 and GOOD or BAD, delta[2], delta[1])
        end
        lines[#lines + 1] = { text = table.concat(parts, "    ") }
    end
    if change.effects and #change.effects > 0 then
        local parts = {}
        for _, effect in ipairs(change.effects) do
            parts[#parts + 1] = string.format("%s %s%s|r", effect[1], effect[3] and GOOD or BAD, effect[2])
        end
        lines[#lines + 1] = { text = table.concat(parts, "     "), bold = true }
    end
    if #lines == 0 then lines[1] = { text = "no change to your stats", dim = true } end
    local color
    if change.quality and C_Item.GetItemQualityColor then
        local ok, r, g, b = pcall(C_Item.GetItemQualityColor, change.quality)
        if ok and r then color = { r, g, b } end
    end
    return { icon = change.icon, title = change.title, color = color, right = ns.Ago(change.time), lines = lines }
end

-- What changed since you logged in, newest first.
function LAYOUTS.changes(self, block, y, context)
    local changes = ns.Changes or {}
    if #changes == 0 and block.hideEmpty then return y end
    local collapsed
    y, collapsed = self:Header(context, y, block.key, block.title, block.colorKey)
    if collapsed then return y - BLOCK_GAP end
    if #changes == 0 then
        return self:Foot(context, y, "Nothing yet. Gear swaps, skill-ups and level-ups show up here, with what they changed.") - BLOCK_GAP
    end
    for i = 1, math.min(#changes, block.limit or #changes) do
        y = self:Entry(context, y, ChangeCard(changes[i]))
    end
    return y - BLOCK_GAP + 5
end

-- Rows of small cards from a block's items() (casts from full mana per spell).
function LAYOUTS.entries(self, block, y, context)
    local items = Rows(block.key, block.items)
    if (not items or #items == 0) and block.hideEmpty then return y end
    local collapsed
    y, collapsed = self:Header(context, y, block.key, block.title, block.colorKey)
    if collapsed then return y - BLOCK_GAP end
    if not items or #items == 0 then
        return self:Foot(context, y, block.empty or "Nothing to show.") - BLOCK_GAP
    end
    local r, g, b = SectionColor(block.colorKey)
    for _, item in ipairs(items) do
        local card = {}
        for key, value in pairs(item) do card[key] = value end
        card.rightColor = card.rightColor or { r, g, b }
        y = self:Entry(context, y, card)
    end
    return y - BLOCK_GAP + 5
end

-- Line graphs over time: block.series() gives { label, colorKey, values = { numbers }, format }
-- per graph (format turns a value into text); block.foot() a line under them all.
local GRAPH_HEIGHT = 34

function LAYOUTS.graph(self, block, y, context)
    if ns.db.sections[block.key] == false then return y end
    local series = Rows(block.key, block.series)
    if not series then return y end
    local collapsed
    y, collapsed = self:Header(context, y, block.key, block.title, block.colorKey)
    if collapsed then return y - BLOCK_GAP end
    if #series == 0 then
        return self:Foot(context, y, block.empty or "Nothing yet.") - BLOCK_GAP
    end
    local look = context.look
    local textSize = context.size + look.sizes.body
    for _, one in ipairs(series) do
        local graph = self:Get("graph")
        graph:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD, y)
        graph:SetSize(context.inner, textSize + 4 + GRAPH_HEIGHT)
        local r, g, b = SectionColor(one.colorKey)
        local values = one.values
        local first, last = values[1], values[#values]
        SetFont(graph.label, context.fonts.body, textSize)
        SetFont(graph.right, context.fonts.bold, textSize)
        graph.label:SetText(one.label)
        SetColor(graph.label, look.label)
        local change = ""
        if first and first ~= 0 and last then
            local percent = (last / first - 1) * 100
            change = string.format("  |cff%s%+.0f%%|r", percent >= 0 and "73cc78" or "de6b61", percent)
        end
        graph.right:SetText(one.format(first) .. "  >  " .. one.format(last) .. change)
        graph.right:SetTextColor(r, g, b)
        KeepApart(graph.label, graph.right, context.inner)
        local top = textSize + 4
        graph.box:ClearAllPoints()
        graph.box:SetPoint("TOPLEFT", 0, -top)
        graph.box:SetSize(context.inner, GRAPH_HEIGHT)
        graph.box:SetColorTexture(unpack(look.cardBg))
        local low, high = math.huge, -math.huge
        for _, value in ipairs(values) do
            low, high = math.min(low, value), math.max(high, value)
        end
        if high - low < 1e-6 then low, high = low - 1, high + 1 end
        local count = #values
        local function Point(i)
            local x = count > 1 and (i - 1) / (count - 1) * (context.inner - 4) + 2 or context.inner / 2
            local fraction = (values[i] - low) / (high - low)
            return x, -(top + 3 + (1 - fraction) * (GRAPH_HEIGHT - 6))
        end
        local used = 0
        for i = 2, count do
            used = used + 1
            local line = graph.lines[used]
            if not line then
                line = graph:CreateLine(nil, "ARTWORK")
                graph.lines[used] = line
            end
            local x1, y1 = Point(i - 1)
            local x2, y2 = Point(i)
            line:SetStartPoint("TOPLEFT", graph, x1, y1)
            line:SetEndPoint("TOPLEFT", graph, x2, y2)
            line:SetThickness(1.5)
            line:SetColorTexture(r, g, b, 0.95)
            line:Show()
        end
        for i = used + 1, #graph.lines do graph.lines[i]:Hide() end
        y = y - (top + GRAPH_HEIGHT) - 8
    end
    local foot = block.foot and block.foot()
    if foot then y = self:Foot(context, y, foot) end
    return y - BLOCK_GAP + 4
end

-- The switch on a line of its own, for anyone who has a choice: "Show as", and the buttons as one
-- outlined group on the right.
function LAYOUTS.role(self, block, y, context)
    local roles = ns.Roles()
    if not roles then return y end
    local look = context.look
    local bar = self:Get("roleBar")
    local size = context.size + look.sizes.body
    local height = size + 8
    bar:SetPoint("TOPLEFT", self.content, "TOPLEFT", PAD, y)
    bar:SetSize(context.inner, height)
    SetFont(bar.label, context.fonts.body, size)
    bar.label:SetText("Show as")
    SetColor(bar.label, look.label)
    local gold = { SectionColor("Insights") }
    local x, pixel = 0, context.pixel
    for i = #roles + 1, #bar.buttons do bar.buttons[i]:Hide() end
    -- Five choices may not fit beside "Show as": tighter padding, then a size smaller; failing that the
    -- label goes, and the text gets smaller (down to 7) until they fit on their own.
    local textSize, pad = size - 1, 18
    local room = context.inner - (Width(bar.label) or 0) - 12
    for _ = 1, 20 do
        local total = 2 * pixel
        for i = 1, #roles do
            local button = bar.buttons[i]
            SetFont(button.text, context.fonts.bold, textSize)
            button.text:SetText(ROLE_NAMES[roles[i]])
            total = total + button.text:GetStringWidth() + pad
        end
        if total <= room then break end
        if pad > 8 then
            pad = pad - 5
        elseif textSize > size - 2 then
            textSize = textSize - 1
        elseif room < context.inner then
            room = context.inner
        elseif textSize > 7 then
            textSize = textSize - 1
        else
            break
        end
    end
    for i = #roles, 1, -1 do
        local button = bar.buttons[i]
        button:Show()
        button.role = roles[i]
        local width = button.text:GetStringWidth() + pad
        button:SetSize(width, height - 2 * pixel)
        button:ClearAllPoints()
        button:SetPoint("TOPRIGHT", bar.group, "TOPRIGHT", -(x + pixel), -pixel)
        x = x + width
        PaintRole(button, look, gold)
    end
    bar.label:SetShown(bar.label:GetStringWidth() + x + 12 <= context.inner)
    bar.group:ClearAllPoints()
    bar.group:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
    bar.group:SetSize(x + 2 * pixel, height)
    Edges(bar.group, look.switchEdge, pixel)
    return y - height - BLOCK_GAP
end

------------------------------------------------------------------------------
-- Layout
------------------------------------------------------------------------------

function Panel:Layout()
    if self.mode == "replace" then self:ShowListParts(FrogLib.Util.GamepadUI()) end
    local db, content = ns.db, self.content
    local theme = ns.Theme()
    local look = LOOKS[theme]
    outline = look.shadow and "SHADOW" or ""
    local size = db.size
    local context = {
        look = look, fonts = ns.Fonts(theme), size = size, pixel = OnePixel(content),
        rowHeight = size + look.sizes.body + 4 + db.rowGap,
    }

    local tabHeight = self:LayTabs(context)
    self.scroll:ClearAllPoints()
    self.scroll:SetPoint("TOPLEFT", 0, -(4 + tabHeight))
    self.scroll:SetPoint("BOTTOMRIGHT", 0, 4)

    local width = self.scroll:GetWidth()
    if not width or width < 50 then return end
    content:SetWidth(width)
    context.inner = width - 2 * PAD
    context.half = (context.inner - GAP) / 2
    -- Narrow (little extra width, or a slim "beside" panel): tiles two to a row, stats stacked; 280 is
    -- about where three tiles' numbers and two stats side by side crowd (the default extra width gives 323).
    context.narrow = context.inner < NARROW

    self.over:SetFrameLevel(content:GetFrameLevel() + 30)
    pcall(self.PaintFades, self, look)

    if look.border and self.mode == "replace" then
        self.frame.border:SetAtlas(look.border)
        self.frame.border:Show()
    else
        self.frame.border:Hide()
    end

    self.used = {}
    local y = -4
    local blocks = CurrentTab().blocks
    if type(blocks) == "function" then
        local ok, worked = pcall(blocks)
        blocks = ok and worked or {}
    end
    for _, block in ipairs(blocks) do
        local ok, below = pcall(LAYOUTS[block.kind], self, block, y, context)
        if ok and type(below) == "number" then
            y = below
        elseif not ok then
            self:Report(below)
        end
    end
    for kind, pool in pairs(self.pools) do
        for i = (self.used[kind] or 0) + 1, #pool do pool[i]:Hide() end
    end

    content:SetHeight(math.max(1, -y))
    self.scroll:UpdateScrollChildRect()
    self:PlaceThumb()
    self:UpdateTicker()
end

-- A block that failed is left out so the rest still shows; its error goes to the game's error handler (BugSack
-- and the like), once a session each, so it gets seen and reported instead of the block quietly missing.
function Panel:Report(err)
    self.reported = self.reported or {}
    local message = tostring(err)
    if self.reported[message] then return end
    self.reported[message] = true
    local handler = geterrorhandler and geterrorhandler()
    if handler then pcall(handler, message) end
end

-- The Gear tab's countdowns (weapon buffs, ammo) and "4m ago" times: redrawn each second while
-- that tab is on screen, and only then.
function Panel:UpdateTicker()
    local want = self.frame:IsVisible() and CurrentTab().key == "gear"
    if want and not self.ticker then
        self.ticker = C_Timer.NewTicker(1, function()
            if Panel.frame:IsVisible() and CurrentTab().key == "gear" then
                Panel:Queue()
            else
                Panel:UpdateTicker()
            end
        end)
    elseif not want and self.ticker then
        self.ticker:Cancel()
        self.ticker = nil
    end
end

------------------------------------------------------------------------------
-- Updates: events only while the panel is on screen, gathered into one redraw.
------------------------------------------------------------------------------

function Panel:Queue()
    if self.queued then return end
    self.queued = true
    C_Timer.After(0.25, function()
        self.queued = false
        if self.frame:IsVisible() then self:Layout() end
    end)
end

-- In combat the sheet holds still (unit events like UNIT_AURA fire constantly there) and
-- catches up once when combat ends.
function Panel:OnEvent(event, unit)
    -- The gamepad interface turned on or off with the window open: Blizzard's rows follow it
    -- (the game settles the switch a moment after the event, as FrogLib's CVar.lua finds).
    if event == "INPUT_DEVICE_INTERFACE_TRANSITION" then
        C_Timer.After(0.5, function()
            if Panel.mode == "replace" and Panel.frame:IsVisible() then Panel:HideList() end
        end)
        return
    end
    if event == "UNIT_PET" and unit ~= "player" then return end -- another player's pet
    if event == "PLAYER_REGEN_ENABLED" or not InCombatLockdown() then self:Queue() end
end

-- An event this client doesn't have raises an error when registered, so each is tried alone.
-- Events only come in while the panel is shown; showing it lays it out fresh.
function Panel:OnShow()
    local frame = self.frame
    for _, event in ipairs(ns.UnitEvents) do pcall(frame.RegisterUnitEvent, frame, event, "player", "pet") end
    for _, event in ipairs(ns.Events) do pcall(frame.RegisterEvent, frame, event) end
    pcall(frame.RegisterEvent, frame, "PLAYER_REGEN_ENABLED")
    pcall(frame.RegisterEvent, frame, "INPUT_DEVICE_INTERFACE_TRANSITION")
    if self.mode == "replace" then self:HideList() end
    self:Layout()
end

function Panel:OnHide()
    self.frame:UnregisterAllEvents()
    self:UpdateTicker()
    HideTip()
end

------------------------------------------------------------------------------
-- Placement
------------------------------------------------------------------------------

local function StatsList() return _G.CharacterStatsPaneScrollBox end

-- Everything else in the list is as see-through as the list but still takes the mouse wherever the panel
-- doesn't: Blizzard's rows and scroll bar (when the character window raises itself the game can bring the
-- panel's level down to theirs, so they won the tabs) and other addons' frames in it (a stats list of their
-- own, EllesmereUI's item level). Hidden with mouse and keyboard; left alone under the gamepad interface,
-- where the pad moves through Blizzard's rows (their tooltips are the stats it can reach) and can't use the
-- panel's tabs anyway. A frame that ignores the list's alpha is meant to be seen there, so it stays.
Panel.hidden = {}

local function Locked(part) return InCombatLockdown() and part:IsProtected() end

local function HideParts(...)
    for i = 1, select("#", ...) do
        local part = select(i, ...)
        if part ~= Panel.frame and part:IsShown() and not part:IsIgnoringParentAlpha() and not Locked(part) then
            part:Hide()
            Panel.hidden[part] = true
        end
    end
end

-- Hides them, or brings back only what StatSheet hid and is still in the list (an addon may have moved
-- its frame elsewhere since). Run on each layout too: another addon may build or show its frames there
-- after the window opens. Not while the audit reads Blizzard's rows (Audit.lua).
function Panel:ShowListParts(shown)
    local box = StatsList()
    if not box then return end
    if not shown then
        if self.auditing then return end
        HideParts(box:GetChildren())
        return
    end
    for part in pairs(self.hidden) do
        if not Locked(part) then
            if part:GetParent() == box then part:Show() end
            self.hidden[part] = nil
        end
    end
end

-- The list stays where it is (it decides when the stats tab is showing) but draws nothing.
-- The client sets its alpha back on some refreshes, so that's undone as it happens.
function Panel:HideList()
    local box = StatsList()
    if not box then return end
    self:ShowListParts(FrogLib.Util.GamepadUI())
    if not self.hooked then
        self.hooked = true
        hooksecurefunc(box, "SetAlpha", function(list, alpha)
            if Panel.mode == "replace" and alpha ~= 0 and not Panel.settingAlpha then
                Panel.settingAlpha = true
                list:SetAlpha(0)
                Panel.settingAlpha = false
            end
        end)
    end
    self.settingAlpha = true
    box:SetAlpha(0)
    self.settingAlpha = false
end

-- The character window and its stats pane grow by db.extraWidth after each of Forever's own resizes
-- (CharacterFrame:UpdateSize: 631 wide, a 233 stats pane); Blizzard's pane art is widened to match:
-- the pane's backdrop and the stone header behind the level line and sidebar tabs (StoneBG in the
-- beta, StoneBG3 since release; the tabs and level line centre on the widened pane).
local PANE_WIDTH = 233
local PANE_ART = { ["ui-character-info-stat-bg"] = true, ["ui-character-info-stat-stonebg"] = true,
    ["ui-character-info-stat-stonebg3"] = true }

function Panel:Widen()
    local characterFrame = _G.CharacterFrame
    if not (characterFrame and characterFrame.RightPaneHost and characterFrame.UpdateSize) then return end
    if not self.sizeHooked then
        self.sizeHooked = true
        hooksecurefunc(characterFrame, "UpdateSize", function() Panel:Widen() end)
    end
    if InCombatLockdown() and characterFrame:IsProtected() then return end
    local collapsed = characterFrame.IsRightPaneCollapsed and characterFrame:IsRightPaneCollapsed()
    local mode = self.mode or ns.db.mode
    local extra = (not collapsed and mode == "replace") and (ns.db.extraWidth or 0) or 0
    -- The window's width counts FrogUI's extra too (FrogLib's Sheet.lua): set on its own, the
    -- last addon to set it would leave the other's pane hanging over the window's edge.
    FrogLib.Sheet.SetExtra("StatSheet", "right", mode == "replace" and (ns.db.extraWidth or 0) or 0)
    characterFrame:SetWidth(FrogLib.Sheet.Width())
    local host = characterFrame.RightPaneHost
    host:SetWidth(PANE_WIDTH + extra)
    for _, region in ipairs({ host:GetRegions() }) do
        local atlas = region.GetAtlas and region:GetAtlas()
        if region == host.StoneBg or (type(atlas) == "string" and PANE_ART[atlas:lower()]) then
            region:SetWidth(PANE_WIDTH + extra)
        end
    end
end

function Panel:Apply()
    self:Create()
    local frame, db = self.frame, ns.db
    local box = StatsList()
    local mode = db.mode
    if mode == "replace" and not box then mode = "beside" end
    self.mode = mode
    pcall(self.Widen, self)

    frame:ClearAllPoints()
    if mode == "replace" then
        frame:SetParent(box)
        frame:SetIgnoreParentAlpha(true)
        frame:SetAllPoints(box)
        frame:SetFrameLevel(box:GetFrameLevel() + 20)
        frame:SetBackdrop(nil)
        self:HideList()
    else
        if box then
            self:ShowListParts(true)
            self.settingAlpha = true
            box:SetAlpha(1)
            self.settingAlpha = false
        end
        local sheet = _G.CharacterFrame
        frame:SetParent(_G.PaperDollFrame or sheet)
        frame:SetIgnoreParentAlpha(false)
        frame:SetPoint("TOPLEFT", sheet, "TOPRIGHT", 2, 0)
        frame:SetPoint("BOTTOMLEFT", sheet, "BOTTOMRIGHT", 2, 0)
        frame:SetWidth(db.width)
        frame:SetFrameStrata(sheet:GetFrameStrata())
        frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
        frame:SetBackdropColor(0.05, 0.05, 0.05, 0.92)
        frame:SetBackdropBorderColor(0, 0, 0, 1)
    end
    frame:Show()
    if frame:IsVisible() then self:Layout() end
    self:HookRetry()
end

-- The stats list may not exist yet at login, so "replace" falls back to "beside". Try again
-- each time the character window opens until the chosen mode sticks.
function Panel:HookRetry()
    local characterFrame = _G.CharacterFrame
    if self.retryHooked or not characterFrame then return end
    self.retryHooked = true
    characterFrame:HookScript("OnShow", function()
        if Panel.mode ~= ns.db.mode and not InCombatLockdown() then Panel:Apply() end
    end)
end
