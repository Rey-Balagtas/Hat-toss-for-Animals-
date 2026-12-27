local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local R=require(Store.Rules)
local A=require(Store.Art)
local Profiles=require(script.Parent.Profiles)
local Run=game:GetService("RunService")
local store
if not Run:IsStudio() and game.GameId~=0 then
 store=game:GetService("DataStoreService"):GetDataStore("HatToss_Zoo_v1")
end
local saves=Profiles.new(R,store,os.time,task.wait)
local loading,closing={},false
local pendingWrites=0
local V,CF=Vector3.new,CFrame.new
local remote=Instance.new("RemoteEvent")
remote.Name="Toss"
local function now() return workspace:GetServerTimeNow() end
local profiles,plots={},{}
local event=""
local boss=nil
local function send(p,msg)
 if p.stats["Range XP"] then p.stats["Range XP"].Value=p.data.xp end
 p.data.boss=boss and boss.hp or 0
 remote:FireClient(p.user,"state",p.data,msg)
end
local mode,visit
local shared={}
local world=A.model(workspace,"Toss Valley")
local turf=0x48E51C
local function checked(part,face)
 part.Name=face=="Top" and "Turf" or "Earth"
 part:SetAttribute("Face",face)
 part:AddTag("ValleyChecks")
 return part
end

-- The local X axis runs along the rim. Positive Z points out of the valley.
local function ridge(parent,origin,length,base,seed)
 local count=math.ceil(length/36)
 local span=length/count
 for i=1,count do
  local x=(i-0.5)*span-length/2
  local n=seed+i*17
  local top=base+21+(n*7%11)
  local function piece(w,h,d,u,y,z,c)
   local b=A.block(parent,V(w,h,d),V(),c,true)
   b.CFrame=origin*CF(x+u,y,z)
   return b
  end
  for tier=0,1 do
   local h=top+tier*(8+n%8)
   local z=tier*14
   checked(piece(span,h+8,14,0,h/2-4,z+7,tier==0 and 0xAD5831 or 0x90472C),"Front")
   checked(piece(span,3,15,0,h+1.5,z+6.5,tier==0 and turf or 0x6BE530),"Top")
   for j=-2,2 do
    local drop=1+((n+j*7)^2%13)*0.7
    piece(span/5,drop,1,(span/5)*j,h-drop/2,-0.5+z,tier==0 and turf or 0x6BE530)
   end
  end
  if n%3~=0 then
   local y=base+6+n%6
   local offset=(n%5-2)*2
   piece(11,3,3,offset,y,-1.5,0x91462B)
   checked(piece(12,1.5,4,offset,y+2.25,-2,0x69DA27),"Top")
  end
 end
end

local function fence(parent,x,depth)
 local frame=A.model(parent,"Rails")
 local function wood(w,h,d,u,y,z,color)
  return A.block(frame,V(w,h,d),V(x+u,R.deck+y,z),color,true)
 end
 local function run(u,z,dx,dz,skipEnds)
  local steps=math.ceil((dx+dz)/9)
  for i=skipEnds and 1 or 0,steps-(skipEnds and 1 or 0) do
   local a,b=u+dx*i/steps,z+dz*i/steps
   wood(0.82,3,0.82,a,1.5,b,0x864123)
   wood(0.96,0.26,0.96,a,3,b,0xE8A050)
  end
  for _,y in ipairs({0.9,2.1}) do
   wood(math.max(dx,0.37),0.45,math.max(dz,0.37),u+dx/2,y,z+dz/2,0xC27536)
  end
 end
 run(-32,43,25,0)
 run(7,43,25,0)
 run(-32,43+depth,64,0)
 for side=-1,1,2 do run(32*side,43,0,depth,true) end
 return frame
end

local radius=-1
local empty={}
local border
local function grow(required)
 if required<=radius then return end
 if border then border:Destroy() end
 border=A.model(world,"Plaza Rim")
 for i=-required,required do
  if math.abs(i)>radius then
   local x=i*72
   checked(A.block(world,V(72,14,116),V(x,R.deck-7,53),turf,true),"Top")
   ridge(world,CF(x,0,111),72,R.deck,13+i)
   empty[x]=fence(world,x,42)
  end
 end
 radius=required
 local edge=radius*72+36
 for side=-1,1,2 do
  ridge(border,CF(side*edge,0,53)*CFrame.Angles(0,side*math.pi/2,0),116,R.deck,side*4)
  ridge(border,CF(side*(edge+36)/2,0,-5)*CFrame.Angles(0,math.pi,0),edge-36,R.deck,side*9)
 end
