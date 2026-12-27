local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local R=require(Store.Rules)
local A=require(Store.Art)
local W=require(script.Parent.World)
local Profiles=require(script.Parent.Profiles)
local store
if not Run:IsStudio() and game.GameId~=0 then
 store=game:GetService("DataStoreService"):GetDataStore("HatToss_Zoo_v1")
else warn("Hat Throw • Studio memory only") end
local saves=Profiles.new(R,store,os.time,task.wait)
local V,F=Vector3.new,CFrame.new
local function now() return workspace:GetServerTimeNow() end
local function guid() return game:GetService("HttpService"):GenerateGUID(false) end
local remote=Instance.new("RemoteEvent")
remote.Name="Toss"
local sessions,plots,claims={},{},{}
local closing=false
local function root(p)
 local c=p.user.Character
 local hum=c and c:FindFirstChildOfClass("Humanoid")
 if hum and hum.Health>0 then return c:FindFirstChild("HumanoidRootPart") end
end
local function near(p,x,z,r)
 local part=root(p)
 return part and (part.Position-V(x,3,z)).Magnitude<=r
end
local function send(p,event,extra)
 if p.leaving or not p.d then return end
 local d=table.clone(p.d)
 d.legacy=nil
 remote:FireClient(p.user,event or "State",d,p.plot,extra)
end
local function settle(p)
 local t=now()
 local seconds=math.max(0,t-p.tick)
 p.tick=t
 local amount=p.fraction+R.rate(p.d)*seconds
 p.fraction=amount%1
 p.d.cash+=math.floor(amount)
end
local function stop(p)
 p.release=nil
 p.aim=nil p.train=nil
 if p.frozen then
  if p.frozen.Parent then p.frozen.Anchored=false end
  p.frozen=nil
 end
end
local function refresh(p,wear)
 W.refresh(p)
 local c=p.user.Character
 if not c or not root(p) then return end
 if wear then A.wear(c,p.d) end
 local old=c:FindFirstChild("Carried")
 if old then old:Destroy() end
 local v=p.d.carry
 if v then
  local model=A.animal(nil,v.s,.44,v)
  model.Name="Carried" model.Head.Name="PetHead"
  A.attach(c,model,root(p),F(1.65,-.32,-1.33)*CFrame.Angles(0,math.pi,0))
 end
end
local function save(p,release)
 p.busy=true
 settle(p)
 local ok=saves.save(p.key,p.token,p.d,release)
 p.busy=false
 p.saved=now()
 if not ok then
  p.failed=true
  stop(p)
  if not p.leaving then p.user:Kick("Save interrupted. Rejoin to recover your last saved progress.") end
 end
 return ok
end
local function day(d)
 local today=math.floor(os.time()/86400)
 if d.daily.day~=today then d.daily={day=today,seen={}} end
end
local function join(user)
 if sessions[user] or closing then return end
 local plot=table.find(plots,false)
 if not plot then user:Kick("All six pens are occupied.") return end
 local p={user=user,plot=plot,key="user_"..user.UserId,token=guid(),last={},busy=true,fraction=0}
 plots[plot]=true sessions[user]=p
 local d,offline,seconds=saves.load(p.key,p.token)
 p.busy=false
 if not d then
  plots[plot]=false sessions[user]=nil
  user:Kick("Save busy or unavailable. Please try again shortly.") return
 end
 p.d=d p.tick=now() p.saved=now()
 day(d)
 if offline>0 then p.welcome="Welcome back!  "..seconds.."s × $"..R.rate(d).."/s × 25% = $"..offline end
 if p.leaving then return end
 local function spawn(c)
  stop(p)
  local part=c:WaitForChild("HumanoidRootPart",10)
  c:WaitForChild("Humanoid",10) c:WaitForChild("Head",10) task.wait(.18)
  if not part or user.Character~=c or p.leaving then return end
  p.spawned=true p.line=false p.ring=false
  c:PivotTo(F(R.lane(plot),3.5,34))
  refresh(p,true)
  send(p,"Reset")
 end
 user.CharacterAdded:Connect(spawn)
 user.CharacterRemoving:Connect(function() p.spawned=false stop(p) end)
 if user.Character then task.spawn(spawn,user.Character) end
 W.refresh(p)
 send(p,"State",p.welcome)
end
local function leave(user)
 local p=sessions[user]
 if not p or p.leaving then return end
 p.leaving=true stop(p)
 while p.busy do task.wait() end
 if p.d then
  if not p.failed then save(p,true) end
  W.refresh(p,true)
 end
 sessions[user]=nil plots[p.plot]=false
