local S=game:GetService("ReplicatedStorage")
local user=game.Players.LocalPlayer
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local gui=game:GetService("GuiService")
local R=require(S:WaitForChild("Rules"))
local A=require(S:WaitForChild("Art"))
local Motion=require(S:WaitForChild("Motion"))
Motion.start()
local D=require(S:WaitForChild("Director"))
local audio=require(S.Audio)
local U=require(S:WaitForChild("UI"))
local remote=S:WaitForChild("Toss")
local world=workspace:WaitForChild("HatThrowWorld")
require(S.Skin).course(world)
local cam=workspace.CurrentCamera
local V,F,B=Vector3.new,CFrame.new,CFrame.Angles
local function now() return workspace:GetServerTimeNow() end
local function send(...) remote:FireServer(...) end
local d,plot,plotX,z,lane,character,root
local mode,started="Explore",0
local arrivals={}
local nextBird,nextStep,nextBell=0,0,0
local director,token,focus,zoom,menu,page,action,record,last,preview,quick,swap,confirm
local boost,phase=0,0
local moving,hidden,markers,labels={},{},{},{}
local localWorld=A.model(workspace,"LocalAnimals")
local highlight=Instance.new("Highlight",localWorld)
highlight.OutlineColor=Color3.new(1,1,1) highlight.FillColor=A.color(0xFFFF65)
highlight.DepthMode=Enum.HighlightDepthMode.Occluded highlight.Enabled=false
local function touch() return input.PreferredInput==Enum.PreferredInput.Touch end
local function pad() return input.PreferredInput==Enum.PreferredInput.Gamepad end
local function notice(msg,seconds)
 U.notify(msg,seconds or 2.5)
end
local faded={}
local function clearTrainingView()
 for part,value in pairs(faded) do
  if part.Parent then part.LocalTransparencyModifier=value end
 end
 table.clear(faded)
end
local function change(m)
 if mode=="Train" and m~="Train" then clearTrainingView() end
 mode=m started=now() U.gui:SetAttribute("Mode",m)
 U.hud.Visible=m=="Explore"
 U.picker.Visible=m=="Aim" U.training.Visible=m=="Train"
 U.bars.Visible=m=="Entry" U.cinema.Visible=m=="Throw"
 highlight.Enabled=false
 U.panel.Visible=m=="Menu"
 if m~="Menu" then gui.SelectedObject=nil end
 for _,p in markers do p.Transparency=1 end
end
local tour,shopTime
local function cleanup()
 tour=nil shopTime=nil
 if director then director:close() director=nil end
 for b in labels do if b.Parent then b.Enabled=true end end
 table.clear(labels)
 if not preview and (mode=="Throw") then send("Done") end
 record=nil preview=nil menu=nil focus=nil
 change("Explore")

end
local function cinema(v,test)
 if test then menu=nil end
 if not director then director=D.new(character,d.settings) end
 record=v preview=test
 quick=not test and d.settings.Quick and not v.first and not v.special
 for _,b in world:GetDescendants() do
  if b:IsA("BillboardGui") and b.Enabled then labels[b]=true b.Enabled=false end
 end
 U.skip.Visible=true
 U.resetCatch()
 U.clearNotices()
 change("Throw")
end
-- Map footage seconds to the shared pose/effects clock. The second showcase shot starts in flight.
local fullKeys={{0,0},{2.04,2.34},{4.52,3.56},{5.49,4.12},{6.55,4.32},{9.22,6.32},{11.32,7.64},{14.5,10}}
local secondKeys={{0,2.52},{3.48,3.56},{3.9,4.12},{4.14,4.32},{7.02,6.32},{9.42,7.64},{13,10}}
local shortKeys={{0,0},{.45,2.34},{1.08,3.56},{1.25,4.12},{1.75,6.32},{2.03,7.64},{3,10}}
local function filmTime(elapsed)
 local keys=quick and shortKeys or tour==2 and secondKeys or fullKeys
 for i=2,#keys do
  local a,b=keys[i-1],keys[i]
  if elapsed<=b[1] then return a[2]+(b[2]-a[2])*(elapsed-a[1])/(b[1]-a[1]) end
 end
 return 10
end
local function showcase(stage)
 tour=stage
 local v=R.reward(stage==1 and 6 or 12,stage==1 and 1 or 5,false,{6,6,stage==1 and 2 or 3})
 v.demo=true v.z=stage==1 and 177 or 305 v.x=0
 cinema(v,true)
