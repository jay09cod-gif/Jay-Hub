-- Jay Hub V1.5.1: Studio-only movement prototype; install as a LocalScript in StarterPlayerScripts
local function start()
local RunService=game:GetService('RunService')
if not RunService:IsStudio() then warn('Jay Hub movement test requires Roblox Studio'); return end
local UIS=game:GetService('UserInputService')
local Players = game:GetService('Players')
local pg = Players.LocalPlayer:WaitForChild('PlayerGui', 10)
assert(pg, 'PlayerGui unavailable')
for _,name in ipairs({'JayHubV15','JayHubV14','JayHubV13','JayHubTest'}) do local old=pg:FindFirstChild(name); if old then old:Destroy() end end
local function make(class,parent,props)
 local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
local purple=Color3.fromRGB(120,65,190)
local dark=Color3.fromRGB(24,19,34)
local white=Color3.fromRGB(245,240,255)
local gui=make('ScreenGui',pg,{Name='JayHubV15',ResetOnSpawn=false})
local panel=make('Frame',gui,{Size=UDim2.fromScale(.82,.82),Position=UDim2.fromScale(.09,.09),BackgroundColor3=dark})
make('UICorner',panel)
local function button(parent,label,size,pos)
 local b=make('TextButton',parent,{Text=label,Size=size,Position=pos,BackgroundColor3=purple,TextColor3=white,TextScaled=true,Font=Enum.Font.GothamBold})
 make('UICorner',b); make('UITextSizeConstraint',b,{MaxTextSize=22,MinTextSize=10}); return b
end
local title=make('TextLabel',panel,{Text='JAY HUB V1.5.1 | STUDIO',Size=UDim2.fromScale(.8,.12),BackgroundTransparency=1,TextColor3=white,TextScaled=true,Font=Enum.Font.GothamBold})
make('UITextSizeConstraint',title,{MaxTextSize=24})
local hide=button(panel,'Minimize',UDim2.fromScale(.19,.1),UDim2.fromScale(.8,.01))
local reopen=button(gui,'Jay Hub',UDim2.fromScale(.2,.1),UDim2.fromScale(.4,.04)); reopen.Visible=false
hide.Activated:Connect(function() panel.Visible=false; reopen.Visible=true end)
reopen.Activated:Connect(function() panel.Visible=true; reopen.Visible=false end)
local function scroll(pos,size)
 local s=make('ScrollingFrame',panel,{Position=pos,Size=size,BackgroundTransparency=1,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=6})
 make('UIListLayout',s,{Padding=UDim.new(0,6)}); return s
end
local nav=scroll(UDim2.fromScale(.02,.15),UDim2.fromScale(.29,.82))
local body=scroll(UDim2.fromScale(.33,.15),UDim2.fromScale(.65,.82))
local categories={
 {'Player Mods',{'Speed strength','Jump strength','Infinite jump','Noclip','Reset movement'}},
 {'Farming',{'Collect logs','Sell logs','Offline earnings'}},
 {'Crew',{'Equip best','Upgrade DPS','Upgrade speed','Upgrade capacity','Level up units'}},
 {'Rolling',{'Roll units','Buy rare units','Increase luck','Roll spots'}},
 {'Mutations',{'Frosted','Spore','Candy','Crystal','Molten','Golden','Cosmic','Elder'}},
 {'Base',{'Expand plot','Upgrade tree','Purchase crew spots'}},
 {'Inventory',{'Store units','Sell units','Protect rare units','Search units'}},
 {'Rewards',{'Daily rewards','Timed rewards','Loyalty rewards','Daily spin'}},
 {'Events',{'Golden Harvest'}},
 {'Settings',{'Cash reserve','Protect limited units','Disable purchases'}}}
local state={}; local values={}
local player=Players.LocalPlayer
local humanoid, baseline
local alive=true
local generation=0
local collisions={}
local connections={}
local function restoreCollision()
 for part,original in pairs(collisions) do if part.Parent then part.CanCollide=original end end
 table.clear(collisions)
end
local function apply()
 if not state['Noclip'] then restoreCollision() end
 if not humanoid or not humanoid.Parent or not baseline then return end
 humanoid.WalkSpeed=baseline.speed*(1+(values['Speed strength'] or 0)/100)
 humanoid.JumpPower=baseline.power*(1+(values['Jump strength'] or 0)/100)
 humanoid.JumpHeight=baseline.height*(1+(values['Jump strength'] or 0)/100)
