-- Standalone Lua 5.2 smoke tests. Run from the repository root.
local R=dofile("src/Rules.lua")
dofile("tests/profiles.lua")
local Profiles=dofile("src/Profiles.lua")
for _,file in ipairs({"Rules","Art","Game.server","Play.client","Capture","Profiles"}) do
 assert(loadfile("src/"..file..".lua"))
end
assert(#R.hats==12 and #R.zones==15 and #R.mutations==12 and #R.sizes==7)
assert(R.money(10000)=="$10K" and R.money(2500)=="$2.5K")
assert(R.range(1,200)==35)
local areas={}
local species={}
for _,a in ipairs(R.targets) do
 areas[a.z]=true
 species[a.name]=true
 local x,d=R.position(a,25)
 local _,bonus=R.grade(a,x,d,25,{max=2000,h=1})
 assert(bonus==5)
 assert(select(2,R.grade(a,x+1,d,25,{max=2000,h=1}))==2)
 assert(select(2,R.grade(a,x,d+2,25,{max=2000,h=1}))==1)
 assert(not R.grade(a,x+50,d,25,{max=2000,h=1}))
 assert(select(2,R.grade(a,x,d,25,{max=math.sqrt(x*x+d*d),h=1}))==10)
end
for i,z in ipairs(R.zones) do
 assert(areas[i])
 for _,name in ipairs(z[5]) do assert(species[name],name) end
end
for h,pair in pairs(R.combos) do
 local name,title=next(pair)
 assert(species[name])
 assert(R.reward({name=name,z=1},h,1,"").combo==title)
end
for h,hat in ipairs(R.hats) do
 local s=R.shot(h,0,2,0,5000)
 assert(math.abs(s.d-hat[3])<0.001)
 local _,d,_,done=R.sample(s,s.flight+s.hover+0.25)
 assert(d==s.d and done)
 s.drop=0.4
 local _,drop,_,land=R.sample(s,s.flight*0.4+0.25)
 assert(math.abs(drop-0.4*d)<0.0001 and land)
end
-- Simulate server messages and ticks. Rendering and physics are stubbed.
local function signal()
 return {Connect=function(self,fn) self.fire=fn return {Disconnect=function() self.fire=nil end} end}
end
local time=0
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
local run={Heartbeat=signal(),IsStudio=function() return true end,IsRunning=function() return false end}
local remote
local state={}
local reveal
local function stub()
 return {CFrame=1,Triggered=signal(),Destroy=function() end,AddTag=function() end,SetAttribute=function() end,PivotTo=function() end}
end
local art={model=stub,block=stub,wear=stub,hat=stub,label=stub,animal=stub,color=stub}
local store={Rules=R,Art=art}
local env=setmetatable({
 typeof=type,UDim2={fromOffset=stub},UDim={new=stub},
 script={Parent={Profiles=Profiles}},
 game={BindToClose=function() end,GetService=function(_,name) return ({Players=players,RunService=run,ReplicatedStorage=store,
  HttpService={GenerateGUID=function() return tostring(math.random()) end}})[name] end},
 workspace={GetServerTimeNow=function() return time end},
 Instance={new=function(kind)
  if kind=="RemoteEvent" then
   remote={OnServerEvent=signal(),FireClient=function(_,user,action,data,b,c,d)
    if action=="state" then state[user]=data end
    if action=="land" then reveal=d end
   end}
   return remote
  end
  return stub()
 end},
 CFrame={new=function() return 1 end,Angles=function() return 1 end},Vector3={new=stub},
 task={wait=coroutine.yield,spawn=function(fn,...) fn(...) end},
 require=function(x) return x end
},{__index=_G})
math.clamp=function(n,a,b) return math.max(a,math.min(n,b)) end
dofile("tests/capture.lua")
local loop=coroutine.wrap(assert(loadfile("src/Game.server.lua","t",env)))
loop(1)
local function join(name)
 local u={Name=name,UserId=name,Parent=players,DisplayName=name,CharacterAdded=signal(),Character=stub()}
 u.Character.FindFirstChildOfClass=function() return {Health=100} end
 u.Character.WaitForChild=stub
 u.CharacterAppearanceLoaded=signal()
 u.Character.FindFirstChild=stub
 u.Character.FindFirstChild=function(_,name) if name=="HumanoidRootPart" then return u.root end end
 u.root={Position={X=0,Y=10,Z=14}}
 players.PlayerAdded.fire(u)
 return u
end
local user=join("Ada")
local other=join("Lin")
local s=state[user]
assert(s.x==state[other].x and s.plotX~=state[other].plotX and s.padX~=state[other].padX)
local function act(...)
 time=time+0.12
 remote.OnServerEvent.fire(user,...)
end
assert(not s.pad)
time=time+1
user.root.Position.Z=-2
run.Heartbeat.fire()
assert(s.pad)
act("equip",12)
act("equip",2)
assert(s.h==1 and s.cash==0)
local function toss(a)
 local s=state[user]
  time=time+1.5
 local x,d=R.position(a,time)
 for i=1,4 do
  local shot=R.shot(s.h,s.strength,2,x,d)
  x,d=R.position(a,time+0.12+shot.flight+0.25)
 end
 act("throw",x,d)
 time=time+R.shot(s.h,s.strength,2,x,d).flight+0.25
 run.Heartbeat.fire()
end
act("card",1)
assert(s.active==1)
act("throw",0,1)
time=time+2
run.Heartbeat.fire()
assert(s.cards[1]==2 and s.active==1)
toss(R.targets[3])
assert(reveal.new and reveal.pet==s.bag[1] and reveal.pet.luck>=10)
assert(s.index[reveal.pet.name]==1 and s.catches==1 and s.active==0 and s.cards[1]==2)
assert(#s.bag==1 and s.perfect==1 and s.rate==0)
act("place",1)
assert(s.rate>0 and s.pens["1"].h==1 and #s.bag==0)
for i=1,150 do time=time+1 loop(1) end
assert(s.cash>=500 and state[other].cash==0)
act("equip",2)
assert(s.h==2 and s.pens["1"].h==1)
act("pack",1)
assert(s.rate==0 and #s.bag==1)
act("place",1)
act("mode")
user.root.Position={X=-28,Y=9,Z=30}
run.Heartbeat.fire()
assert(s.training and s.xp==2)
for i=1,5 do
 act("practice")
 act("practice")
 time=time+.86
 run.Heartbeat.fire()
end
assert(s.xp==7 and s.base==26)
local cash=s.cash
act("upgrade",1)
assert(s.cash==cash)
s.cash=500
user.root.Position.X=-40
user.root.Position.Z=26
run.Heartbeat.fire()
act("upgrade",1)
act("upgrade",1)
assert(not s.training and s.cash==0 and s.gym==2 and s.charges==1)
user.root.Position={X=0,Y=10,Z=-2.8}
act("mode")
act("rainbow")
act("throw",0,10)
act("drop")
time=time+1
run.Heartbeat.fire()
assert(not s.rainbow and s.charges==0 and s.streak==0)
act("throw",0/0,1)
assert(#s.bag==0)
for i=151,R.bossInterval do
 time=time+1
 loop(1)
 if i==600 then assert(s.event~="") end
 if i==690 then assert(s.event=="") end
end
assert(s.boss==25)
local before=s.cash
local first=user
toss(R.boss)
assert(s.boss==20)
user=other
user.root.Position={X=state[other].padX,Y=10,Z=-2.8}
act("mode")
for i=1,4 do toss(R.boss) end
assert(state[other].boss==0 and s.boss==0)
assert(s.cash>before and state[other].cash>0)
user=first
local cow=R.shot(3,0,2,0,16)
cow.at=time
R.steer(cow,{{id=0,x=0,d=16,z=1}},{})
assert(cow.bendX and cow.bendD)

-- Simultaneous attempts on one spawn. The second throw cannot claim it.
time=time+6
local target=R.targets[3]
local x,d=R.position(target,time+.9)
remote.OnServerEvent.fire(first,"throw",x,d)
remote.OnServerEvent.fire(other,"throw",x,d)
local total=s.catches+state[other].catches
time=time+2
run.Heartbeat.fire()
assert(s.catches+state[other].catches==total+1)
time=time+6
s.owned=3
s.charges=1
act("rainbow")
act("triple")
local prior=s.catches
toss(R.targets[8])
assert(s.triple and not s.rainbow and s.catches>prior and s.catches<=prior+3)
s.owned=2
s.triple=false
local price=R.cardPrice(3,s.owned)
local wallet=s.cash
act("card",3)
assert(s.cash==wallet-price and s.active==3 and s.cards[3]==1)
act("card",3)
assert(s.active==0 and s.cash==wallet-price)
players.PlayerRemoving.fire(user)
local back=join("Ada")
assert(state[back].rate==s.rate and state[back].pens["1"].h==1 and state[back].h==2)
assert(state[back].xp>=7 and state[back].gym==2 and state[back].index.Cow>=1 and state[back].cards[3]==1)
players.PlayerRemoving.fire(back)
players.PlayerRemoving.fire(other)
loop(1)
print("PASS: syntax, targets, combos, arc, drop, grading, multiplayer, earnings, upgrades, training, events, co-op boss, steering")