end

local function buildWorld()
 grow(1)
 local root=world
 local lift=R.deck
 local function block(w,h,d,dx,y,z,c)
  return A.block(root,V(w,h,d),V(dx,y+lift,z),c,true)
 end
 local function stall(dx,name,color,action,z)
  local function block(w,h,d,u,y,v,c) return A.block(root,V(w,h,d),V(u,lift+y,v+z),c,true) end
  local counter=block(9,2.1,2.2,dx,1.05,0,color)
  block(9.5,0.35,2.5,dx,2.22,0,0xFFE9BD)
  for side=-1,1,2 do block(0.5,6,0.5,dx+4*side,3,-1,0x9A5640) end
  for i=-3,3 do
   local stripe=i%2==0 and color or 0xFFFAE7
   block(1.5,0.45,5,dx+i*1.5,6.25,0,stripe)
   block(1.5,0.7,0.42,dx+i*1.5,5.87,2.38,stripe)
  end
  A.label(counter,name,6.6,145,85)
  local prompt=Instance.new("ProximityPrompt")
  prompt.ActionText=action=="Train" and "Practice" or "Browse"
  prompt.ObjectText=name
  prompt.RequiresLineOfSight=false
  prompt.MaxActivationDistance=7
  prompt.Triggered:Connect(function(user)
   local p=profiles[user]
   if not p or p.data.pad then return end
   if action=="Train" then
    visit(p)
   else remote:FireClient(user,"shop",action) end
  end)
  prompt.Parent=counter
  if action=="Hats" then
   for i=1,3 do A.hat(root,i*3-2,1.1):PivotTo(CF(dx+(i-2)*2.8,lift+2.4,z)) end
  elseif action=="Cards" then
   for i=1,3 do
    local card=block(1.45,2,0.24,dx+(i-2)*2.2,3.4,0,R.tiers[i+2][2])
    A.label(card,R.cards[i][2].."×",0,45,17)
   end
  elseif action=="Train" then A.animal(root,"Trainer",1):PivotTo(CF(dx,lift+2.4,z))
  else A.animal(root,"Rabbit",1):PivotTo(CF(dx,lift+2.4,z)) end
 end
 stall(-45,"HAT SHOP",0xF05945,"Hats",0)
 stall(45,"LUCK CARDS",0xA455E5,"Cards",0)
 stall(-70,"RANGE GYM",0x2587CC,"Train",14)
 stall(70,"FIELD GUIDE",0x119E8F,"Index",14)
 local deck=block(68,0.6,9.9,0,0.3,0,0xFFDA36)
 deck:SetAttribute("Gold",true)
 checked(deck,"Top")
 local line=A.block(root,V(68,0.14,0.48),V(0,lift+0.68,-4.65),0xFFF3AB,false,true)
 A.label(line,"▼   TOSS HERE   ▼",1.4,165,54).Name="EdgeLabel"
 for lane=-5,5 do
  for side=-1,1,2 do
   local arrow=block(2.3,0.08,0.52,lane*6+side*0.96,0.64,3,0xFFFAD5)
   arrow.CFrame=arrow.CFrame*CFrame.Angles(0,-side*0.54,0)
  end
 end
 local near=5
 for i,zone in ipairs(R.zones) do
  local far=zone[2]
  checked(A.block(root,V(72,8,far-near),V(0,-4,-(far+near)/2),i==1 and turf or zone[4],true),"Top")
  A.block(root,V(72,0.08,0.4),V(0,0.05,-near),0xFFF6BF,false,true)
  local marker=A.block(root,V(0.65,6,0.65),V(30,3,-near),0x794126,true)
  A.block(root,V(4,2,0.4),V(28,5,-near),zone[4])
  A.label(marker,zone[1],4,155,60)
  near=far
 end
 for side=-1,1,2 do
  ridge(root,CF(side*36,0,-(near+5)/2)*CFrame.Angles(0,side*math.pi/2,0),near-5,0,side*13)
 end
 ridge(root,CF(0,0,-near)*CFrame.Angles(0,math.pi,0),72,0,7)
end
buildWorld()

