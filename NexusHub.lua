-- NexusHub V1.0 | Studio-only visual debugger
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
if not RunService:IsStudio() or not RunService:IsClient() then return end
local player = Players.LocalPlayer
local pg = player:WaitForChild('PlayerGui')
local old = pg:FindFirstChild('NexusHub')
if old then old:Destroy() end
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent
 return o
end
local gui=make('ScreenGui',pg,{Name='NexusHub',ResetOnSpawn=false})
local folder=make('Folder',workspace,{Name='NexusHubVisuals'})
local dark=Color3.fromRGB(20,22,30)
local purple=Color3.fromRGB(100,85,255)
local white=Color3.new(1,1,1)
local main=make('Frame',gui,{Size=UDim2.fromOffset(350,340),Position=UDim2.new(.5,-175,.5,-170),BackgroundColor3=dark,BorderSizePixel=0})
make('UICorner',main,{CornerRadius=UDim.new(0,12)})
make('UIStroke',main,{Color=purple,Thickness=1.5})
local connections={}
local function connect(signal,fn) local c=signal:Connect(fn); table.insert(connections,c); return c end
local function button(parent,text,x,y,w,h,fn)
 local b=make('TextButton',parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=Color3.fromRGB(42,44,59),TextColor3=white,Font=Enum.Font.GothamBold,TextSize=13,BorderSizePixel=0})
 make('UICorner',b,{CornerRadius=UDim.new(0,7)})
 if fn then connect(b.Activated,fn) end
 return b
end
local title=make('TextLabel',main,{Text='NEXUS HUB  |  V1.0',Size=UDim2.fromOffset(240,42),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,TextColor3=white,Font=Enum.Font.GothamBold,TextSize=17,TextXAlignment=Enum.TextXAlignment.Left,Active=true})
local body=make('Frame',main,{Position=UDim2.fromOffset(0,44),Size=UDim2.fromOffset(350,296),BackgroundTransparency=1})
local mini=false
button(main,'-',265,8,34,28,function() mini=not mini; body.Visible=not mini; main.Size=UDim2.fromOffset(350,mini and 44 or 340) end)
button(main,'X',305,8,34,28,function() gui:Destroy() end)
local pages={}
for i,name in ipairs({'Hitbox','Reach','Cone'}) do
 local page=make('Frame',body,{Position=UDim2.fromOffset(0,42),Size=UDim2.fromOffset(350,250),BackgroundTransparency=1,Visible=i==1})
 pages[name]=page
 button(body,name,10+(i-1)*112,0,106,34,function() for n,p in pairs(pages) do p.Visible=n==name end end)
end
local function toggle(page,y,name,default)
 local state=default; local b
 local function refresh() b.Text=name..': '..(state and 'ON' or 'OFF'); b.BackgroundColor3=state and Color3.fromRGB(35,130,85) or Color3.fromRGB(42,44,59) end
 b=button(page,'',15,y,320,36,function() state=not state; refresh() end); refresh()
 return function() return state end,function(v) state=v; refresh() end
end
local function number(page,y,name,default,min,max,step,suffix)
 local value=default; local label
 local function refresh() label.Text=name..': '..string.format('%g',value)..suffix end
 local function change(d) value=math.clamp(value+d,min,max); refresh() end
 button(page,'-',15,y,45,36,function() change(-step) end)
 label=button(page,'',65,y,220,36); label.Active=false
 button(page,'+',290,y,45,36,function() change(step) end); refresh()
 return function() return value end,function(v) value=v; refresh() end
end
local hit,setHit=toggle(pages.Hitbox,5,'Hitbox visualizer',true)
local size,setSize=number(pages.Hitbox,48,'Size',10,2,30,1,' studs')
local trans,setTrans=number(pages.Hitbox,91,'Transparency',65,0,100,5,'%')
local team,setTeam=toggle(pages.Hitbox,134,'Team check',false)
button(pages.Hitbox,'RESET',15,180,320,36,function() setHit(true);setSize(10);setTrans(65);setTeam(false) end)
local reachOn,setReachOn=toggle(pages.Reach,5,'Reach visualizer',false)
local reach,setReach=number(pages.Reach,48,'Distance',3.5,1,15,.5,' studs')
local sphere=true; local shape
shape=button(pages.Reach,'Shape: Sphere',15,91,320,36,function() sphere=not sphere; shape.Text=sphere and 'Shape: Sphere' or 'Shape: Line' end)
button(pages.Reach,'RESET',15,180,320,36,function() setReachOn(false);setReach(3.5);sphere=true;shape.Text='Shape: Sphere' end)
local coneOn,setConeOn=toggle(pages.Cone,5,'Cone visualizer',true)
local range,setRange=number(pages.Cone,48,'Range',4,1,15,.5,' studs')
local angle,setAngle=number(pages.Cone,91,'Angle',60,10,180,5,' degrees')
button(pages.Cone,'RESET',15,180,320,36,function() setConeOn(true);setRange(4);setAngle(60) end)
-- Only adornments on explicitly designated test targets, never actual collision changes.
local CollectionService=game:GetService('CollectionService')
local boxes={}
local function visualPart(color)
 return make('Part',folder,{Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Material=Enum.Material.Neon,Color=color,Transparency=1,Size=Vector3.one})
