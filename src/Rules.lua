local R={players=6,storage=30,limit=16,period=.95}
R.hats={
 {"Star Cap",0,"STARSPIN!",0x43FBFF,0xF6303E},
 {"Straw Skimmer",250,"SUN SKIP!",0x94EF58,0xFFD259},
 {"Bucket Hat",1500,"SPLASH LOOP!",0x56DBFF,0x20A1ED},
 {"Cowboy Hat",9000,"BRIM LASSO!",0xFFD844,0xAD5929},
 {"Midnight Topper",45000,"GRAND FINALE!",0xE38BFF,0x382568},
 {"Frog Hood",85000,"LILY LEAP!",0xABFF65,0x30BD85},
 {"Comet Visor",185000,"COMET DASH!",0x71FBFF,0x3155DA},
 {"Solar Crown",420000,"SUNBURST!",0xFFF782,0xFF902C}
}
R.training={{"Wood",1,1,0xB96730},{"Copper",350,2,0xEB784D},{"Steel",3500,4,0x8299B6},{"Crystal",28000,8,0x46F7FF}}
R.zones={{"Daisy Downs",4,10,0x99E354},{"Maple Market",27,84,0x4CBE61},{"Glacier Bay",65,198,0xB0F1FF},{"Cloud Canyon",120,362,0xCBAFFF},{"Sunset Isles",149,450,0xFFB659}}
R.species={"Sun Chick","Cotton Bunny","Dapple Calf","Acorn Pup","Red Fox","Moss Stag","Snow Puff","Ice Penguin","Polar Cub","Sky Lamb","Star Crane","Moon Alpaca","Honey Bee","Cinnamon Cat","Frost Seal","Rose Axolotl","Mango Toucan","Sun Dragon"}
function R.zone(s) return R.zones[s<=12 and math.ceil(s/3) or s-12<=3 and s-12 or 5] end
R.base={2,4,8,12,20,34,50,80,135,190,280,450,9,44,160,590,740,980}
R.sizes={{"Normal",1,1,0xFFFFFF},{"Big",1.5,1.3,0x94FF54},{"Large",2,1.64,0x39EDFF},{"Huge",3,2.06,0xCD69FF},{"Massive",5,2.48,0xFF9C39},{"Gigantic",8,3,0xFF49AC}}
R.finishes={{"Plain",1},{"Gold",4},{"Rainbow",10}}
R.multipliers={1,2,3,4,5,6,8,12,20}
R.luck={46,24,14,7,4,2.5,1.5,.8,.2}
function R.beat(t)
 local phase=(t%2.4)/2.4
 return phase,math.abs(phase-.5)<=.14
end
R.sizeWeights={70,18,8,3,.9,.1}
R.finishWeights={96,3.8,.2}
function R.money(n)
 for i,u in ipairs({"T","B","M","K"}) do
  local k=1000^(5-i)
  if n>=k then return "$"..string.format("%.2f",n/k):gsub("%.?0+$","")..u end
 end
 return "$"..math.floor(n)
end
function R.range(r) return 8+3*r end
function R.price(slots) return 21400*2^math.floor((slots-8)/2) end
function R.nextZone(r)
 for _,z in ipairs(R.zones) do if r<z[2] then return z end end
end
function R.plot(i)
 return (i-(R.players+1)/2)*28,66
end
function R.lane(i) return (i-(R.players+1)/2)*5 end
R.targets={}
local function target(s,x,d,owner)
 table.insert(R.targets,{s=s,x=x,d=d,owner=owner,id=#R.targets+1})
end
for i=1,R.players do target(1,R.lane(i),14,i) end
for s,d in ipairs({15,27,48,85,112,150,200,248,304,364,396,429}) do
 for j=-2,2 do target(s,10*j,d) end
end
for j,d in ipairs({13,26,44,61,76,94,107,128,145,166,185,208,225,243,266,284,308,332,350,369,391,409,428}) do
 for k=1,3 do target((d<84 and 0 or d<198 and 3 or d<362 and 6 or 9)+k,nil,d) end
end
-- Keep the existing shared field IDs stable. Each beginner sees their own trio.
for i=1,R.players do
 target(2,R.lane(i)-8,13,i)
 target(3,R.lane(i)+8,13,i)
end
R.lastDepth=550
for i,d in ipairs({64,176,337,464,497,533}) do
 for j=-1,1 do target(12+i,22*j,d) end
 target(12+i,nil,d+7)
end
function R.position(a,t)
 if a.x then return a.x+math.sin(t+a.id)*1.25,a.d+math.cos(t*.7+a.id)*.8 end
 local f=(t*.035+a.id/3+math.floor(a.id/3)*.134)%1
 return (f-.5)*100*(a.id%2==0 and 1 or -1),a.d+math.sin(f*12+a.id)*2
end
function R.required(a,x,d,lane)
 return math.max(R.zone(a.s)[2],math.ceil((math.sqrt((x-lane)^2+d*d)-8)/3))
end
function R.weights(base,l)
 local w,total={},0
 for i,b in ipairs(base) do w[i]=b*(i==1 and 1 or l) total+=w[i] end
 for i,b in ipairs(w) do w[i]=b/total end
 return w
end
local function pick(w)
 local x=math.random()
 for i,b in ipairs(w) do x-=b if x<0 then return i end end
 return #w
end
function R.reward(s,h,first,roll,perfect)
 local base=first and 1 or roll and assert(table.find(R.multipliers,roll[1])) or pick(R.weights(R.luck,1))
 local bonus=perfect and not first and base<#R.multipliers
 local l=R.multipliers[bonus and base+1 or base]
 local sizes,fin=R.weights(R.sizeWeights,l),R.weights(R.finishWeights,l)
 local k=first and 2 or roll and roll[2] or pick(sizes)
 local m=first and 1 or roll and roll[3] or pick(fin)
 local p={name=R.species[s],s=s,h=h,k=k,m=m,luck=l,perfect=bonus==true,income=R.base[s]*R.sizes[k][2]*R.finishes[m][2],first=first}
 if not first then p.odds=math.floor(.5+1/(sizes[k]*fin[m])) end
 return p
end
function R.title(p) return R.sizes[p.k][1].." "..R.finishes[p.m][1].." "..p.name end
function R.rate(d)
 local n=0
 for _,p in ipairs(d.pens) do n+=p.income end
 return n
end
function R.step(d)
 if d.carry then return "PLACE YOUR "..string.upper(d.carry.name).."!" end
 if d.catches==0 then return "CATCH YOUR FIRST ANIMAL!" end
 if d.gym==0 then return "BUY WOOD • $1" end
 if d.range<9 then return "TRAIN YOUR THROW!" end
 if d.catches==1 then return "THROW AGAIN!" end
 return ""
end
return R