local function resize(p)
 if p.rails then p.rails:Destroy() end
 local depth=42+(p.data.slots-6)*3
 p.rails=fence(p.root,p.data.plotX,depth)
 p.root:SetAttribute("Depth",depth)
end
local function build(p)
 local x=p.data.plotX
 grow(math.abs(x)/72)
 empty[x]:Destroy()
 empty[x]=nil
 local root=A.model(workspace,"Zoo_"..p.user.Name)
 p.root=root
 resize(p)
 local sign=A.block(root,V(1,1,1),V(x,R.deck+8,43),0xFFFFFF)
 sign.Transparency=1
 p.sign=A.label(sign,"",0,260,85)
 local photo=Instance.new("ImageLabel")
 photo.Size=UDim2.fromOffset(42,42)
 photo.Position=UDim2.fromOffset(0,2)
 photo.BackgroundColor3=A.color(0xFFE682)
 photo.Image="rbxthumb://type=AvatarHeadShot&id="..p.user.UserId.."&w=150&h=150"
 photo.Parent=p.sign.Parent
 Instance.new("UICorner",photo).CornerRadius=UDim.new(1,0)
 p.sign.Position=UDim2.fromOffset(22,0)
 p.displayed=0
 A.block(root,V(43,0.5,3),V(x,R.deck+2.2,107),0x98562E,true)
 for i=-1,1 do A.block(root,V(0.8,2,2),V(x+20*i,R.deck+1,107),0x743823,true) end
end
local function refresh(p)
 local s=p.data
 while p.displayed<s.owned do
  p.displayed=p.displayed+1
  local hat=A.hat(p.root,p.displayed,1)
  hat:PivotTo(CF(s.plotX+(p.displayed-6.5)*3.4,R.deck+2.46,107)*CFrame.Angles(0,math.pi,0))
 end
 local count,rarity,heavy=0,0,0
 s.rate=0
 for _,pet in pairs(s.pens) do
  s.rate=s.rate+pet.income
  heavy=math.max(heavy,pet.k)
  count=count+1
  rarity=math.max(rarity,pet.m)
 end
 p.sign.Text=p.user.Name.."'s Pen\n"..R.money(s.rate).."/s  •  "..count.."/"..s.slots.." Animals"
 p.stats.Income.Value=s.rate
 p.stats["Range XP"].Value=s.xp
 p.stats.Hats.Value=s.owned
 p.stats.Perfect.Value=s.perfect
 p.stats.Size.Value=heavy
 p.stats.Rarity.Value=rarity
 p.stats.Cash.Value=s.cash
end
local function equip(p,held)
 if p.user.Character then return A.wear(p.user.Character,p.data.h,held) end
end
local gym=R.gym
local function near(p,x,z,r)
 local char=p.user.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 then return false end
 local v=root.Position
 return math.abs(v.Y-R.deck-3)<5 and (v.X-x)^2+(v.Z-z)^2<=r*r
end
local function training(p,active)
 local s=p.data
 s.training=active
 p.practice=nil
 local char=p.user.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if hum then hum.AutoRotate=not active end
 equip(p,active)
 send(p)
end
visit=function(p)
 local char=p.user.Character
 if not char or p.data.pad then return end
 char:PivotTo(CF(gym.x,R.deck+3,gym.z+4))
end
mode=function(p,pad)
 local char=p.user.Character
 local hrp=char and char:FindFirstChild("HumanoidRootPart")
 if not hrp then return end
 local s=p.data
 if s.training then training(p,false) end
 hrp.Anchored=pad
 local exiting=s.pad and not pad
 char:PivotTo(CF(pad and s.padX or exiting and s.padX or s.plotX,R.deck+3.7,pad and s.padZ or exiting and 9 or 35))
 s.pad=pad
 if not pad then p.reenter=now()+0.7 end
 equip(p,pad)
end
local function displayPet(p,slot,pet)
 local m=A.animal(p.root,pet.name,R.sizes[pet.k][3],pet)
 m:PivotTo(CF(p.data.plotX+((slot-1)%4-1.5)*16,R.deck+0.04,50+math.floor((slot-1)/4)*14))
 m:SetAttribute("Slot",slot)
 m:AddTag("PenResident")
 A.label(m.Head,R.title(pet).."\n"..R.money(pet.income).."/s",3.4,250,32)
 p.models[slot]=m