end
local reachPart=visualPart(Color3.fromRGB(65,130,255))
local lines={}
for i=1,32 do lines[i]=visualPart(Color3.fromRGB(0,255,100)) end
local function drawLine(p,a,b)
 local length=(b-a).Magnitude
 if length<.001 then p.Transparency=1;return end
 p.Size=Vector3.new(.08,.08,length);p.CFrame=CFrame.lookAt((a+b)/2,b);p.Transparency=.65
end
local function refreshBoxes()
 local seen={}
 if hit() then
  for _,target in ipairs(CollectionService:GetTagged('NexusDebugTarget')) do
   local root=target:IsA('BasePart') and target or target:IsA('Model') and target:FindFirstChild('HumanoidRootPart')
   local model=root and root:FindFirstAncestorOfClass('Model')
   local owner=model and Players:GetPlayerFromCharacter(model)
   if root and root:IsA('BasePart') and root:IsDescendantOf(workspace) and owner~=player and not (team() and owner and player.Team and owner.Team==player.Team) then
    seen[root]=true
    local box=boxes[root]
    if not box then box=make('BoxHandleAdornment',folder,{Adornee=root,AlwaysOnTop=false,Color3=Color3.fromRGB(255,60,60)});boxes[root]=box end
    box.Size=Vector3.new(size(),size(),size());box.Transparency=trans()/100
   end
  end
 end
 for root,box in pairs(boxes) do if not seen[root] then box:Destroy();boxes[root]=nil end end
end
local elapsed=1
connect(RunService.RenderStepped,function(dt)
 elapsed+=dt
 if elapsed>=.2 then elapsed=0;refreshBoxes() end
 local character=player.Character
 local root=character and character:FindFirstChild('HumanoidRootPart')
 local tool=character and character:FindFirstChildOfClass('Tool')
 local handle=tool and tool:FindFirstChild('Handle')
 reachPart.Transparency=1
 if reachOn() and handle and handle:IsA('BasePart') then
  local r=reach()
  reachPart.Shape=sphere and Enum.PartType.Ball or Enum.PartType.Block
  reachPart.Size=sphere and Vector3.new(2*r,2*r,2*r) or Vector3.new(1,.8,r)
  reachPart.CFrame=sphere and handle.CFrame or handle.CFrame*CFrame.new(0,0,-r/2)
  reachPart.Transparency=.75
 end
 if not root or not coneOn() then for _,p in ipairs(lines) do p.Transparency=1 end;return end
 local origin=root.CFrame*CFrame.new(0,-2.5,0)
 local half=math.rad(angle()/2)
 local function point(a) return origin:PointToWorldSpace(Vector3.new(math.sin(a)*range(),0,-math.cos(a)*range())) end
 drawLine(lines[1],origin.Position,point(-half));drawLine(lines[2],origin.Position,point(half))
 for i=1,30 do drawLine(lines[i+2],point(-half+2*half*(i-1)/30),point(-half+2*half*i/30)) end
end)
local dragging,startMouse,startPos=false,nil,nil
connect(title.InputBegan,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true;startMouse=input.Position;startPos=main.Position end end)
connect(UIS.InputChanged,function(input) if dragging and input.UserInputType==Enum.UserInputType.MouseMovement then local d=input.Position-startMouse;main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
connect(UIS.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
connect(UIS.InputBegan,function(input,processed) if not processed and not UIS:GetFocusedTextBox() and input.KeyCode==Enum.KeyCode.L then gui.Enabled=not gui.Enabled;dragging=false end end)
gui.Destroying:Connect(function() for _,c in ipairs(connections) do c:Disconnect() end;folder:Destroy() end)
print('[NexusHub] Studio visual debugger loaded')
