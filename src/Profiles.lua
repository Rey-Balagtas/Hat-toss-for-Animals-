local Profiles={}
local catalog=require(game.ReplicatedStorage.Rules)
local function copy(v)
 if type(v)~="table" then return v end
 local t={}
 for k,x in pairs(v) do t[k]=copy(x) end
 return t
end
function Profiles.fresh()
 local owned=table.create(#catalog.hats,false)
 owned[1]=true
 return {cash=0,range=4,gym=0,h=1,owned=owned,slots=8,bag={},pens={},index={},sizes={},finishes={},catches=0,
 settings={Music=true,SFX=true,Reduced=false,Quick=true,Low=false},daily={day=0,seen={}}}
end
local function migrate(old,R)
 local d=Profiles.fresh()
 d.legacy=copy(old)
 d.cash=old.cash
 d.range=math.max(4,math.ceil((17+old.strength/20)/3))
 d.gym=math.min(4,old.gym or 1)
 d.slots=math.max(8,old.slots)
 d.catches=old.catches
 local hats={1,3,4,5}
 for i=1,old.owned do d.owned[hats[i] or 2]=true end
 d.h=hats[old.h] or 2
 local ids={Chicken=1,Rabbit=2,Cow=3,Wolf=4,Fox=5,Deer=6,Cat=7,Penguin=8,["Polar Bear"]=9,Sheep=10,Phoenix=11,Camel=12}
 local function add(p,list,id)
  local s=ids[p.name] or 4
  local v={name=p.combo or p.name,s=s,k=math.clamp(p.k-1,1,6),m=p.m==5 and 3 or p.m==3 and 2 or 1,h=hats[p.h] or 2,income=p.income,id=id}
  table.insert(list,v)
  d.index[R.species[s]]=true
  d.sizes[R.sizes[v.k][1]]=true
  d.finishes[R.finishes[v.m][1]]=true
 end
 for key,p in pairs(old.pens) do add(p,d.pens,"pen"..key) end
 for key,p in ipairs(old.bag) do add(p,d.bag,"bag"..key) end
 for name in pairs(old.index) do if ids[name] then d.index[R.species[ids[name]]]=true end end
 d.catches=math.max(d.catches,#d.pens+#d.bag)
 if d.catches==0 then d.gym=0 d.range=4 d.h=1 end
 return d
end
local function valid(d)
 if type(d)~="table" or type(d.cash)~="number" or d.cash<0 or type(d.settings)~="table" or type(d.owned)~="table" or not catalog.hats[d.h] or not d.owned[d.h]
  or d.range<4 or d.slots<8 or #d.pens>d.slots or #d.bag>30 then return false end
 local ids={}
 for _,list in ipairs({d.pens,d.bag,{d.carry}}) do
  for _,p in ipairs(list) do
   if ids[p.id] or not d.owned[p.h] or p.income<=0 or not catalog.species[p.s] or not catalog.hats[p.h] then return false end
   ids[p.id]=true
  end
 end
 return true
end
function Profiles.new(R,store,clock,pause)
 local memory={}
 local api={}
 local function update(key,fn)
  if not store then
   local v=fn(copy(memory[key]))
   if v then memory[key]=copy(v) end
   return v
  end
  for n=1,3 do
   local ok,v=pcall(function() return store:UpdateAsync(key,fn) end)
   if ok then return v end
   if n<3 then pause(2^(n-1)) end
  end
 end
 function api.load(key,token)
  local rec=update(key,function(old)
   local t=clock()
   if old then
    if old.version~=1 and old.version~=2 then return nil end
    if old.owner==token then return old end
    if old.owner and old.expires>t then return nil end
   end
   local d=old and (old.version==1 and migrate(old.data,R) or copy(old.data)) or Profiles.fresh()
   if not valid(d) then return nil end
   for i=1,#R.hats do if d.owned[i]==nil then d.owned[i]=false end end
   local seconds=old and math.clamp(t-old.saved,0,28800) or 0
   local offline=math.floor(seconds*R.rate(d)*.25)
   d.cash+=offline
   d.catches=math.max(d.catches,#d.pens+#d.bag+(d.carry and 1 or 0))
   return {version=2,data=d,saved=t,owner=token,expires=t+180,offline=offline,seconds=seconds}
  end)
  if rec then return copy(rec.data),rec.offline,rec.seconds end
 end
 function api.save(key,token,d,release)
  if not valid(d) then return false end
  local snapshot,t=copy(d),clock()
  local rec=update(key,function(old)
   if not old or old.version~=2 then return nil end
   if release and old.closed==token then return old end
   if old.owner~=token then return nil end
   local v={version=2,data=snapshot,saved=t}
   if release then v.closed=token else v.owner=token v.expires=clock()+180 end
   return v
  end)
  return rec~=nil
 end
 return api
end
return Profiles