end
local function save(p,release)
 if release then
  while p.saving do task.wait(0.1) end
 elseif p.saving or p.leaving then return end
 p.saving=true
 local ok,reason=saves.save(p.key,p.token,p.data,release)
 p.saving=false
 if not ok then
  warn("Zoo save failed",p.key,reason)
  if not release and not p.leaving then
   if reason=="lost session" or now()-p.lastSave>135 then
    p.user:Kick("Zoo session interrupted. Please reconnect to protect your save.")
   else send(p,"Save delayed • retrying shortly") end
  end
 else p.lastSave=now() end
end
local function join(user)
 if profiles[user] or loading[user] or closing then return end
 loading[user]=true
 -- There may be no terrain yet while the first player's profile is loading.
 local function hold(char)
  local root=char:WaitForChild("HumanoidRootPart",10)
  if root and loading[user] then root.Anchored=true end
 end
 local waiting=user.CharacterAdded:Connect(hold)
 if user.Character then task.spawn(hold,user.Character) end
 local key="user_"..user.UserId
 local token=game:GetService("HttpService"):GenerateGUID(false)
 local data,offline=saves.load(key,token)
 waiting:Disconnect()
 if not data then
  loading[user]=nil
  user:Kick("Could not safely open your zoo. Please rejoin in a few minutes.")
  return
 end
 if closing or user.Parent~=Players then
  saves.save(key,token,data,true)
  loading[user]=nil
  return
 end
 loading[user]=nil
 local index=1
 while plots[index] do index=index+1 end
 plots[index]=true
 -- Keep targeting relative to the shared field while avatars occupy distinct marks.
 data.x=0
 local mark=(index-1)%13
 data.padX=math.ceil(mark/2)*(mark%2==1 and -5 or 5)
 data.padZ=-2.8+math.floor((index-1)/13)*3.6
 data.plotX=math.floor(index/2)*(index%2==0 and -72 or 72)
 data.streak=0
 data.pad=false
 data.training=false
 data.cool=shared
 data.triple=data.owned>=10
 data.rainbow=false
 R.progress(data)
 data.event=event
 data.offline=offline
 data.localOnly=saves.localOnly
 local p={user=user,index=index,stats={},models={},nextAction=0,data=data,
  key=key,token=token,lastSave=now(),nextSave=now()+45+index%15}
 profiles[user]=p
 local stats=Instance.new("Folder")
 stats.Name="leaderstats"
 stats.Parent=user
 for _,name in ipairs({"Cash","Income","Perfect","Hats","Size","Rarity","Range XP"}) do
  local v=Instance.new("NumberValue")
  v.Name=name
  v.Parent=stats
  p.stats[name]=v
 end
 build(p)
 for slot,pet in pairs(data.pens) do displayPet(p,tonumber(slot),pet) end
 refresh(p)
 local function spawnChar(char)
  local hrp=char:WaitForChild("HumanoidRootPart",10)
  -- Roblox applies its initial spawn transform after CharacterAdded.
  if hrp then hrp.Anchored=true end
  if Run:IsRunning() then task.wait(0.25) end
  if not hrp or user.Character~=char or not profiles[user] then return end
  p.shot=nil
  p.practice=nil
  p.data.training=false
  mode(p,false)
  equip(p,false)
  remote:FireClient(user,"reset")
  send(p)
 end
 user.CharacterAdded:Connect(spawnChar)
 user.CharacterAppearanceLoaded:Connect(function(char)
  if char==user.Character and not p.shot then equip(p,p.data.training or p.data.pad) end
 end)
 if user.Character then task.spawn(spawnChar,user.Character) end
end
local function place(p,n)
 local s=p.data
 if not s.bag[n] then return end
 local slot=1
 while s.pens[tostring(slot)] do slot=slot+1 end
 if slot>s.slots then return send(p,"Pen full  •  Pack an animal or expand your pen") end
 local pet=table.remove(s.bag,n)
 s.pens[tostring(slot)]=pet
 displayPet(p,slot,pet)
 refresh(p)
 send(p,"Slot "..slot.."  •  "..R.title(pet).." earns "..R.money(pet.income).."/s")
end
local function collect(s,pet)
 local isNew=not s.index[pet.name]
 s.index[pet.name]=(s.index[pet.name] or 0)+1
 s.catches=s.catches+1
 R.earn(s,2*R.byName[pet.name].z^2)
 if s.catches%10==0 or event~="" and isNew then s.charges=s.charges+1 end
 if isNew then s.cards[1]=s.cards[1]+1 end
 if pet.combo then s.book[pet.combo]=true end
 table.insert(s.bag,pet)
 return isNew