end
local options={}
local function option(text,fn) table.insert(options,{text,fn}) end
local filters={"All","Pen","Storage","Locked"}
local filter,rank,query=1,false,""
local function show(name,i)
 if menu~=name then
  filter,rank,query=1,false,""
  U.search.Text=""
 end
 menu=name page=i or 1 options={}
 local entries
 local title,text,obj=name,"",nil
 local function wrap(n) page=(page-1)%math.max(1,n)+1 end
 
 if name=="Hats" then
  wrap(#R.hats)
  local h=R.hats[page]
  obj=nil
  title="HAT SHOP   •   "..h[3]
  text=h[1].."\n"..h[3].."\n"..(d.owned[page] and "Owned" or "$"..h[2])
  option(d.h==page and "Equipped" or d.owned[page] and "Equip" or "Buy",function() send("Hat",page) end)
  option(page==1 and "Starspin!" or "Preview",function()
   local v=R.reward(({1,2,8,6,12,16,17,18})[page],page,false,page==1 and {6,4,2} or {R.multipliers[page+1],4,3})
   v.x=math.clamp(root.Position.X,-27,27) v.z=47 v.demo=true
   cinema(v,true)
  end)
  option("Showcase",function() showcase(1) end)
 elseif name=="Index" then
  wrap(#R.species)
  local species=R.species[page]
  obj=A.animal(nil,page,1)
  title="INDEX   "..page.." / "..#R.species
  local function found(map,rows)
   local t={}
   for _,r in ipairs(rows) do if map[r[1]] then table.insert(t,r[1]) end end
   return #t==0 and "—" or table.concat(t,", ")
  end
  text=species.." • $"..R.base[page].."/s\n"..R.zone(page)[1].."\n"..(d.index[species] and "Discovered" or "Unseen").."\nSizes • "..found(d.sizes,R.sizes).."\nFinishes • "..found(d.finishes,R.finishes)
  option("Daily",function() show("Daily") end)
 elseif name=="Daily" then
  text="Place all 3 Daisy Downs animals today for pink stitches!\n"
  for j=1,3 do text..="\n"..R.species[j]..(d.daily.seen[tostring(j)] and " ✓" or "  —") end
  if d.stitch then text..="\nPink stitches unlocked!" end
  option("Index",function() show("Index") end)
 elseif name=="Settings" then
  wrap(2)
  if page==1 then
   text="Audio & motion\nReduced motion keeps the camera steady.\nQuick plays routine throws in 3 seconds."
   for _,k in ipairs({"Music","SFX","Reduced","Quick"}) do
    option(k.." "..(d.settings[k] and "ON" or "OFF"),function() send("Setting",k) end)
   end
  else
   local odds={}
   for i,m in ipairs(R.multipliers) do odds[i]="×"..m.." ("..R.luck[i].."%)" end
   text="Base luck  •  "..table.concat(odds,"   ").."\nPerfect throws move up one tier, capped at ×20.\nSize weights  •  70 / 18 / 8 / 3 / 0.9 / 0.1\nPlain / Gold / Rainbow  •  96 / 3.8 / 0.2\nLuck multiplies all weights except Normal and Plain."
   option("Low FX "..(d.settings.Low and "ON" or "OFF"),function() send("Setting","Low") end)
   if last then option("Replay",function() cinema(last,true) end) end
  end
 elseif name=="Dummy" or name=="Slots" then
  local gym=name=="Dummy"
  local tier=gym and d.gym or d.slots
  local n=R.training[tier+1]
  title=gym and "TRAINING" or "PEN UPGRADE"
  text=gym and n and (n[1].." • +"..n[3].." Range / hit\n$"..n[2]) or not gym and (tier.." → "..(tier+2).." slots\n$"..R.price(tier)) or "MAX"
  option("Buy",function() send(name,tier) end)
 else
  local all={} entries=all
  if d.carry then table.insert(all,{d.carry,"Carried"}) end
  for _,v in d.pens do table.insert(all,{v,"Pen"}) end
  for _,v in d.bag do table.insert(all,{v,"Storage"}) end
  if swap then filter,rank,query=2,false,"" U.search.Text="" end
  for j=#all,1,-1 do
   local v,loc=unpack(all[j])
   local match=filter==1 or loc==filters[filter] or filter==4 and v.locked
   local key=v.name.." "..R.sizes[v.k][1].." "..R.finishes[v.m][1]
   if not match or not string.find(string.lower(key),query,1,true) then table.remove(all,j) end
  end
  if rank then
   table.sort(all,function(a,b)
    if a[1].income==b[1].income then return tostring(a[1].id)<tostring(b[1].id) end
    return a[1].income>b[1].income
   end)
  end
  U.filters(filters[filter],rank,swap~=nil,query~="")
  wrap(#all)
  title=swap and "Choose a pen animal" or (name=="Sell" and "Sell Animals" or "My Animals").."   "..#d.pens.."/"..d.slots
  text="No animals yet"
  if all[page] then
   local v,loc=unpack(all[page])
   obj=nil
   text=loc.." • "..R.title(v).."\n"..R.hats[v.h][1].." • $"..v.income.."/s"..(v.locked and "\nLOCKED" or "")
   if name=="Sell" then
    text..="\nSell for $"..(v.income*30).."\nLose $"..(loc=="Pen" and v.income or 0).."/s"
    if not v.locked then
     option(confirm==v.id and "Confirm sale" or "Sell "..R.money(v.income*30),function()
      if confirm==v.id then send("Sell",v.id,v.income*30) confirm=nil
      else confirm=v.id show(name,page) end
     end)
     if confirm==v.id then text..=(v.k>=4 or v.m>1) and "\nRare sale!" or "\nAre you sure?" end
    end
   else
    option(v.locked and "Unlock" or "Lock",function() send("Lock",v.id,not v.locked) end)
    if loc~="Storage" then option("Store",function() send("Store",v.id) end) end
    if loc~="Pen" then
     option(#d.pens>=d.slots and "Swap" or "Place",function()
      if #d.pens>=d.slots then swap=v.id show("Pen",1) else send("Place",v.id) end
     end)
    elseif swap then option("Swap here",function() send("Place",swap,v.id) swap=nil end) end
   end
  end
 end
 local items={}
 for _,o in ipairs(options) do table.insert(items,o[1]) end
 U.reduced=d.settings.Reduced
 U.catalog(name=="Hats" and page or nil,d)
 U.menu(title,text,obj,items,name,d) U.list(entries,page,d,name=="Sell") change("Menu")
 if pad() then gui.SelectedObject=U.panel.Panel.Close end
end
local function targetAt(a,t)
 local x,distance=R.position(a,t)
 return V(x,-9,-distance),R.required(a,x,distance,lane)
end
local function available(a,t)
 return (hidden[a.id] or 0)<t and ((d.catches==0 and a.owner==plot) or (d.catches>0 and not a.owner))
end
local pan,renderAt=0,0
local function pick(point)
 local best,near,depth=nil,math.huge,math.huge
 for id,m in moving do
  local a=R.targets[id]
  if available(a,now()) then
   local pos,on=cam:WorldToScreenPoint(m.Head.Position)
   local dist=(point-Vector2.new(pos.X,pos.Y)).Magnitude
   local radius=math.clamp(1.85*cam.ViewportSize.Y/math.max(1,pos.Z),touch() and 22 or 12,84)
   if on and dist<radius and (dist<near or dist==near and pos.Z<depth) then best=id near=dist depth=pos.Z end
  end
 end
 return best
end
local function cycleFocus(delta)
 local list={}
 for _,a in R.targets do
  if available(a,now()) then
   local _,r=targetAt(a,now())
   if r<=d.range then table.insert(list,a.id) end
  end
 end
 if #list==0 then return end
 focus=list[((table.find(list,focus) or 0)+delta-1)%#list+1]
 zoom=math.max(0,R.targets[focus].d-20)
 pan=math.clamp(targetAt(R.targets[focus],now()).X,-42,42)
 renderAt=0
end
local function throw()
 if mode~="Aim" or not focus then return end
 local a=R.targets[focus]
 if not moving[focus] or not available(a,now()) then focus=nil return end
 local _,visible=cam:WorldToViewportPoint(moving[focus].Head.Position)
 if not visible then focus=nil return end
 local _,r=targetAt(a,now())
 if r>d.range then notice("Needs Range "..r) return end
 change("Committed") send("Throw",focus,token)
end
U.search.FocusLost:Connect(function()
 if (menu=="Pen" or menu=="Sell") and not swap then
  if query==string.lower(U.search.Text) then return end
  query=string.lower(U.search.Text)
  confirm=nil
  show(menu,1)
 end
end)
function U.action(name)
 if name=="Filter" or name=="Sort" then
  if not swap and (menu=="Pen" or menu=="Sell") then
   if name=="Filter" then filter=filter%#filters+1 else rank=not rank end
   confirm=nil show(menu,1)
  end
  return
 end
 shopTime=nil
 if name:match("^Row") and menu then confirm=nil show(menu,tonumber(name:sub(4))) return end
 if name:match("^Pick") and menu=="Hats" then show("Hats",U.pick(tonumber(name:sub(-1)))) return end
 if name=="Skip" and (mode=="Throw") then
  cleanup()
 elseif name=="Back" or name=="Stop" then send("Stop") cleanup()
 elseif name=="Boost" then send("Boost")
 elseif name=="Throw" then throw()
 elseif name=="Interact" and action then action()
 elseif name=="Close" then swap=nil confirm=nil cleanup()
 elseif name=="Previous" or name=="Next" then confirm=nil show(menu,page+(name=="Next" and 1 or -1))
 elseif name:find("Option") then local o=options[tonumber(name:sub(-1))] if o then o[2]() end
 elseif mode=="Explore" then show(name) end
end
local function zoomBy(amount) zoom=math.clamp(zoom+amount,0,R.lastDepth-15) end
local lastStick=0
input.InputChanged:Connect(function(io,processed)
 if mode~="Aim" or processed then return end
 if io.UserInputType==Enum.UserInputType.MouseWheel then zoomBy(io.Position.Z*6)
 elseif io.KeyCode==Enum.KeyCode.Thumbstick1 and io.Position.Magnitude>.6 and now()>lastStick then
  lastStick=now()+.25 cycleFocus(io.Position.X+io.Position.Y>0 and 1 or -1)
 end
end)
input.TouchSwipe:Connect(function(dir)
 if mode=="Aim" and (dir.Name=="Left" or dir.Name=="Right") then
  pan=math.clamp(pan+(dir.Name=="Left" and 15 or -15),-42,42)
 end
 if menu=="Hats" and (dir.Name=="Left" or dir.Name=="Right") then U.action(dir.Name=="Left" and "Next" or "Previous") end
end)
local pinch=0
input.TouchPinch:Connect(function(_,s,_,state)
 if mode=="Aim" then
  if state==Enum.UserInputState.Begin then pinch=1 end
  zoomBy((s-pinch)*30) pinch=s
 end
end)
input.TouchTap:Connect(function(points,used)
 if not used and mode=="Aim" and #points==1 then focus=pick(points[1]) end
end)
input.InputBegan:Connect(function(io,used)
 local k=io.KeyCode.Name
 if k=="ButtonB" or k=="Q" then
  if mode=="Menu" then U.action("Close")
  elseif mode=="Aim" or mode=="Train" or mode=="Entry" then U.action("Back")
  elseif mode=="Throw" then U.action("Skip") end
  return
 end
 if used and k~="ButtonA" then return end
 if mode=="Explore" then
  if k=="E" or k=="ButtonX" then U.action("Interact")
  elseif k=="ButtonY" then show("Pen")
  elseif k=="DPadUp" then show("Settings")
  elseif k=="DPadLeft" then show("Hats")
  elseif k=="DPadRight" then show("Index") end
 elseif mode=="Train" and (k=="ButtonA" or io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch) then send("Boost")
 elseif mode=="Aim" then
  if k=="ButtonA" or k=="Return" then throw()
  elseif k=="DPadLeft" or k=="DPadDown" then cycleFocus(-1)
  elseif k=="DPadRight" or k=="DPadUp" then cycleFocus(1)
  elseif k=="ButtonR2" or k=="ButtonL2" then zoomBy(k=="ButtonR2" and 14 or -14)
  elseif io.UserInputType==Enum.UserInputType.MouseButton1 then
   focus=pick(Vector2.new(io.Position.X,io.Position.Y))
  end
 end
end)
local function flight(uid,pet)
 local player=game.Players:GetPlayerByUserId(uid)
 local head=player and player.Character and player.Character:FindFirstChild("Head")
 if not head then return end
 Motion.spectate(player.Character)
 local hat=A.hat(localWorld,pet.h,1,pet.stitch)
 local start=head.Position+V(0,.5,0)
 local dest=V(pet.x,-9,-pet.z)
 local model=A.animal(localWorld,pet.s,R.sizes[pet.k][3])
 model:PivotTo(F(dest))
 if pet.m>1 then A.finish(model,pet.m) end
 local at=now()
 repeat
  local u=math.min(1,(now()-at)/1.5)
  hat:PivotTo(F(start:Lerp(model.Head.HatSocket.WorldPosition,u)+V(0,8*math.sin(u*math.pi),0))*B(0,math.pi*6*u,0))
  task.wait()
 until u>=1
 task.wait(.7) hat:Destroy() model:Destroy()
end
remote.OnClientEvent:Connect(function(event,data,i,extra)
 if event=="Flight" then
  hidden[i]=extra.untilTime
  if data~=user.UserId then task.spawn(flight,data,extra.pet) end
  return
 end
 Motion.reduced=data.settings.Reduced
 d=data plot=i lane=R.lane(i) plotX,z=R.plot(i)
 character=user.Character root=character and character:FindFirstChild("HumanoidRootPart")
 if event=="Reset" then cleanup()
 elseif event=="State" and extra then notice(extra,5)
 elseif event=="Notice" then notice(extra)
 elseif event=="Aim" and root then
  if director then cleanup() end
  menu=nil
  token=extra zoom=0 pan=lane focus=d.catches==0 and plot or nil
  director=D.new(character,d.settings)
  change(d.settings.Reduced and "Aim" or "Entry") audio.play("Grip")
 elseif event=="Retry" then change("Aim") focus=nil notice(extra)
 elseif event=="Catch" and root then last=extra cinema(extra,false)
 elseif event=="Train" and root then
  if director then cleanup() end
  menu=nil
  director=D.new(character,d.settings)
  phase=0 boost=0 change("Train")
 elseif event=="Boost" then boost=extra
 elseif event=="Hit" and mode=="Train" then
  phase=.45
  notice(extra and extra.." UNLOCKED!" or "+"..R.training[d.gym][3].." RANGE",extra and 2 or .38)
  director:burst(V(plotX,4,z-8),0xFFE3A6,8) director:ring(V(plotX,4,z-8),0xFFF5BF,2.6) audio.play("Tok",.96+math.random()*.09)
 elseif event=="Placed" or event=="Bought" then
  if event=="Placed" and #d.pens>0 then arrivals[d.pens[#d.pens].id]=now() end
  cleanup() Motion.cheer(character) audio.play("Ping") if extra then notice(extra,3.5) end
 elseif event=="Managed" and menu then show(menu,page) end
end)
user.CharacterRemoving:Connect(function() send("Stop") cleanup() root=nil end)
send("Ready")
local function marker(i)
 if not markers[i] then markers[i]=A.block(localWorld,V(1,.12,.42),V(),0xFFFDE5,false,true) end
 return markers[i]
end
local function guide(goal,t)
 local screen,on=cam:WorldToViewportPoint(goal+V(0,4,0))
 local size=cam.ViewportSize
 local x,y=screen.X/size.X,screen.Y/size.Y
 if screen.Z<0 then x=1-x y=.84 end
 U.arrow.Position=UDim2.fromScale(math.clamp(x,.08,.875),math.clamp(y,.23,.73)+.016*math.sin(t*6))
 U.arrow.Rotation=on and 0 or x<.5 and 90 or -90
 local a=V(root.Position.X,.13,root.Position.Z)
 local b=V(goal.X,.13,goal.Z)
 for j=1,8 do
  local u=(j-1+t*1.5%1)/8
  for n=-1,1,2 do
   local p=marker(2*j+(n-1)/2)
   p.Transparency=math.min(.95,u*.84)
   if (a-b).Magnitude>.3 then p.CFrame=CFrame.lookAt(a:Lerp(b,u),b)*F(n*.53,0,.15)*B(0,-n*.54,0) end
  end
 end
end
local function explore(t)
 local pos=root.Position
 local function near(x,y,r) return (pos-V(x,3,y)).Magnitude<r end
 if t>nextBird then nextBird=t+11 audio.play("Bird",1,"Ambience") end
 if root.AssemblyLinearVelocity.Magnitude>5 and t>nextStep then nextStep=t+.36 audio.play("Step",.9+math.random()*.15,"Ambience") end
 if near(-47,5,10) and t>nextBell then nextBell=t+20 audio.play("Bell",1,"Ambience") end
 local goal=R.step(d)
 U.cash.Text=R.money(d.cash).."\n+"..R.money(R.rate(d)).."/s"
 U.range.Text="RANGE "..d.range
 local nextZone=R.nextZone(d.range)
 local discovered=0
 for _,species in ipairs(R.species) do if d.index[species] then discovered+=1 end end
 U.collection.Text=discovered.." / "..#R.species
 U.goal.Text=goal~="" and goal or nextZone and string.upper(nextZone[1]).."   •   "..d.range.." / "..nextZone[2] or "SUNSET ISLES   •   UNLOCKED"
 U.progress.Size=UDim2.fromScale(math.clamp(d.catches<2 and (d.carry and .75 or d.catches==0 and .15 or .5) or nextZone and d.range/nextZone[2] or 1,0,1),1)
 local target=V(lane,0,2)
 if d.carry then target=V(plotX,0,z)
 elseif d.catches>0 and d.gym==0 then target=V(plotX,0,z-8)
 elseif d.catches>0 and d.range<9 then target=V(plotX-8,0,z-8) end
 U.arrow.Visible=goal~=""
 if goal~="" then guide(target,t) else for _,p in markers do p.Transparency=1 end end
 local line=pos.Z<=4.3 and pos.Z>0 and math.abs(pos.X)<22


 local ring=near(plotX-8,z-8,3.2)


 action=nil
 local function prompt(text,fn)
  U.prompt.Text=(touch() and "" or pad() and "X • " or "E • ")..text action=fn
 end
 if near(plotX,z,6.2) then
  if d.carry and #d.pens<d.slots then prompt("PLACE",function() send("Place",d.carry.id) end)
  else prompt("MANAGE PEN",function() show("Pen") end) end
 elseif near(plotX,z-8,6.7) and d.gym<4 and not d.carry then
  local n=R.training[d.gym+1]
  prompt(n[1].." • "..R.money(n[2]),function() show("Dummy") end)
 elseif ring and d.gym>0 and not d.carry then prompt("TRAIN",function() send("Train") end)
 elseif near(plotX+9,z-5,6) and d.slots<R.limit then prompt("ADD SLOTS",function() show("Slots") end)
 elseif near(-47,5,12) then prompt("HAT SHOP",function() show("Hats") end)
 elseif near(47,5,12) then prompt("SELL",function() show("Sell") end)
 elseif near(23,122,12) then prompt("INDEX",function() show("Index") end)
 elseif near(46,122,12) then prompt("DAILY",function() show("Daily") end)
 elseif line and not d.carry then prompt("AIM",function() send("Aim") end) end
 U.prompt.Visible=action~=nil
end
local function aim(t,dt)
 Motion.pose(character,"Aim",t,d.settings.Reduced)
 if input:IsKeyDown(Enum.KeyCode.W) then zoomBy(dt*42) elseif input:IsKeyDown(Enum.KeyCode.S) then zoomBy(-dt*42) end
 local narrow=math.max(1,cam.ViewportSize.Y/cam.ViewportSize.X)
 local horizontal=(input:IsKeyDown(Enum.KeyCode.D) and 1 or 0)-(input:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
 pan=math.clamp(pan+horizontal*dt*32,-42,42)
 local height=.65+4*(narrow-1)
 director:look(V(pan,height,-.65-zoom),V(pan,-10.8,-34-zoom),math.min(86,62+23*(narrow-1)))
 U.hand(d.h)
 local boundary,onScreen=cam:WorldToViewportPoint(V(lane-math.min(12,R.range(d.range)*.42),-8.5,-R.range(d.range)*.91))
 U.edge.Visible=onScreen and boundary.Y>cam.ViewportSize.Y*.31
 U.edge.Position=UDim2.fromOffset(boundary.X-U.gui.AbsolutePosition.X,boundary.Y-U.gui.AbsolutePosition.Y)
 U.aim.Text=focus and ("TARGET  •  "..string.upper(R.species[R.targets[focus].s])) or "AIM AT AN ANIMAL"
 local nextZ=R.nextZone(d.range)
 U.limit.Text=R.range(d.range).." STUDS"..(nextZ and "  •  NEXT "..string.upper(nextZ[1]).." AT "..nextZ[2].." RANGE" or "")
 U.hint.Text=touch() and "Tap to pick • Swipe to pan • Pinch to zoom" or pad() and "D-pad • Select    LT / RT • Zoom" or "WASD to aim • Click to pick"
 U.back.Text=touch() and "Back" or pad() and "B • Back" or "Q • Back"
 U.confirm.Text=pad() and "A • Throw" or touch() and "THROW" or "THROW  [ENTER]"
 U.confirm.Visible=false
 local id=focus
 highlight.Enabled=false U.focus.Visible=false
 if id and moving[id] and available(R.targets[id],t) and select(2,cam:WorldToViewportPoint(moving[id].Head.Position)) then
  local a=R.targets[id]
  local pos,r=targetAt(a,t)
  local screen,on=cam:WorldToViewportPoint(pos+V(0,5,0))
  local lock=r>d.range
  U.confirm.Visible=not lock
  highlight.Enabled=true highlight.Adornee=moving[id]
  highlight.OutlineColor=A.color(lock and 0xFFD238 or 0xFFFFFF)
  highlight.FillTransparency=.75+.18*math.sin(t*6)
  U.focus.Visible=on
  U.focus.Position=UDim2.fromOffset(math.clamp(screen.X-U.gui.AbsolutePosition.X,U.gui.AbsoluteSize.X*.17,U.gui.AbsoluteSize.X*.83),math.max(U.gui.AbsoluteSize.Y*.26,screen.Y-U.gui.AbsolutePosition.Y-20))
  U.focus.Text=(lock and "RANGE "..r.." NEEDED" or d.catches==0 and "FIRST CATCH" or R.money(R.base[a.s]).."/s BASE").." ▼"
 else focus=nil end
 U.timing(t,U.confirm.Visible and d.catches>0,d.settings.Reduced)
 for j=1,16 do
  local p=marker(j+49)
  if U.focus.Visible then
   local angle=j*math.pi/8+(d.settings.Reduced and 0 or t*.95)
   local center=moving[id]:GetPivot().Position
   p.CFrame=F(center.X,-8.84,center.Z)*B(0,angle,0)*F(0,0,2.2)
   p.Size=V(.67,.12,.14)
   p.Color=A.color(not U.confirm.Visible and 0xFF6334 or d.catches>0 and select(2,R.beat(t)) and 0x34FFA0 or 0xFFEE6C)
   p.Transparency=0
  else p.Transparency=1 end
 end
 local radius=R.range(d.range)
 for j=1,49 do
  local p=marker(j)
  local angle=(j-25)*math.min(1.36,52/radius)/24
  p.CFrame=F(lane,-8.83,0)*B(0,angle,0)*F(0,0,-radius)
  p.Size=V(math.min(radius*.036,1.36),.13,.39) p.Transparency=.14
 end
end
local bases=setmetatable({},{__mode="k"})
local function residents(t)
 local gate=world.Plots:FindFirstChild("Plot"..plot)
 if not gate then return end
 local list=gate:FindFirstChild("Residents")
 if not list then return end
 for i,m in list:GetChildren() do
  if mode=="Train" and not faded[m.Head] then
   for _,part in m:GetDescendants() do
    if part:IsA("BasePart") then
     faded[part]=part.LocalTransparencyModifier
     part.LocalTransparencyModifier=1
    end
   end
  end
  if not bases[m] then bases[m]=m:GetPivot() end
  local home=bases[m]
  local start=arrivals[m:GetAttribute("CatchId")]
  local u=math.clamp((t-(start or 0))/1.65,0,1)
  local walk=math.sin(t*9+i)
  local pos=F(plotX,0,z)*B(0,math.pi,0)
  m:PivotTo(pos:Lerp(home,u)*F(0,math.abs(walk)*(.04+.17*(1-u)),0)*B(0,.16*math.sin(t+i),walk*(.035+.12*(1-u))))
 end
end
local function animals(t)
 if t<renderAt then return end
 residents(t)
 renderAt=t+(d.settings.Low and .065 or .035)
 local center=(mode=="Aim" or mode=="Committed") and zoom or math.max(0,-cam.CFrame.Position.Z)
 local filming=mode=="Throw"
 for id,a in R.targets do
  local m=moving[id]
  local scenery=d.catches==0 and not a.owner and a.d>=25 and (not a.x or a.id%2==0)
  local show=(available(a,t) or scenery) and a.d>center-35 and a.d<center+(d.settings.Low and 92 or 195)
  if filming then
   -- Keep the reaction area clear. Only passing herds are needed behind the catch.
   show=show and not d.settings.Low and not a.x and a.d>center+12 and a.d<center+115
    and record~=nil and math.abs(a.d-record.z)>24
  end
  if show then
   if not m then m=A.animal(localWorld,a.s,1) moving[id]=m end
   local pos,r=targetAt(a,t)
   local f=math.sin(t*5+id)
   m:PivotTo(F(pos+V(0,.21*math.abs(f),0))*B(0,a.x and f*.24 or id%2==0 and 1.2 or -1.2,.075*f))
   local lock=scenery or r>d.range
   if m:GetAttribute("Locked")~=lock then
    m:SetAttribute("Locked",lock)
    for _,part in m:GetChildren() do part.LocalTransparencyModifier=lock and .19 or 0 end
   end
   for _,part in m:GetChildren() do
    if part.Name=="Eye" or part.Name=="Glint" then part.Transparency=(t+id*.37)%4.2<.13 and 1 or 0 end
   end
  elseif m then m:Destroy() moving[id]=nil end
 end
 local cap=world.Plaza:FindFirstChild("ShopCap")
 if cap then cap:PivotTo(F(-47,7+.23*math.sin(t*2),5)*B(0,t,0)) end
end
local function draw(dt)
 if not d then return end
 if not root or not root.Parent then character=user.Character root=character and character:FindFirstChild("HumanoidRootPart") end
 if not root then return end
 local t=now()
 local elapsed=t-started
 audio.mix(d.settings,mode,dt,director)
 animals(t)
 if mode=="Explore" then explore(t)
 elseif mode=="Menu" then
  U.rotate(d.settings.Reduced and 0 or t)
  if shopTime and menu=="Hats" then
   local nextPage=math.min(#R.hats,1+math.floor((t-shopTime)/.81))
   if nextPage~=page then show("Hats",nextPage) audio.play("Tick") end
   if t-shopTime>=6.7 then shopTime=nil end
  end
 elseif mode=="Entry" then
  director:flip(elapsed)
  if elapsed>=1.15 then change("Aim") end
 elseif mode=="Aim" then aim(t,dt)
 elseif mode=="Train" then
  phase=(phase+dt*(boost>t and 2 or 1))%R.period
  director:train(phase,d,world.Plots["Plot"..plot]:FindFirstChild("Dummy"))
  local nextZ=R.nextZone(d.range)
  U.power.Text="RANGE "..d.range..(nextZ and " / "..nextZ[2] or "  ★")
  U.bar.Size=UDim2.fromScale(nextZ and d.range/nextZ[2] or 1,1)
  U.boost.Text=boost>t and string.format("2×  %.1fs",boost-t) or pad() and "A • 2× SPEED" or "TAP FOR 2× SPEED"
  U.stop.Text=d.range>=9 and "STOP • THROW AGAIN!" or "STOP"
 elseif mode=="Throw" then
  local u=filmTime(elapsed)
  local stage=director:shot(record,u,quick)
  local phase
  if tour~=1 then
   phase=(u-(tour==2 and 2.52 or 2.48))/(tour==2 and .92 or .98)
  end
  local tick=U.present(record,u,phase,d.settings.Reduced,quick,stage)
  if tick and tick~=director.tick then
   director.tick=tick
   if tick==0 or not director.lastTick or t-director.lastTick>.062 then
    audio.play(tick==0 and "Bell" or "Tick",tick==0 and 1.3 or .88+.5*phase)
    director.lastTick=t
   end
  end
  if u>=10 then
   local stage=tour
   cleanup()
   if stage==1 then showcase(2)
   elseif stage==2 then show("Hats",1) shopTime=t end
  end
 end
end
change("Explore")
run:BindToRenderStep("HatThrow",Enum.RenderPriority.Camera.Value+1,function(dt)
 local ok,err=pcall(draw,dt)
 if not ok then
  warn(err)
  if director then send("Stop") cleanup() end
 end
end)
