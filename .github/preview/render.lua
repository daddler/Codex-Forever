--------------------------------------------------
-- Vorschau: zeichnet, was das Addon baut (ohne Spiel)
--------------------------------------------------
-- Laedt das ganze Addon mit der Attrappe der Tests (wow_stub.lua), ersetzt
-- deren leere SetPoint/SetTexture/... durch merkende, spielt eine Szene ab
-- und schreibt jede sichtbare Flaeche und Schrift mit ihrer aufgeloesten Lage
-- nach <aus>. render.py malt daraus ein Bild.
--
--   python3 .github/preview/render.py <Szene> <Bild.png>
--
-- WAS DAS BILD NICHT IST: ein Bildschirmfoto. Texturen des Spiels (Symbole,
-- Karten der klassischen Dungeons) fehlen und stehen als graue Flaeche da,
-- Schriftbreiten sind nachgerechnet. Es zeigt Anordnung, Groessen, Farben,
-- Ueberlauf - "gebaut wie gedacht", nie "im Spiel gesehen".
--------------------------------------------------
local ROOT, SCENE, OUT, METRICS = arg[1], arg[2], arg[3], arg[4]
package.path = ROOT .. "/.github/tests/?.lua;" .. package.path
local stub = require("wow_stub")
local M = stub.Methods
local FONT = dofile(METRICS)