end
local function bossHit(p,shot,bonus)
 local score=boss.scores[p] or {amount=0,h=shot.h}
 score.amount=score.amount+bonus
 score.h=shot.h
 boss.scores[p]=score
 boss.hp=boss.hp-bonus
 if boss.hp>0 then return "Dragon hit!  •  "..bonus.." damage" end
 local scores=boss.scores
 boss=nil
 for player,v in pairs(scores) do
  if profiles[player.user]==player then
   local data=player.data
   local cash=v.amount*math.max(100,data.rate*5)
   data.cash=data.cash+cash
   local text="Dragon captured!  +"..R.money(cash)
   if #data.bag<30 and math.random()<0.35 then
    local pet=R.reward(R.boss,v.h,5,event)
    pet.k=1
    pet.income=math.max(100,math.floor(data.rate*0.2))
    collect(data,pet)
    text=text.." + Mini Dragon"
   end
   send(player,text)
  end
 end
 return nil
end
local function resolve(p,shot,t)
 local s=p.data
 local x,d=R.sample(shot,t-shot.at)
 local hits={}
 local offsets=shot.triple and {0,-5,5} or {0}
 if boss and R.valid(R.boss,t,shot.max) then
  local grade,bonus,r=R.grade(R.boss,x,d,t,shot)
  if grade and r<3 then hits[1]={a=R.boss,grade=grade,bonus=bonus,r=r} end
 end
 if not hits[1] then
  for _,a in ipairs(R.targets) do
   if (math.abs(a.d-d)<24 or shot.h==6) and R.valid(a,t,shot.max) and (shared[tostring(a.id)] or 0)<=shot.at then
    local best
    for lane,off in ipairs(offsets) do
     local lx=x+off*math.min(1,(shot.drop or 1)*4)
     local grade,bonus,r=R.grade(a,lx,d,t,shot)
     if grade and lx*lx+d*d<=shot.max^2+0.001 and (not best or r<best.r) then
      best={a=a,grade=grade,bonus=bonus,r=r,lane=lane}
     end
    end
    if not best and shot.h==6 and not shot.triple and a.d<d then
     local f=a.d/shot.d
     local ax=R.position(a,shot.at+shot.flight*f)
     if math.abs(ax-shot.x*f-shot.fromX*(1-f))<1.8 then best={a=a,grade="Pierce",bonus=1,r=100-f} end
    end
    if best then table.insert(hits,best) end
   end
  end
 end
 table.sort(hits,function(a,b) return a.r<b.r end)
 if shot.triple then
  local used,distinct={},{}
  for _,hit in ipairs(hits) do
   local lane=hit.lane or 1
   if not used[lane] then table.insert(distinct,hit) used[lane]=true end
  end
  hits=distinct
 end
 local hit=hits[1]
 local reveal
 local msg="MISS   •   Try aiming for the head"
 if hit and hit.bonus>=5 then
  s.perfect=s.perfect+1
  s.streak=s.streak+1
  if s.streak%10==0 then s.charges=s.charges+1 end
  if s.streak>=3 then
   s.buff=s.streak>=5 and 2 or 1.25
   s.expires=t+20
  end
 else s.streak=0 end
 if hit and hit.a==R.boss then
  msg=bossHit(p,shot,hit.bonus)
 elseif hit then
  local limit=shot.triple and 3 or ({[5]=3,[6]=4,[8]=6,[11]=8,[12]=15})[shot.h] or 1
  local first=#s.bag+1
  for i=1,math.min(limit,#hits) do
   if #s.bag>=30 then break end
   local v=hits[i]
   local boost=shot.reel*(shot.rainbow and 4 or 1)*shot.buff
   local pet=R.reward(v.a,shot.h,v.bonus,event,s.active,boost,shot.rainbow)
   local new=collect(s,pet)
   if i==1 then
    local ax,ad=R.position(v.a,t)
    reveal={pet=pet,grade=v.grade,bonus=v.bonus,new=new,slot=first,card=s.active,
     x=ax,d=ad,id=v.a.id,z=v.a.z}
   end
   shared[tostring(v.a.id)]=t+5
   if shot.h==4 and not shot.triple and math.random()<0.25 and #s.bag<30 then collect(s,table.clone(pet)) end
  end
  if reveal then
   reveal.count=#s.bag-first+1
   if s.active>0 then s.cards[s.active]=s.cards[s.active]-1 s.active=0 end
   msg=nil
   for user in pairs(profiles) do remote:FireClient(user,"availability",shared) end
  end
 end
 p.shot=nil
 equip(p,true)
 refresh(p)
 remote:FireClient(p.user,"land",x,d,hit and hit.bonus or 0,reveal)
 send(p,msg)
end
local function finite(v) return typeof(v)=="number" and v==v and math.abs(v)<10000 end
remote.OnServerEvent:Connect(function(user,action,a,b)
 local p=profiles[user]
 if not p then return end
 local s,t=p.data,now()
 if action=="sync" then
  if not p.sync or t-p.sync>1 then p.sync=t send(p) end
  return
 end
 if action=="drop" then
  local shot=p.shot
  if shot and not shot.drop and t-shot.at<shot.flight+shot.hover then
   shot.drop=math.clamp((t-shot.at)/shot.flight,0,1)
   remote:FireClient(user,"flight",shot)
  end
  return
 end
 if action=="mode" and s.pad then
  p.shot=nil
  mode(p,false)
  remote:FireClient(user,"reset")
  send(p)
  return
 end
 if p.shot then return end
 if action=="practice" then
  if s.training and not p.practice and t>=(p.nextPractice or 0) and near(p,gym.x,gym.z,gym.radius) then
   p.nextPractice=t+gym.period
   p.practice=t+0.51
   remote:FireClient(user,"practice",t)
  end
  return
 end
 if action=="throw" then
  if not s.pad or not near(p,s.padX,s.padZ,1.5) or s.h>s.owned or not R.hats[s.h]
   or not finite(a) or not finite(b) or b<1 or t<(p.nextThrow or 0) or #s.bag>=30 then
   remote:FireClient(user,"reset")
   if #s.bag>=30 then send(p,"Bag full  •  Place or release a catch") end
   return
  end
  local shot=R.shot(s.h,s.strength,1.2,math.clamp(a,-30,30),b)
  shot.fromX,shot.fromD=s.padX,-s.padZ
  shot.at=t
  shot.reel=R.rollLuck()
  shot.buff=(s.expires or 0)>t and s.buff or 1
  shot.triple=s.triple and s.owned>=3
  shot.rainbow=s.rainbow and s.charges>0
  if shot.rainbow then
   s.charges=s.charges-1
   if s.charges==0 then s.rainbow=false end
  end
  if shot.h==3 then R.steer(shot,R.targets,shared) end
  p.nextThrow=t+0.52
  p.shot=shot
  local hat=user.Character:FindFirstChild("TossHat")
  if hat then hat:Destroy() end
  remote:FireClient(user,"flight",shot)
  send(p)
  return
 end
 if t<p.nextAction then return end
 p.nextAction=t+0.09
 if action=="mode" then mode(p,true)
 elseif action=="train" then
  if s.training then
   user.Character:PivotTo(CF(gym.x,R.deck+3,gym.z+10))
   training(p,false)
  else visit(p) end
 elseif action=="upgrade" then
  local row=R.training[s.gym+1]
  if not row or a~=s.gym or not near(p,gym.pad,gym.z,3.6) then return end
  if s.cash<row[2] then return send(p,"Need "..R.money(row[2])) end
  s.cash=s.cash-row[2]
  s.gym=s.gym+1
  s.charges=s.charges+1
 elseif action=="rainbow" and s.pad then
  if s.charges==0 then return send(p,"Earn a charge every 10 catches or 10 range levels") end
  s.rainbow=not s.rainbow
 elseif action=="triple" and s.pad then
  if s.owned<3 then return send(p,"Unlock Triple Throw with the Cowboy Hat") end
  s.triple=not s.triple
 elseif action=="expand" and s.slots<12 then
  local cost=500*4^(s.slots-6)
  if s.cash<cost then return send(p,"Need "..R.money(cost)) end
  s.cash=s.cash-cost
  s.slots=s.slots+1
  resize(p)
 elseif finite(a) and a%1==0 and a>=1 then
  if action=="card" and R.cards[a] then
   if s.cards[a]==0 then
    local price=R.cardPrice(a,s.owned)
    if s.cash<price then return send(p,"Need "..R.money(price)) end
    s.cash=s.cash-price
    s.cards[a]=1
   end
   s.active=s.active==a and 0 or a
  elseif action=="equip" and a<=s.owned+1 and R.hats[a] then
   if a>s.owned then
    local cost=R.hats[a][2]
    if s.cash<cost then return send(p,"Need "..R.money(cost)) end
    s.cash=s.cash-cost
    s.owned=a
   end
   s.h=a
   equip(p,s.pad or s.training)
  elseif action=="place" then return place(p,a)
  elseif action=="pack" and s.pens[tostring(a)] and #s.bag<30 then
   table.insert(s.bag,s.pens[tostring(a)])
   s.pens[tostring(a)]=nil
   p.models[a]:Destroy()
   p.models[a]=nil
  elseif action=="release" and s.bag[a] then table.remove(s.bag,a)
  end
 end
 refresh(p)
 send(p)
end)
game:GetService("RunService").Heartbeat:Connect(function()
 local t=now()
 for _,p in pairs(profiles) do
  local s=p.data
  if not s.pad and p.user.Character then
   local root=p.user.Character:FindFirstChild("HumanoidRootPart")
   if root then
    local pos=root.Position
    local inside=near(p,gym.x,gym.z,gym.radius)
    if inside~=s.training then training(p,inside) end
    if inside and p.practice and t>=p.practice then
     p.practice=nil
     local points=R.training[s.gym][3]
     R.earn(s,points)
     remote:FireClient(p.user,"impact",points)
     send(p)
    end
    if (math.abs(pos.X)<34 and pos.Z<4.95 and pos.Z> -6 and pos.Y>R.deck and t>=(p.reenter or 0))
     or pos.Y<R.deck-1 then
     mode(p,true)
     send(p)
    end
   end
  end
  local shot=p.shot
  if shot then
   local _,_,_,done=R.sample(shot,t-shot.at)
   if not near(p,s.padX,s.padZ,1.5) then
    p.shot=nil
    mode(p,false)
    remote:FireClient(p.user,"reset")
    send(p)
   elseif done then resolve(p,shot,shot.at+(shot.drop and shot.drop*shot.flight or shot.flight+shot.hover)+0.24) end
  end
 end
end)
Players.PlayerAdded:Connect(join)
local function leave(user)
 local p=profiles[user]
 if not p then return end
 p.leaving=true
 pendingWrites=pendingWrites+1
 profiles[user]=nil
 if boss then boss.scores[p]=nil end
 p.root:Destroy()
 plots[p.index]=nil
 empty[p.data.plotX]=fence(world,p.data.plotX,42)
 save(p,true)
 pendingWrites=pendingWrites-1
end
Players.PlayerRemoving:Connect(leave)
game:BindToClose(function()
 closing=true
 for user in pairs(profiles) do task.spawn(leave,user) end
 while pendingWrites>0 or next(loading) or next(profiles) do task.wait(0.1) end
end)
remote.Parent=Store
for _,user in ipairs(Players:GetPlayers()) do join(user) end
local tickCount=0
local champion=nil
local crown=nil
while task.wait(1) do
 tickCount=tickCount+1
 if tickCount%R.bossInterval==0 then
  boss={hp=math.max(25,#Players:GetPlayers()*15),scores={}}
 elseif tickCount%R.bossInterval==120 then boss=nil end
 if tickCount%600==0 then event=({"Golden Rain","Giant Invasion","Rainbow Rush"})[math.random(3)]
 elseif tickCount%600==90 then event="" end
 local richest=nil
 for _,p in pairs(profiles) do
  local s=p.data
  s.event=event
  s.cash=s.cash+s.rate
  if now()>=p.nextSave then
   p.nextSave=now()+(now()-p.lastSave>60 and 15 or 45)
   task.spawn(save,p,false)
  end
  p.stats.Cash.Value=s.cash
  if not richest or s.cash>richest.data.cash then richest=p end
  for id,deadline in pairs(s.cool) do if deadline+4<now() then s.cool[id]=nil end end
  send(p)
 end
 if richest~=champion then
  if crown then crown:Destroy() end
  champion=richest
  if champion then
   crown=A.hat(champion.root,7,2.2)
   crown:PivotTo(CF(champion.data.plotX,R.deck+12,43))
  end
 end
end
