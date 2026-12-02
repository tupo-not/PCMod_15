function table.Copy(t) if type(t)~='table' then return t end local o={} for k,v in pairs(t) do o[k]=table.Copy(v) end return o end
function table.Count(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
function istable(v) return type(v)=='table' end
function math.Clamp(v,a,b) if v<a then return a end if v>b then return b end return v end
function math.Mid(a,b,t) return a+(b-a)*t end
function math.MidAngle(a,b,t) return a end
function Color(r,g,b,a) return {r=r,g=g,b=b,a=a} end
local function assertTrue(v,m) if not v then error('FAILED: '..m,2) end end
local function assertEq(a,b,m) if a~=b then error('FAILED: '..m..' got '..tostring(a)..' want '..tostring(b),2) end end
PCMod={Msg=function() end, Warning=function() end, Notice=function() end, Cfg={GuiScale=0.75, SightRange=9999}, Gui={}, SDraw={}}
file={Find=function() return {} end, Exists=function() return false end}
function Vector(x,y,z) return {x=x or 0,y=y or 0,z=z or 0} end
function table.Merge(a,b) if b then for k,v in pairs(b) do a[k]=v end end return a end
PCMod.SDraw.GetGuiScale=function() return 0.75 end
surface={SetDrawColor=function() end,DrawLine=function() end,DrawRect=function() end,DrawTexturedRect=function() end,SetTexture=function() end,SetFont=function() end,GetTextSize=function() return 1,1 end,CreateFont=function() end}
draw={SimpleText=function() end}
TEXT_ALIGN_LEFT=0; TEXT_ALIGN_TOP=1; TEXT_ALIGN_CENTER=1
hook={Add=function() end}; concommand={Add=function(name,fn) concommand.handlers[name]=fn end, handlers={}}; usermessage={Hook=function() end}; net={Receive=function() end,Start=function() end,Send=function() end,SendToServer=function() end,WriteTable=function() end}
cvars={}; RunConsoleCommand=function() end
gui={MouseX=function() return 260 end, MouseY=function() return 146.25 end}
ScrW=function() return 1600 end
ScrH=function() return 900 end
input={IsMouseDown=function() return false end}
MOUSE_LEFT=1
function CurTime() return 100 end
dofile('cl2d3d.lua')
include = function() end
dofile('pcmod_cl_gui.lua')
local ent={IsValid=function() return true end,EntIndex=function() return 1 end}
PCMod.Gui.CamLocked=true; PCMod.Gui.CamLockID=1
PCMod.SDraw.UIScale=0.75; PCMod.SDraw.UIOffX=200; PCMod.SDraw.UIOffY=112.5
local x,y=PCMod.SDraw.CalcCursor(ent)
assertEq(x,260/1600,"raw cursor x")
assertEq(y,146.25/900,"raw cursor y")

-- GUI scale applies to program windows and the Start menus, not the desktop.
PCMod.SDraw.WindowScale = 0.5
local dx,dy,dw,dh,ds = PCMod.SDraw.GetDeviceVisualRect({ ProgName="notepad", Type="window_notepad", X=0.1, Y=0.2, W=0.4, H=0.5 }, 1, 1)
assertEq(ds,0.5,"program window scale")
assertEq(dx,0.1,"program window x")
assertEq(dy,0.2,"program window y")
assertEq(dw,0.2,"program window width")
assertEq(dh,0.25,"program window height")

local _,_,ddw,ddh,dds = PCMod.SDraw.GetDeviceVisualRect({ Type="desktop", X=0, Y=0, W=1, H=1 }, 1, 1)
assertEq(dds,1,"desktop stays native")
assertEq(ddw,1,"desktop width")
assertEq(ddh,1,"desktop height")

-- Start menu scales but stays anchored on the taskbar (its bottom edge).
local mx0,my0,mw0,mh0,mds0 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54 }, 1, 1)
assertEq(mds0,0.5,"start menu scale")
assertEq(mw0,0.2,"start menu width")
assertEq(mh0,0.27,"start menu height")
assertTrue(math.abs(my0 - (0.94 - 0.27)) < 1e-9, "start menu bottom anchored")
assertEq(mx0,0,"start menu left")