local gen, seq, all = 0, 0, {}
local function Dirty() gen = gen + 1 end
local function Track(o) seq = seq + 1 o._id = seq all[#all + 1] = o Dirty() return o end

local Rect
local FX = { LEFT = 0, RIGHT = 1, TOPLEFT = 0, BOTTOMLEFT = 0, TOPRIGHT = 1, BOTTOMRIGHT = 1 }
local FY = { TOP = 1, BOTTOM = 0, TOPLEFT = 1, TOPRIGHT = 1, BOTTOMLEFT = 0, BOTTOMRIGHT = 0 }
local function Fx(p) return FX[p] or 0.5 end
local function Fy(p) return FY[p] or 0.5 end

--------------------------------------------------
-- Schrift
--------------------------------------------------
local function FontOf(fs)
    local f = type(fs._path) == "string" and fs._path:match("([^\\/]+)%.[tT][tT][fF]$")
    return FONT[f] or FONT["IBMPlexSans-Regular"], fs._fsize or 12
end
local function Codes(s)
    local out = {}
    for c in tostring(s):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        local a, b, d, e = c:byte(1, 4)
        if not b then out[#out + 1] = a
        elseif not d then out[#out + 1] = (a - 192) * 64 + b - 128
        elseif not e then out[#out + 1] = ((a - 224) * 64 + b - 128) * 64 + d - 128
        else out[#out + 1] = 0x25A0 end
    end
    return out
end
local function Plain(s)
    return (tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", "")
        :gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", "  "):gsub("|A.-|a", "  "):gsub("|n", "\n"):gsub("||", "|"))
end
local function Width(fs, s)
    local f, size = FontOf(fs)
    local w = 0
    for _, c in ipairs(Codes(s)) do w = w + (f[c] or f[110] or 0.5) end
    return w * size
end
local function Wrap(fs, s, max)
    local lines = {}
    for part in (Plain(s) .. "\n"):gmatch("(.-)\n") do
        local cur = ""
        for word in part:gmatch("%S+") do
            local try = cur == "" and word or (cur .. " " .. word)
            if max and Width(fs, try) > max and cur ~= "" then lines[#lines + 1] = cur cur = word else cur = try end
        end
        lines[#lines + 1] = cur
    end
    return lines
end
local function LineH(fs) return (fs._fsize or 12) * 1.18 + (fs._spacing or 0) end
local function TextBox(fs, width)
    if width and width < 6 then width = nil end
    local max = (fs._wrap ~= false and width and width > 0) and width or nil
    local lines = Wrap(fs, fs._text or "", max)
    local w = 0
    for _, l in ipairs(lines) do w = math.max(w, Width(fs, l)) end
    return w, #lines * LineH(fs), lines
end

--------------------------------------------------
-- Lage
--------------------------------------------------
local busy = {}
-- Massstab samt Eltern: das Spiel rechnet Groesse, Versatz und Schrift eines
-- Rahmens in seinen eigenen Einheiten.
local function Eff(o)
    local s = 1
    while type(o) == "table" and o ~= UIParent do
        s = s * (rawget(o, "_scale") or 1)
        o = rawget(o, "_parent")
    end
    return s
end
function Rect(o)
    if type(o) ~= "table" then o = UIParent end
    if o == UIParent then return 0, 0, o._w, o._h end
    if o._rgen == gen and o._r then return o._r[1], o._r[2], o._r[3], o._r[4] end
    if busy[o] then return 0, 0, 1, 1 end
    -- Fuellung eines waagerechten Balkens: so breit wie ihr Stand - an ihrer
    -- Kante haengen Markierungen (Heilung, Restschaden der DoTs).
    local host = rawget(o, "_barOf")
    if host and host._orient ~= "VERTICAL" then
        local l, b, w, h = Rect(host)
        if not l then return nil end
        local lo, hi = host._min or 0, host._max or 1
        local v = hi > lo and math.max(0, math.min(1, ((host._value or 0) - lo) / (hi - lo))) or 0
        return host._reverse and l + w * (1 - v) or l, b, w * v, h
    end
    busy[o] = true
    local xs, ys = {}, {}
    if #o._points == 0 and o._isRegion and o._all == nil then
        busy[o] = nil
        return nil
    end
    local s = Eff(o)
    for _, p in ipairs(o._points) do
        local l, b, w, h = Rect(p[2])
        if l then
            xs[Fx(p[1])] = l + w * Fx(p[3]) + p[4] * s
            ys[Fy(p[1])] = b + h * Fy(p[3]) + p[5] * s
        end
    end
    if next(xs) == nil then busy[o] = nil return nil end
    local function Axis(t, size)
        if t[0] and t[1] then return t[0], t[1] - t[0] end
        -- Kante + Mitte ("TOPLEFT" und "RIGHT"): die eigene Groesse gewinnt.
        local own = size and size > 0
        if t[0] and t[0.5] and not own then return t[0], (t[0.5] - t[0]) * 2 end
        if t[1] and t[0.5] and not own then return 2 * t[0.5] - t[1], (t[1] - t[0.5]) * 2 end
        size = (size or 0) * s
        if t[0] then return t[0], size elseif t[1] then return t[1] - size, size end
        return t[0.5] - size / 2, size
    end
    local ew, eh = o._w, o._h
    if o._type == "FontString" then
        local fixed = (xs[0] and xs[1]) and (xs[1] - xs[0]) / s or ew
        local tw, th = TextBox(o, fixed)
        o._nat = not fixed or fixed <= 0   -- Breite aus dem Text: nie kuerzen
        ew = (ew and ew > 0) and ew or tw
        eh = (eh and eh > 0) and eh or th
    end
    local l, w = Axis(xs, ew or 0)
    local b, h = Axis(ys, eh or 0)
    busy[o] = nil
    o._rgen, o._r = gen, { l, b, w, h }
    return l, b, w, h
end

function M:SetPoint(p, rel, rp, x, y)
    if type(rel) == "number" then x, y, rel, rp = rel, rp, nil, nil end
    if type(rp) == "number" then x, y, rp = rp, x, nil end
    if type(rel) == "string" then rel = _G[rel] end
    rel = type(rel) == "table" and rel or self._parent or UIParent
    for i = #self._points, 1, -1 do if self._points[i][1] == p then table.remove(self._points, i) end end
    self._points[#self._points + 1] = { p, rel, rp or p, tonumber(x) or 0, tonumber(y) or 0 }
    Dirty()
end
function M:ClearAllPoints() self._points = {} Dirty() end
function M:SetAllPoints(rel)
    self._points = {}
    rel = type(rel) == "table" and rel or self._parent or UIParent
    M.SetPoint(self, "TOPLEFT", rel, "TOPLEFT", 0, 0)
    M.SetPoint(self, "BOTTOMRIGHT", rel, "BOTTOMRIGHT", 0, 0)
end
function M:GetNumPoints() return #self._points end
function M:GetPoint(i) local p = self._points[i or 1] if p then return unpack(p) end end
function M:SetWidth(v) self._w = tonumber(v) Dirty() end
function M:SetHeight(v) self._h = tonumber(v) Dirty() end
function M:SetSize(w, h) self._w, self._h = tonumber(w), tonumber(h) or tonumber(w) Dirty() end
function M:SetScale(s) self._scale = tonumber(s) or 1 Dirty() end
function M:GetWidth() local _, _, w = Rect(self) return w and w / Eff(self) or self._w or 0 end
function M:GetHeight() local _, _, _, h = Rect(self) return h and h / Eff(self) or self._h or 0 end
function M:GetSize() return M.GetWidth(self), M.GetHeight(self) end
function M:GetLeft() local l = Rect(self) return l and l / Eff(self) end
function M:GetRight() local l, _, w = Rect(self) return l and l + w end
function M:GetBottom() local _, b = Rect(self) return b end
function M:GetTop() local _, b, _, h = Rect(self) return b and (b + h) / Eff(self) end
function M:GetRect() return Rect(self) end
function M:GetCenter() local l, b, w, h = Rect(self) if l then return l + w / 2, b + h / 2 end end
function M:GetEffectiveScale() return Eff(self) end
function M:IsMouseOver() return false end
function M:IsForbidden() return false end
function M:GetEffectiveAlpha() return 1 end
function M:IsVisible()
    local o = self
    while type(o) == "table" and o ~= UIParent do
        if not o._shown then return false end
        o = o._parent
    end
    return true
end

--------------------------------------------------
-- Flaechen und Schrift
--------------------------------------------------
function M:SetTexture(t) self._tex, self._color = t, nil return true end
function M:SetAtlas(a) self._tex, self._color = "atlas:" .. tostring(a), nil end
function M:GetTexture() return self._tex end
function M:SetColorTexture(r, g, b, a) self._tex, self._color, self._grad = nil, { r, g, b, a or 1 }, nil end
function M:SetVertexColor(r, g, b, a) self._vc = { r, g, b, a or 1 } self._grad = nil end
function M:SetTexCoord(...) self._tc = { ... } end
function M:SetGradient(dir, a, b) self._grad = { dir, { a.r, a.g, a.b, a.a or 1 }, { b.r, b.g, b.b, b.a or 1 } } end
function M:SetRotation(r) self._rot = r end
function M:SetTextureSliceMargins(l) self._slice = l end
function M:SetDesaturated(v) self._desat = v and true or false end
function M:SetTextColor(r, g, b, a) self._tcol = { r, g, b, a or 1 } end
function M:SetJustifyH(j) self._jh = j end
function M:SetJustifyV(j) self._jv = j end
function M:SetSpacing(s) self._spacing = s Dirty() end
function M:SetWordWrap(v) self._wrap = v and true or false Dirty() end
function M:SetMaxLines(n) self._maxl = n end
function M:SetFont(path, size) self._font, self._path, self._fsize = path ~= nil, path, tonumber(size) Dirty() return true end
function M:GetFont() return self._path, self._fsize or 12, "" end
local setText = M.SetText
function M:SetText(t) setText(self, t) Dirty() end
function M:GetStringWidth() return (TextBox(self, nil)) end
function M:GetUnboundedStringWidth() return (TextBox(self, nil)) end
function M:GetStringHeight()
    local _, _, w = Rect(self)
    local _, h = TextBox(self, (self._w and self._w > 0 or #self._points > 1) and w or nil)
    return h
end
function M:GetNumLines() local _, _, w = Rect(self) local _, _, l = TextBox(self, w) return #l end
function M:SetShown(v) self._shown = v and true or false end
function M:SetFrameStrata(s) self._strata = s end
function M:GetFrameStrata() return self._strata or (self._parent and self._parent ~= UIParent and M.GetFrameStrata(self._parent)) or "MEDIUM" end
function M:GetFrameLevel()
    if self._level then return self._level end
    return (type(self._parent) == "table" and M.GetFrameLevel(self._parent) or 0) + 1
end
function M:SetClipsChildren(v) self._clip = v and true or false end
function M:GetChildren()
    local out = {}
    for _, o in ipairs(all) do if o._parent == self and not o._isRegion then out[#out + 1] = o end end
    return unpack(out)
end
function M:SetScrollChild(c)
    self._child = c c._parent = self c._scrollOf = self self._clip = true
    -- Das Spiel legt das Kind selbst an die Ecke des Bildlauffelds.
    c._points = {}
    M.SetPoint(c, "TOPLEFT", self, "TOPLEFT", 0, 0)
end
function M:GetScrollChild() return self._child end
function M:SetVerticalScroll(v)
    self._vs = v
    if self._child then M.SetPoint(self._child, "TOPLEFT", self, "TOPLEFT", 0, v or 0) end
end
function M:GetVerticalScroll() return self._vs or 0 end
function M:GetVerticalScrollRange()
    if not self._child then return 0 end
    return math.max(0, M.GetHeight(self._child) - M.GetHeight(self))
end
function M:SetStatusBarTexture(t) self._bar = t end
function M:SetStatusBarColor(r, g, b, a) self._barc = { r, g, b, a or 1 } end
-- Die Fuellung eines Balkens: gezeichnet wird der Balken, sie traegt nur Farbe
-- und Verlauf dorthin (K.PaintBar und "Plastisch" malen auf ihr).
local newTexture = M.CreateTexture
function M:GetStatusBarTexture()
    local t = rawget(self, "_fillTex")
    if t then return t end
    t = newTexture(self)
    t._mask = true
    t:SetAllPoints(self)
    t._barOf = self
    local vc, gr = t.SetVertexColor, t.SetGradient
    t.SetVertexColor = function(o, r, g, b, a) vc(o, r, g, b, a) self._barc, self._bargrad = { r, g, b, a or 1 }, nil end
    t.SetGradient = function(o, dir, x, y) gr(o, dir, x, y) self._bargrad = o._grad end
    self._fillTex = t
    if self._orient == "VERTICAL" then self:SetValue(self._value or 0) end
    return t
end
-- Senkrechte Balken: die Fuellung liegt wirklich so hoch wie der Stand - an
-- ihrer Kante haengen Felder (ui/trackfit.lua).
function M:SetReverseFill(v) self._reverse = v and true or false end
function M:SetOrientation(v) self._orient = v if rawget(self, "_fillTex") then self:SetValue(self._value or 0) end end
local setValue = M.SetValue
function M:SetValue(v)
    if setValue then setValue(self, v) else self._value = v end
    local t = self._orient == "VERTICAL" and rawget(self, "_fillTex")
    if t then
        local lo, hi = self._min or 0, self._max or 1
        t:ClearAllPoints()
        t:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 0, 0)
        t:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", 0, 0)
        t:SetHeight(M.GetHeight(self) * math.max(0, math.min(1, (v - lo) / (hi - lo))))
    end
end

local newTex, newFS = M.CreateTexture, M.CreateFontString
function M:CreateTexture(n, layer, t, sub)
    local o = newTex(self, n, layer or "ARTWORK", t, sub)
    o._isRegion, o._w, o._h = true, nil, nil
    return Track(o)
end
function M:CreateFontString(n, layer, inh)
    local o = newFS(self, n, layer, inh)
    o._isRegion, o._layer, o._w, o._h = true, layer or "ARTWORK", nil, nil
    return Track(o)
end
function M:CreateMaskTexture() local o = newTex(self, nil, "ARTWORK") o._mask, o._isRegion = true, true return o end

--------------------------------------------------
-- Laden
--------------------------------------------------
stub.Install()
UIParent._w, UIParent._h, UIParent._points = 1920, 1080, {}
local cf = CreateFrame
CreateFrame = function(kind, name, parent, template)
    local f = cf(kind, name, parent, template)
    f._w, f._h, f._parent = nil, nil, parent
    -- SetAllPoints/SetPoint fehlt oft bei Kindern eines Scrollrahmens.
    return Track(f)
end
_G.CreateFrame = CreateFrame
issecretvalue = function() return false end
GetLocale = function() return "deDE" end
UnitFactionGroup = function() return "Alliance", "Allianz" end
C_Timer.After = function() end
Preview = { stub = stub, methods = M, Rect = Rect }
if loadfile(ROOT .. "/.github/preview/env.lua") then dofile(ROOT .. "/.github/preview/env.lua") end

stub.LoadToc(ROOT)
stub.FireEvent("ADDON_LOADED", "WeintCodex")
WeintCodex.NoFade = true
stub.FireEvent("PLAYER_LOGIN")
dofile(SCENE)

--------------------------------------------------
-- Ausgeben
--------------------------------------------------
local STRATA = { WORLD = 0, BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
local LAYER = { BACKGROUND = 0, BORDER = 1, ARTWORK = 2, OVERLAY = 3, HIGHLIGHT = 4 }
local rootFrame = Preview.root or UIParent
local function Inside(o)
    while type(o) == "table" do
        if o == rootFrame then return true end
        o = o._parent
    end
    return rootFrame == UIParent
end
local function Q(v)
    if type(v) == "number" then return (string.format("%.4f", v):gsub("0+$", ""):gsub("%.$", "")) end
    if type(v) == "boolean" then return tostring(v) end
    if type(v) == "table" then
        local out = {}
        for i = 1, #v do out[i] = Q(v[i]) end
        return "[" .. table.concat(out, ",") .. "]"
    end
    return '"' .. tostring(v):gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"'
end
local rows = {}
for _, o in ipairs(all) do
    local host = o._isRegion and o._parent or o
    local bar = not o._isRegion and o._type == "StatusBar" and o._bar
    if (o._isRegion or bar) and not o._mask and o._layer ~= "HIGHLIGHT" and M.IsVisible(o) and Inside(host) then
        local l, b, w, h = Rect(o)
        if l and w > 0 and h > 0 then
            local alpha, p, clip = 1, o, nil
            while type(p) == "table" and p ~= UIParent do
                alpha = alpha * (p._alpha or 1)
                if p._clip and p ~= o then
                    local cl, cb, cw, ch = Rect(p)
                    if cl then
                        if clip then
                            local x2, y2 = math.min(clip[1] + clip[3], cl + cw), math.min(clip[2] + clip[4], cb + ch)
                            clip[1], clip[2] = math.max(clip[1], cl), math.max(clip[2], cb)
                            clip[3], clip[4] = x2 - clip[1], y2 - clip[2]
                        else clip = { cl, cb, cw, ch } end
                    end
                end
                p = p._parent
            end
            local row = { "z", { STRATA[M.GetFrameStrata(host)] or 3, M.GetFrameLevel(host), bar and 1.5 or (LAYER[o._layer or "ARTWORK"] or 2), o._sublevel or 0, o._id },
                "r", { l, b, w, h }, "a", alpha }
            local function put(k, v) if v ~= nil then row[#row + 1] = k row[#row + 1] = v end end
            put("clip", clip)
            if o._type == "FontString" then
                if (o._text or "") ~= "" then
                    put("text", tostring(o._text)) put("font", type(o._path) == "string" and o._path:match("([^\\/]+)$") or "") put("size", (o._fsize or 12) * Eff(o))
                    put("color", o._tcol or { 1, 1, 1, 1 }) put("jh", o._jh or "CENTER") put("jv", o._jv or "MIDDLE")
                    put("lh", LineH(o) * Eff(o)) put("wrap", o._wrap ~= false) put("nat", o._nat or false)
                    rows[#rows + 1] = row
                end
            elseif bar then
                local lo, hi = o._min or 0, o._max or 1
                local v = hi > lo and math.max(0, math.min(1, ((o._value or 0) - lo) / (hi - lo))) or 0
                row[4] = { rawget(o, "_reverse") and l + w * (1 - v) or l, b, w * v, h }
                put("tex", tostring(o._bar)) put("vc", o._barc or { 1, 1, 1, 1 }) put("grad", rawget(o, "_bargrad"))
                if v > 0 then rows[#rows + 1] = row end
            elseif o._color or o._tex or o._grad then
                put("fill", o._color) put("tex", o._tex and tostring(o._tex)) put("vc", o._vc) put("tc", o._tc) put("blend", o._blend)
                put("grad", o._grad) put("rot", o._rot) put("slice", o._slice) put("desat", o._desat)
                rows[#rows + 1] = row
            end
        end
    end
end
local f = assert(io.open(OUT, "w"))
local l, b, w, h = Rect(rootFrame)
f:write('{"root":' .. Q({ l, b, w, h }) .. ',"rows":[\n')
for i, r in ipairs(rows) do
    local kv = {}
    for k = 1, #r, 2 do kv[#kv + 1] = '"' .. r[k] .. '":' .. Q(r[k + 1]) end
    f:write("{" .. table.concat(kv, ",") .. "}" .. (i < #rows and ",\n" or "\n"))
end
f:write("]}")
f:close()
print(#rows .. " Teile")
if os.getenv("DEBUG") then
    for _, o in ipairs(all) do
        if o._type == "FontString" and (o._text or "") ~= "" and M.IsVisible(o) and Inside(o._parent) then
            local l, b, w, h = Rect(o)
            if not l or w <= 0 or h <= 0 or Width(o, Plain(o._text)) > w + 2 then
                print(string.format("%s | %s %s %s %s | want %.0f | pts %d _w %s", tostring(o._text):sub(1, 60), tostring(l), tostring(b), tostring(w), tostring(h), Width(o, Plain(o._text)), #o._points, tostring(o._w)))
                for _, p in ipairs(o._points) do local a, c, d, e = Rect(p[2]) print("    ", p[1], p[3], p[4], p[5], a, c, d, e) end
            end
        end
    end
end
