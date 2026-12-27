local Profiles=dofile("src/Profiles.lua")
local R=dofile("src/Rules.lua")
local now=100000
local saved={}
local attempts=0
local fail,uncertain=false,false
local store={}
function store:UpdateAsync(key,fn)
 attempts=attempts+1
 if fail then error("injected outage") end
 local v=fn(saved[key])
 if v then saved[key]=v end
 if uncertain then uncertain=false error("injected lost response") end
 return v
end
local api=Profiles.new(R,store,function() return now end,function() end)

local old=Profiles.fresh()
old.xp,old.base,old.gym,old.charges=nil,nil,nil,nil
old.strength=180
saved.legacy={version=1,data=old,saved=now}
local migrated=assert(api.load("legacy","A"))
assert(migrated.xp>0 and migrated.base>=34 and migrated.gym==1 and migrated.charges==0)
migrated.gym=7
migrated.charges=3
R.earn(migrated,15625)
assert(api.save("legacy","A",migrated,true))
local again=assert(api.load("legacy","B"))
assert(again.gym==7 and again.base==migrated.base and again.charges==migrated.charges and again.xp==migrated.xp)
local zoo,offline=api.load("z","A")
assert(zoo.cash==0 and offline==0)
zoo.cash=125
zoo.pens["1"]={name="Cow",k=2,m=1,h=1,income=5}
zoo.bag[1]={name="Rabbit",k=2,m=1,h=1,income=9999}
zoo.index.Cow=1
zoo.cards[1]=4
zoo.cool={["55"]=10}
assert(api.save("z","A",zoo,false))
assert(not api.load("z","B"))
now=now+60
assert(api.save("z","A",zoo,true))
now=now+100
uncertain=true
local restored,earned=api.load("z","B")
assert(earned==125 and restored.cash==250 and not restored.cool)
assert(restored.cards[1]==4 and restored.index.Cow==1 and restored.bag[1].name=="Rabbit")
assert(not api.save("z","A",zoo,false))
now=now+99999
local renewed,cap=api.load("z","C")
assert(cap==36000 and renewed.cash==36250)
assert(not api.save("z","B",restored,true))
renewed.cash=0/0
assert(not api.save("z","C",renewed,false))
assert(saved.z.data.cash==36250)
saved.corrupt={version=1,data={cash=100}}
assert(not api.load("corrupt","C") and saved.corrupt.data.cash==100)
saved.future={version=2}
assert(not api.load("future","D") and saved.future.version==2)
fail=true
local n=attempts
assert(not api.load("z","E") and attempts-n==3)
assert(saved.z.data.cash==36250)
local practice=Profiles.new(R,nil,function() return now end)
local test=practice.load("z","test")
assert(practice.localOnly and test.cash==0)
assert(practice.save("z","test",test,true) and saved.z.data.cash==36250)
for _,event in ipairs({"","Golden Rain","Giant Invasion","Rainbow Rush"}) do
 for h,hat in ipairs(R.hats) do
  for _,boost in ipairs({1,10,100}) do
   local m,k=R.distribution(h,hat[4]*boost,event)
   for _,dist in ipairs({m,k}) do
    local total=0
    for _,weight in ipairs(dist) do assert(weight>=0) total=total+weight end
    assert(math.abs(total-1)<1e-10)
   end
   local pet=R.reward(R.targets[1],h,boost,event)
   assert(pet.odds==math.max(1,math.floor(1/(m[pet.m]*k[pet.k])+0.5)))
  end
 end
end
print("PASS: leases, stale writes, outages, validation, studio isolation, offline cap, retry idempotency, reward odds")
