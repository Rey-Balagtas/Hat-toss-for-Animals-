local R=require(game.ReplicatedStorage.Rules)
local P=require(game.ServerScriptService.Profiles)
local t=100000
local store={}
local count=0
function store:UpdateAsync(key,fn)
 count+=1
 if self.down then error("outage") end
 local value=fn(self[key])
 if value then self[key]=value end
 if self.uncertain then self.uncertain=false error("reply lost") end
 return value
end
local api=P.new(R,store,function() return t end,function() end)
local d=api.load("player","A")
assert(d and not api.load("player","B"))
assert(R.range(4)==20 and R.range(9)==35)
local gift=R.reward(1,1,true)
assert(gift.income==3 and not gift.odds)
local v=R.reward(1,1,false,{6,4,2})
assert(v.odds==73 and v.income==24)
v.id="first"
d.carry=v d.catches=1
store.uncertain=true
assert(api.save("player","A",d,true))
d=api.load("player","B")
assert(d.carry.id=="first" and #d.pens==0)
d.pens={d.carry} d.carry=nil
assert(api.save("player","B",d,true))
t+=3600
store.uncertain=true
local joined,paid=api.load("player","C")
assert(paid==21600 and joined.cash==21600)
assert(api.load("player","C").cash==21600)
assert(not api.save("player","B",d,true))
store.down=true
assert(not api.save("player","C",joined,false))
assert(not api.load("other","D") and not store.other)
store.down=false
assert(api.save("player","C",joined,true))
t+=90000
assert(api.load("player","D").cash==21600+172800)
store.old={saved=t,version=1,data={cash=600,strength=20,slots=6,owned=2,h=2,catches=1,index={Rabbit=1},bag={},pens={["3"]={name="Rabbit",income=12,k=3,m=1,h=2}}}}
local old=api.load("old","O")
assert(old.cash==600 and R.rate(old)==12 and old.h==3 and old.legacy.pens["3"].name=="Rabbit")
assert(R.players==6)
for i=1,R.players do
 local a=R.targets[i]
 for n=1,50 do
  local x,z=R.position(a,n)
  assert(R.required(a,x,z,R.lane(i))==4)
 end
end
local sum=0
for i,luck in ipairs(R.multipliers) do
 sum+=R.luck[i]
 local normal=R.reward(18,8,false,{luck,6,3})
 local perfect=R.reward(18,8,false,{luck,6,3},true)
 assert(normal.luck==luck and not normal.perfect)
 assert(perfect.luck==R.multipliers[math.min(i+1,#R.multipliers)])
 assert(perfect.perfect==(i<#R.multipliers))
 assert(perfect.odds<=normal.odds and perfect.income==78400)
end
assert(math.abs(sum-100)<.0001 and select(2,R.beat(1.2)) and not select(2,R.beat(0)))
local oldData=P.fresh()
oldData.owned={true,false,true,false,true}
oldData.h=5
store.v2={version=2,saved=t,data=oldData}
local expanded=api.load("v2","X")
assert(#expanded.owned==#R.hats and expanded.owned[5] and not expanded.owned[8])
expanded.h=8 expanded.owned[8]=true
expanded.carry=R.reward(18,8,false,{20,6,3}) expanded.carry.id="dragon"
assert(api.save("v2","X",expanded,true))
local restored=api.load("v2","Y")
assert(restored.h==8 and restored.carry.s==18 and restored.carry.luck==20)
for s in ipairs(R.species) do
 local appears=false
 for _,a in ipairs(R.targets) do
  if a.s==s and not a.owner then
   assert(a.d<R.lastDepth and R.required(a,0,a.d,0)>=R.zone(s)[2])
   appears=true
  end
 end
 assert(appears)
end
return "Expanded save, nine luck tiers, 18 species, economy, migration, retries, session lease, offline, pending and tutorial reach passed"