end
for i=1,R.players do plots[i]=false end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _,user in Players:GetPlayers() do task.spawn(join,user) end
game:BindToClose(function()
 closing=true
 for user in pairs(sessions) do task.spawn(leave,user) end
 while next(sessions) do task.wait(.1) end
end)
local function full(d) return #d.pens>=d.slots and #d.bag>=R.storage end
local function reject(p,msg) send(p,"Notice",msg) end
local function launch(p,id,token)
 local d,t=p.d,now()
 local lane=R.lane(p.plot)
 if token~=p.aim then return end
 if not p.aim or t>p.expire or not near(p,lane,2,6) or d.carry or full(d) or not d.owned[d.h] then
  stop(p) send(p,"Reset") return
 end
 local a=R.targets[id]
 local first=d.catches==0
 local function retry() send(p,"Retry","That one got away. Pick another!") end
 if not a or (first and a.owner~=p.plot) or (not first and a.owner) or (claims[id] or 0)>t then retry() return end
 local x,z=R.position(a,t)
 if R.required(a,x,z,lane)>d.range then retry() return end
 claims[id]=math.huge
 p.aim=nil
 local _,perfect=R.beat(t-math.clamp(p.user:GetNetworkPing(),0,.18))
 local v=R.reward(a.s,d.h,first,nil,perfect)
 v.discovered=not d.index[v.name]
 v.id=guid() v.x=x v.z=z v.lane=lane v.seed=math.random(1,999999) v.stitch=d.stitch
 v.special=not first and not d.special and (v.m>1 or v.k>=4 or v.luck>=6)
 if v.special then d.special=true end
 d.carry=v d.catches+=1
 d.index[v.name]=true d.sizes[R.sizes[v.k][1]]=true d.finishes[R.finishes[v.m][1]]=true
 local ok=save(p,false)
 claims[id]=ok and now()+4 or nil
 if not ok or p.leaving then return end
 if not root(p) or not p.frozen then send(p,"Reset") return end
 p.release=now()+18
 p.cool=now()+1
 refresh(p)
 remote:FireAllClients("Flight",p.user.UserId,id,{pet=v,untilTime=claims[id]})
 send(p,"Catch",v)