local ax0,ay0,aw0,ah0,ads0 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_allprogs", X=0.4, Y=0, W=0.4, H=0.94 }, 1, 1)
assertEq(ads0,0.5,"all programs scale")
assertEq(ax0,0.2,"all programs sits next to start menu")
assertTrue(math.abs(ay0 - (0.94 - 0.47)) < 1e-9, "all programs bottom anchored")
assertEq(aw0,0.2,"all programs width")
assertEq(ah0,0.47,"all programs height")

-- Menu entrance expands from the taskbar without ever leaving the display.
-- Final dy = 0.94 - 0.27 = 0.67 at scale 0.5.
PCMod.SDraw.DevMap = { m1 = { MenuAnimStart = 100 } }
local _,sy0,_,sh0 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, DevID="m1" }, 1, 1)
assertTrue(math.abs(sy0 - 0.94) < 1e-9, "menu starts at the taskbar")
assertEq(sh0, 0, "menu has zero height at t=0")
PCMod.SDraw.DevMap.m1.MenuAnimStart = 100 - 0.11 -- half of MenuAnimTime (0.22)
local _,sy1,_,sh1 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, DevID="m1" }, 1, 1)
assertTrue(math.abs(sh1 - (0.27 * 0.75)) < 1e-9, "menu expands with ease-out")
assertTrue(math.abs(sy1 - (0.94 - sh1)) < 1e-9, "opening bottom stays on the taskbar")
assertTrue((sy1 >= 0) && ((sy1 + sh1) <= 1), "opening menu stays inside the display")
PCMod.SDraw.DevMap.m1.MenuAnimStart = 100 - 0.22
local _,sy2 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, DevID="m1" }, 1, 1)
assertTrue(math.abs(sy2 - 0.67) < 1e-9, "menu settled at anchored spot after animation")
local _,sy3 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, DevID="unknown" }, 1, 1)
assertTrue(math.abs(sy3 - 0.67) < 1e-9, "menu without a live instance is not animated")
PCMod.SDraw.DevMap = nil

-- Payload-stamp fallback: a menu seen before its client instance exists (the
-- very first frame after the server adds it) must already animate, so it never
-- flashes at its final position for one frame.
local _,py0 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, MenuAnimStart=100 }, 1, 1)
assertTrue(math.abs(py0 - 0.94) < 1e-9, "payload-stamped menu starts at the taskbar")
local _,py1 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, MenuAnimStart=100 - 0.5 }, 1, 1)
assertTrue(math.abs(py1 - 0.67) < 1e-9, "payload-stamped menu settled after animation")

-- Reopen while a stale instance is still alive (toggle-close window): the
-- fresh payload stamp must win over the instance's old stamp, otherwise the
-- menu flashes at its final position for one frame before animating.
PCMod.SDraw.DevMap = { m1 = { MenuAnimStart = 0 } } -- stale instance from a previous open
local _,ry0 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, DevID="m1", MenuAnimStart=100 }, 1, 1)
assertTrue(math.abs(ry0 - 0.94) < 1e-9, "reopen: fresh payload stamp wins at the taskbar")
local _,ry1 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, DevID="m1" }, 1, 1)
assertTrue(math.abs(ry1 - 0.67) < 1e-9, "instance stamp is the fallback when payload has none (old stamp -> settled at 0.67)")
PCMod.SDraw.DevMap = nil

-- MenuSlideActive: true only while a menu is mid-slide.
assertTrue(PCMod.SDraw.MenuSlideActive({ m = { Type="menu_start", DevID="m", MenuAnimStart=100 } }) == true, "slide active while animating")
assertTrue(PCMod.SDraw.MenuSlideActive({ m = { Type="menu_start", DevID="m", MenuAnimStart=100 - 0.5 } }) == false, "slide over after MenuAnimTime")
assertTrue(PCMod.SDraw.MenuSlideActive({ d = { Type="desktop" } }) == false, "no menu, no slide")
assertTrue(PCMod.SDraw.MenuSlideActive(nil) == false, "nil screenspace, no slide")