end
local function bindCharacter(character)
 restoreCollision()
 generation+=1
 local ticket=generation
 humanoid=nil; baseline=nil
 local nextHumanoid=character:WaitForChild('Humanoid',10)
 if not alive or ticket~=generation or player.Character~=character then return end
 humanoid=nextHumanoid
 if not humanoid then return end
 baseline={speed=humanoid.WalkSpeed,power=humanoid.JumpPower,height=humanoid.JumpHeight}
 apply()
end
table.insert(connections,player.CharacterAdded:Connect(bindCharacter))
if player.Character then task.spawn(bindCharacter,player.Character) end
table.insert(connections,UIS.JumpRequest:Connect(function()
 if state['Infinite jump'] and humanoid and humanoid.Health>0 then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
table.insert(connections,RunService.Stepped:Connect(function()
 if state['Noclip'] and player.Character then
  for _,part in ipairs(player.Character:GetDescendants()) do
   if part:IsA('BasePart') then
    if collisions[part]==nil then collisions[part]=part.CanCollide end
    part.CanCollide=false
   end
  end
 end
end))
gui.Destroying:Connect(function()
 alive=false; generation+=1
 for _,c in ipairs(connections) do c:Disconnect() end
 state={}; values={}; apply(); restoreCollision()
end)
local function show(cat)
 for _,o in ipairs(body:GetChildren()) do if not o:IsA('UIListLayout') then o:Destroy() end end
 body.CanvasPosition=Vector2.zero
 make('TextLabel',body,{Size=UDim2.new(1,-10,0,36),Text=cat[1]..(cat[1]=='Player Mods' and ' | Studio test' or ' | Preview only'),TextScaled=true,TextColor3=white,BackgroundTransparency=1})
 for _,name in ipairs(cat[2]) do
  if name=='Speed strength' or name=='Jump strength' or name=='Cash reserve' then
   local row=make('Frame',body,{Size=UDim2.new(1,-10,0,65),BackgroundTransparency=1})
   local label=make('TextLabel',row,{Size=UDim2.fromScale(1,.4),TextColor3=white,BackgroundTransparency=1,TextScaled=true})
   local bar=make('TextButton',row,{Position=UDim2.fromScale(.03,.5),Size=UDim2.fromScale(.94,.35),Text='',BackgroundColor3=Color3.fromRGB(65,55,80)})
   local fill=make('Frame',bar,{BackgroundColor3=purple,BorderSizePixel=0})
   local function update(v) values[name]=math.clamp(v,0,100); fill.Size=UDim2.fromScale(values[name]/100,1); label.Text=name..': '..(name=='Cash reserve' and '' or '+')..values[name]..'%'; if name~='Cash reserve' then apply() end end
   update(values[name] or 0)
   bar.InputBegan:Connect(function(i) if (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) and bar.AbsoluteSize.X>0 then update(math.round(100*(i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X)) end end)
  elseif name=='Reset movement' then
   local b=button(body,name,UDim2.new(1,-10,0,44),UDim2.new())
   b.Activated:Connect(function() state['Infinite jump']=false; state['Noclip']=false; values['Speed strength']=0; values['Jump strength']=0; apply(); show(cat) end)
  else
   local b=button(body,'',UDim2.new(1,-10,0,44),UDim2.new())
   local function refresh() b.Text=name..(state[name] and ' : ON' or ' : OFF'); b.BackgroundColor3=state[name] and purple or Color3.fromRGB(65,55,80) end
   refresh(); b.Activated:Connect(function() state[name]=not state[name]; if cat[1]=='Player Mods' then apply() end; refresh() end)
  end
 end
end
for _,cat in ipairs(categories) do local b=button(nav,cat[1],UDim2.new(1,-10,0,42),UDim2.new()); b.Activated:Connect(function() show(cat) end) end
show(categories[1])

return gui
end
local ok, err = pcall(start)
if ok then
 print("Jay Hub V1.5.1: Studio initialization finished")
else
 warn("Jay Hub initialization failed: " .. tostring(err))
end
