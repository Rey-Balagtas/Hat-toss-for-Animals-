-- Only whitelisted progress crosses sessions. All store mutations use a per-join token.
local Profiles={}
local fields={"xp","gym","base","charges","cash","owned","h","strength","perfect","slots","bag","pens","book","index","cards","active","catches"}
local function copy(v)
 if type(v)~="table" then return v end
 local result={}
 for key,item in pairs(v) do result[key]=copy(item) end
 return result
end
local function snapshot(s)
 local data={}
 for _,key in ipairs(fields) do data[key]=copy(s[key]) end
 return data
end
function Profiles.fresh()
 return {xp=0,gym=1,base=25,charges=0,cash=0,owned=1,h=1,strength=0,perfect=0,slots=6,bag={},pens={},book={},index={},
  cards={2,0,0},active=0,catches=0}
end
local function integer(v,low,high)
 return type(v)=="number" and v>=low and v<=high and v%1==0
end
local function valid(s,R)
 if type(s)~="table" or not integer(s.cash,0,1e30) or not integer(s.owned,1,#R.hats)
  or not integer(s.h,1,s.owned) or not integer(s.slots,6,12) or not integer(s.strength,0,24000)
  or not integer(s.perfect,0,1e12) or not integer(s.catches,0,1e12) or not integer(s.active,0,3) then return false end
 if s.xp~=nil and (not integer(s.xp,0,1e15) or not integer(s.gym,1,#R.training) or not integer(s.charges,0,1e12)) then return false end
 for _,field in ipairs({"cards","index","book","bag","pens"}) do
  if type(s[field])~="table" then return false end
 end
 for i=1,3 do if not integer(s.cards[i],0,1e12) then return false end end
 for name,count in pairs(s.index) do if not R.byName[name] or not integer(count,1,1e12) then return false end end
 local function pet(v)
  return type(v)=="table" and R.byName[v.name] and integer(v.h,1,s.owned)
   and integer(v.m,1,#R.mutations) and integer(v.k,1,#R.sizes) and integer(v.income,1,1e24)
   and (v.combo==nil or type(v.combo)=="string")
 end
 local count=0
 for i,v in pairs(s.bag) do
  if not integer(i,1,30) or not pet(v) then return false end
  count=count+1
 end
 for i=1,count do if not s.bag[i] then return false end end
 for key,v in pairs(s.pens) do
  if type(key)~="string" or not integer(tonumber(key),1,s.slots) or tostring(tonumber(key))~=key or not pet(v) then return false end
 end
 return true
end
function Profiles.new(R,store,clock,pause)
 local memory={}
 local api={localOnly=not store}
 local function update(key,transform)
  if not store then
   local value=transform(memory[key])
   if value then memory[key]=copy(value) end
   return value
  end
  for attempt=1,3 do
   local ok,result=pcall(function() return store:UpdateAsync(key,transform) end)
   if ok then return result end
   if attempt<3 then pause(2^(attempt-1)) end
  end
  return nil,"unavailable"
 end
 function api.load(key,token)
  local record,reason=update(key,function(old)
   local t=clock()
   if old then
    if old.version~=1 or not valid(old.data,R) or not integer(old.saved,0,1e12) then return nil end
    if old.owner==token then return old end
    if old.owner and (not integer(old.expires,0,1e12) or old.expires>t) then return nil end
   end
   local data=old and snapshot(old.data) or Profiles.fresh()
   if not data.xp then
    data.xp=R.threshold[math.ceil(data.strength/20)]
    data.gym,data.charges=1,0
   end
   R.progress(data)
   local seconds=old and math.min(8*3600,math.max(0,t-old.saved)) or 0
   local rate=0
   for _,pet in pairs(data.pens) do rate=rate+pet.income end
   local offline=math.floor(seconds*rate*0.25)
   data.cash=data.cash+offline
   return {version=1,data=data,saved=t,owner=token,expires=t+180,offline=offline}
  end)
  if not record then return nil,reason or "locked or invalid" end
  return snapshot(record.data),record.offline
 end
 function api.save(key,token,s,release)
  local data=snapshot(s)
  if not valid(data,R) then return false,"invalid" end
  local saved=clock()
  local record,reason=update(key,function(old)
   if not old or old.version~=1 then return nil end
   if release and old.closed==token then return old end
   if old.owner~=token then return nil end
   local new={version=1,data=data,saved=saved}
   if release then new.closed=token else new.owner=token new.expires=clock()+180 end
   return new
  end)
  if record then return true end
  return false,reason or "lost session"
 end
 return api
end
return Profiles