-- Exit animation collapses into the taskbar. A completed/stale close has zero
-- height and therefore cannot remain drawn below the physical monitor.
local _,cy0,_,ch0 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, Closing=true, CloseAnimStart=100 }, 1, 1)
assertTrue(math.abs(cy0 - 0.67) < 1e-9, "closing menu at its spot at t=0")
assertTrue(math.abs(ch0 - 0.27) < 1e-9, "closing starts at full height")
local _,cy1,_,ch1 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, Closing=true, CloseAnimStart=100 - 0.11 }, 1, 1)
assertTrue(math.abs(ch1 - (0.27 * 0.25)) < 1e-9, "closing menu collapses with ease-out")
assertTrue(math.abs(cy1 - (0.94 - ch1)) < 1e-9, "closing bottom stays on the taskbar")
local _,cy2,_,ch2 = PCMod.SDraw.GetDeviceVisualRect({ Type="menu_start", X=0, Y=0.4, W=0.4, H=0.54, Closing=true, CloseAnimStart=100 - 0.5 }, 1, 1)
assertTrue(math.abs(cy2 - 0.94) < 1e-9, "completed close collapses into the taskbar")
assertEq(ch2, 0, "completed close has no visible area")
assertTrue(PCMod.SDraw.MenuSlideActive({ m = { Type="menu_start", DevID="m", Closing=true, CloseAnimStart=100 } }) == true, "exit slide active while animating")
assertTrue(PCMod.SDraw.MenuSlideActive({ m = { Type="menu_start", DevID="m", Closing=true, CloseAnimStart=100 - 0.5 } }) == false, "exit slide over after MenuAnimTime")