end
local function petAction(p,action,id,other)
 local d=p.d
 local plotX,z=R.plot(p.plot)
 local sell=action=="Sell"
 if sell and not near(p,47,5,13) or not sell and not near(p,plotX,z,12) then reject(p,sell and "Visit the Sell booth" or "Walk to your gate") return end
 local list,index,v
 if d.carry and d.carry.id==id then v=d.carry end
 for _,l in ipairs({d.pens,d.bag}) do
  for i,a in ipairs(l) do if a.id==id then list=l index=i v=a end end
 end
 if not v then return end
 local function remove()
  if list then table.remove(list,index) else d.carry=nil end
 end
 if action=="Lock" then if type(other)~="boolean" then return end v.locked=other
 elseif action=="Sell" then
  if v.locked or d.gym==0 and (v.first or list==d.pens and #d.pens==1) then reject(p,"Protected animal") return end
  if other~=v.income*30 then return end
  remove() d.cash+=v.income*30
 elseif action=="Store" and list~=d.bag then
  if #d.bag>=R.storage or d.gym==0 and (v.first or list==d.pens and #d.pens==1) then reject(p,"Storage full or first earner protected") return end
  remove() table.insert(d.bag,v)
 elseif action=="Place" and list~=d.pens then
  if #d.pens>=d.slots then
   local slot
   for i,a in ipairs(d.pens) do if a.id==other then slot=i end end
   if not slot or not list and #d.bag>=R.storage then reject(p,"Choose a pen animal to swap") return end
   remove() table.insert(d.bag,table.remove(d.pens,slot))
  else remove() end
  table.insert(d.pens,v)
  day(d)
  if v.s<=3 then d.daily.seen[tostring(v.s)]=true end
  if d.daily.seen["1"] and d.daily.seen["2"] and d.daily.seen["3"] then d.stitch=true end
 else return end
 local intro=action=="Place" and not d.placed
 if action=="Place" then d.placed=true end
 refresh(p,d.stitch)
 send(p,action=="Place" and "Placed" or "Managed",intro and "YOUR ANIMALS EARN WHILE YOU'RE AWAY!" or nil)
end
local limits={Boost=.12,Ready=.4,Throw=.2,Aim=.3}
local function request(user,action,id,other)
 local p=sessions[user]
 if not p or not p.d or p.leaving or p.failed or type(action)~="string" or #action>16 then return end
 local d,t=p.d,now()
 if action=="Stop" then
  if p.train or p.aim then stop(p) send(p,"Reset") end
  return
 end
 if action=="Done" then if p.release then p.release=nil stop(p) end return end
 if p.busy then
  if action=="Ready" then send(p,"State",p.welcome) end
  return
 end
 if not table.find({"Ready","Aim","Throw","Boost","Train","Dummy","Slots","Hat","Setting","Lock","Store","Sell","Place"},action) then return end
 if t-(p.last[action] or 0)<(limits[action] or .09) then return end
 p.last[action]=t
 if action=="Ready" then send(p,"State",p.welcome) p.welcome=nil return end
 if not root(p) then return end
 if action=="Throw" and type(id)=="number" and p.aim then launch(p,id,other) return end
 if action=="Boost" and p.train then p.boost=t+1.5 send(p,"Boost",p.boost) return end
 if p.train or p.aim or p.release then return end
 settle(p)
 local plotX,z=R.plot(p.plot)
 if action=="Aim" then
  local r=root(p)
  if d.carry or t<(p.cool or 0) or math.abs(r.Position.X)>23 or not near(p,r.Position.X,2,5) then send(p,"Reset") return end
  if full(d) then reject(p,"Pen and storage full. Sell an animal first.") return end
  p.aim=guid() p.expire=t+90
  r.CFrame=F(R.lane(p.plot),3.6,2) r.Anchored=true p.frozen=r
  send(p,"Aim",p.aim)
 elseif action=="Train" and d.gym>0 and not d.carry and near(p,plotX-8,z-8,4) then
  p.train=t p.phase=0 p.hit=false p.boost=0
  local part=root(p)
  part.CFrame=CFrame.lookAt(part.Position,V(plotX,part.Position.Y,z-8))
  send(p,"Train",t)
 elseif action=="Dummy" or action=="Slots" then
  local gym=action=="Dummy"
  if not near(p,plotX+(gym and 0 or 9),z+(gym and -8 or -5),9) or d.carry then return end
  local tier=gym and d.gym or d.slots
  if id~=tier then return end
  local nextTier=R.training[tier+1]
  if gym and not nextTier or not gym and tier>=R.limit then return end
  local cost=gym and nextTier[2] or R.price(tier)
  if d.cash<cost then reject(p,"Need "..R.money(cost)) return end
  d.cash-=cost
  if gym then d.gym+=1 else d.slots+=2 end
  refresh(p) send(p,"Bought")
 elseif action=="Hat" and type(id)=="number" and R.hats[id] then
  if not d.owned[id] then
   if not near(p,-47,5,13) then reject(p,"Visit the Hat Shop to buy") return end
   local cost=R.hats[id][2]
   if d.cash<cost then reject(p,"Need "..R.money(cost)) return end
   d.cash-=cost d.owned[id]=true
  end
  d.h=id A.wear(user.Character,d) send(p,"Managed")
 elseif action=="Setting" and type(id)=="string" and type(d.settings[id])=="boolean" then
  d.settings[id]=not d.settings[id] send(p,"Managed")
 elseif type(id)=="string" and (action=="Place" or action=="Lock" or action=="Sell" or action=="Store") then petAction(p,action,id,other) end
end
remote.OnServerEvent:Connect(request)
remote.Parent=Store
local boardTime=0
Run.Heartbeat:Connect(function()
 local t=now()
 local values={0,0,0}
 for _,p in pairs(sessions) do
  if p.d and not p.leaving and not p.busy and not p.failed then
   local d=p.d
   if p.spawned then
    local part=root(p)
    local plotX,z=R.plot(p.plot)
    local line=part and math.abs(part.Position.X)<22 and part.Position.Z>0 and part.Position.Z<=4.3
    local ring=near(p,plotX-8,z-8,3.2)
    if not p.train and not p.aim and not p.release and not d.carry then
     if line and not p.line then request(p.user,"Aim") end
     if ring and not p.ring and d.gym>0 then request(p.user,"Train") end
    end
    p.line=line p.ring=ring
   end
   if p.aim and t>p.expire or p.release and t>p.release then stop(p) p.release=nil send(p,"Reset") end
   if p.train then
    local plotX,z=R.plot(p.plot)
    if not near(p,plotX-8,z-8,4.6) then stop(p) send(p,"Reset")
    else
     p.phase+=math.min(.15,t-p.train)*(t<p.boost and 2 or 1)
     p.train=t
     if not p.hit and p.phase>=.45 then
      p.hit=true
      local before=R.nextZone(d.range)
      d.range+=R.training[d.gym][3]
      send(p,"Hit",before and before[2]<=d.range and before[1] or nil)
     end
     if p.phase>=R.period then p.phase-=R.period p.hit=false end
    end
   end
   if t-p.tick>=1 then settle(p) send(p) end
   if t-p.saved>=55 and not p.release and not p.aim then p.saved=t task.spawn(save,p,false) end
   if t>=boardTime then
    local count=0 for _ in pairs(d.index) do count+=1 end
    for i,n in ipairs({R.rate(d),d.cash,count}) do
     if n>=values[i] then
      values[i]=n
      W.boards[i].Text=({"TOP INCOME","RICHEST","MOST FOUND"})[i].."\n"..p.user.DisplayName.." • "..(i==3 and n or R.money(n))
     end
    end
   end
  end
 end
 if t>=boardTime then boardTime=t+3 end
end)
W.boards[4].Text="ANIMAL INDEX\n"..#R.species.." species"
W.boards[5].Text="DAILY • Place 3 Daisy Downs species\nWin pink stitches"