-- While a menu slides, the desktop is painted first, the menu over it, and
-- then the taskbar strip is repainted on top (TaskbarOnly repaint).
local order = {}
PCMod.SDraw.DevMap = {
    m = { MenuAnimStart = 100, Tick = function() end },
    desk = { Tick = function() end, Int_Paint = function( self ) table.insert( order, "taskbar:" .. tostring( self.TaskbarOnly ) ) end },
}
PCMod.SDraw.DrawDevice = function( device ) table.insert( order, device.DevID ) end
local ss2 = {
    desk = { Type = "desktop", X = 0, Y = 0, W = 1, H = 1, Priority = 1, DevID = "desk" },
    menu = { Type = "menu_start", X = 0, Y = 0.4, W = 0.4, H = 0.54, Priority = 254, DevID = "menu", MenuAnimStart = 100 - 0.11 },
}
PCMod.SDraw.Cursor = { Ent = 1, Frame = 0, X = 0, Y = 0 }
ents = { GetByIndex = function() return {} end }
PCMod.SDraw.DrawSpace( ss2, 0, 0, 1600, 900, 1 )
assertEq(#order, 3, "desktop + menu + taskbar repaint")
assertEq(order[1], "desk", "desktop painted first in the main pass")
assertEq(order[2], "menu", "menu painted over the desktop")
assertEq(order[3], "taskbar:true", "taskbar strip repainted on top while sliding")

-- A fully collapsed menu is skipped completely, including child button text.
local collapsedDraws = 0
PCMod.SDraw.DrawDevice = function() collapsedDraws = collapsedDraws + 1 end
PCMod.SDraw.DrawSpace({ collapsed = { Type="menu_allprogs", X=0.4, Y=0, W=0.4, H=0.94, Priority=255, DevID="collapsed", Closing=true, CloseAnimStart=100-0.5 } }, 0, 0, 1600, 900, 1)
assertEq(collapsedDraws, 0, "completed closing menu has no draw call")
PCMod.SDraw.DrawDevice = function( device ) table.insert( order, device.DevID ) end

-- Minimized programs are absent from hit-testing and the actual draw pass.
local hidden = { Type = "window_x", ProgName = "x", DevID = "hidden", X = 0, Y = 0, W = 1, H = 1, Priority = 1, OpenID = 1 }
PCMod.SDraw.SetMinimized( hidden, 1, true )
assertTrue(PCMod.SDraw.GetTopDeviceAt({ hidden }, 0.5, 0.5, 1, 1, 1) == nil, "minimized window cannot be grabbed")
local minimizedDraws = 0
PCMod.SDraw.DrawDevice = function() minimizedDraws = minimizedDraws + 1 end
PCMod.SDraw.DrawSpace({ hidden }, 0, 0, 1600, 900, 1)
assertEq(minimizedDraws, 0, "minimized window is not drawn")
PCMod.SDraw.SetMinimized( hidden, 1, false )
PCMod.SDraw.DrawSpace({ hidden }, 0, 0, 1600, 900, 1)
assertEq(minimizedDraws, 1, "restored window is drawn again")

-- Stale/oversized windows are clamped into the viewport for draw and clicks.
local edx,edy,edw,edh,eds = PCMod.SDraw.GetDeviceVisualRect({ ProgName="x", Type="window_x", X=0.9, Y=0.9, W=1.5, H=1.5 }, 1, 1)
assertEq(eds,0.5,"clamped window scale")
assertEq(edw,0.75,"clamped window width")
assertEq(edh,0.75,"clamped window height")
assertTrue(math.abs(edx - (1 - 0.75)) < 1e-9, "window x clamped to right edge")
assertTrue(math.abs(edy - (0.94 - 0.75)) < 1e-9, "window y clamped above taskbar")
local odx,ody,odw,odh = PCMod.SDraw.GetDeviceVisualRect({ ProgName="x", Type="window_x", X=0.5, Y=0.5, W=3, H=3 }, 1, 1)
assertEq(odw,1,"oversized window capped to viewport width")
assertEq(odh,0.94,"oversized window capped to taskbar height")
assertEq(odx,0,"oversized window pinned left")
assertEq(ody,0,"oversized window pinned top")
PCMod.SDraw.WindowScale = 1

-- DrawSpace marks only the topmost device under the cursor for element hover.
PCMod.SDraw.CFrame = 0
local painted = {}
PCMod.SDraw.DrawDevice = function( device )
    table.insert( painted, { dev = device.DevID, hover = PCMod.SDraw.Cursor.HoverDevID } )
end
local tick = function() end
ents = { GetByIndex = function() return {} end }
PCMod.SDraw.DevMap = { bg = { Tick = tick }, low = { Tick = tick }, high = { Tick = tick } }
local ss = {
    bg = { Type = "desktop", X = 0, Y = 0, W = 1, H = 1, Priority = 1, DevID = "bg" },
    low = { Type = "window_a", ProgName = "a", X = 0.1, Y = 0.1, W = 0.5, H = 0.5, Priority = 10, DevID = "low" },
    high = { Type = "window_b", ProgName = "b", X = 0.2, Y = 0.2, W = 0.3, H = 0.3, Priority = 20, DevID = "high" },
}
PCMod.SDraw.Cursor = { Ent = 1, Frame = 0 }
PCMod.SDraw.Cursor.X, PCMod.SDraw.Cursor.Y = 0.25 * 1600, 0.25 * 900
PCMod.SDraw.DrawSpace( ss, 0, 0, 1600, 900, 1 )
assertEq(PCMod.SDraw.Cursor.HoverDevID, "high", "hover top window")
-- A lower window is drawn first; it must already know the window above it wins.
for _, p in ipairs( painted ) do
    assertEq(p.hover, "high", "device sees topmost hover at paint time (" .. p.dev .. ")")
end
painted = {}
PCMod.SDraw.Cursor.X, PCMod.SDraw.Cursor.Y = 0.15 * 1600, 0.15 * 900
PCMod.SDraw.DrawSpace( ss, 0, 0, 1600, 900, 1 )
assertEq(PCMod.SDraw.Cursor.HoverDevID, "low", "hover uncovered window")
PCMod.SDraw.Cursor.X, PCMod.SDraw.Cursor.Y = 0.95 * 1600, 0.95 * 900
PCMod.SDraw.DrawSpace( ss, 0, 0, 1600, 900, 1 )
assertEq(PCMod.SDraw.Cursor.HoverDevID, "bg", "hover desktop outside windows")

-- Grab picks the topmost device only.
local order={}
local low={X=0,Y=0,W=1,H=1,Priority=5,DevID='low',WindowDrag=true}
local high={X=0,Y=0,W=1,H=1,Priority=20,DevID='high',WindowDrag=true}
PCMod.SDraw.DevMap={low={TryStartWindowGrab=function(self,mx,my) table.insert(order,'low'); return true end}, high={TryStartWindowGrab=function(self,mx,my) table.insert(order,'high'); return true end}}
gui.MouseX=function() return 300 end; gui.MouseY=function() return 200 end
local down=false
input.IsMouseDown=function() return down end
PCMod.SDraw.LastMouseDown=false
down=true
PCMod.SDraw.UpdateWindowGrab({low=low,high=high},300,200)
assertEq(#order,1,"only one grab starts")
assertEq(order[1],'high',"topmost device grabbed")
down=false
PCMod.SDraw.UpdateWindowGrab({low=low,high=high},300,200)
assertEq(#order,1,"release does not start a grab")

-- A non-draggable window above a draggable one must block the grab, otherwise
-- the hidden title bar of the lower window can be dragged through it.
local block={X=0,Y=0,W=1,H=1,Priority=30,DevID='block',WindowDrag=false}
order={}
down=true
PCMod.SDraw.LastMouseDown=false
PCMod.SDraw.UpdateWindowGrab({low=low,block=block},300,200)
assertEq(#order,0,"covered lower window cannot be grabbed")
down=false
PCMod.SDraw.UpdateWindowGrab({low=low,block=block},300,200)

-- 25%/50% presets are valid; lower values clamp to 25%.
PCMod.Cfg.GuiScale=0.25
assertEq(PCMod.SDraw.GetGuiScale(),0.25,"25% scale")
PCMod.Cfg.GuiScale=0.5
assertEq(PCMod.SDraw.GetGuiScale(),0.5,"50% scale")
PCMod.Cfg.GuiScale=0.1
assertEq(PCMod.SDraw.GetGuiScale(),0.25,"scale floor")

-- Experimental scale is off by default and opt-in. Font preservation is a
-- separate opt-in so enabling geometry does not force the blurry raster font.
PCMod.Cfg.GuiScale = 0.75
PCMod.Cfg.ExperimentalFullscreenScale = false
PCMod.Cfg.KeepFullscreenFont = false
PCMod.SDraw.Fullscreen = true
PCMod.SDraw.WindowScale = 0.5
PCMod.SDraw.SetFullscreenUI( false )
assertEq( PCMod.SDraw.WindowScale, 1, "default behavior resets window scale" )
assertEq( PCMod.Gui.GetFontSize( 20 ), 20, "default behavior keeps the native font" )
PCMod.Cfg.ExperimentalFullscreenScale = true
PCMod.SDraw.Fullscreen = true
PCMod.SDraw.WindowScale = 0.5
PCMod.SDraw.SetFullscreenUI( false )
assertEq( PCMod.SDraw.WindowScale, 0.5, "experimental geometry is preserved" )
assertEq( PCMod.Gui.GetFontSize( 20 ), 20, "geometry experiment keeps the native font" )
PCMod.Cfg.KeepFullscreenFont = true
PCMod.SDraw.Fullscreen = true
PCMod.SDraw.SetFullscreenUI( false )
assertEq( PCMod.Gui.GetFontSize( 20 ), 34, "optional fullscreen font is preserved" )
concommand.handlers.pc_experimental_scale( nil, nil, { "0" } )
assertEq( PCMod.Cfg.ExperimentalFullscreenScale, false, "command disables the experiment" )
assertEq( PCMod.SDraw.WindowScale, 1, "command restores the normal scale" )
concommand.handlers.pc_experimental_scale( nil, nil, { "1" } )
assertEq( PCMod.Cfg.ExperimentalFullscreenScale, true, "command opts into the experiment" )
assertEq( PCMod.Cfg.KeepFullscreenFont, false, "command does not force raster font" )
print("UI SCALE TESTS PASSED")
