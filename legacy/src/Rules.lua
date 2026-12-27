local R = {}
R.deck=6
R.tiers={
 {"Common",0xE4FFF2},{"Uncommon",0x46FF8F},{"Rare",0x36C8FF},
 {"Epic",0xD88AFF},{"Legendary",0xFFB42F},{"Mythical",0xFF527F},{"Secret",0xFF344F},{"Divine",0xFFDD33}
}
R.reel={1,1.25,1.5,2,3,5}
function R.rollLuck()
 local n=math.random(100)
 return n<=45 and 1 or n<=70 and 1.25 or n<=85 and 1.5 or n<=95 and 2 or n<=99 and 3 or 5
end
R.bossInterval=1800
R.boss={id=-1,z=1,name="Primordial Dragon",x=0,d=19}
R.gym={x=-28,z=26,radius=7,pad=-40,period=0.82}
R.fov=65
-- Finish, price, XP per confirmed hit, tint
R.training={
 {"Wooden",0,1,0xDE8538},{"Stone",500,5,0x969CAB},
 {"Copper",5000,25,0xE66D39},{"Iron",50000,125,0x546688},
 {"Silver",500000,625,0xD3EAFF},{"Golden",2000000,3125,0xFFBA14},
 {"Diamond",5400000,15625,0x39EAFF},{"Rainbow",50000000,78125,0xFF52B8},
 {"Galaxy",500000000,390625,0x833FFF},{"Celestial",5000000000,1953125,0xFFF3A0}
}
R.threshold={ [0]=0 }
for i=1,240 do
 R.threshold[i]=R.threshold[i-1]+math.ceil(4*1.095^(i-1))
end
function R.progress(s)
 local level=0
 while R.threshold[level+1] and s.xp>=R.threshold[level+1] do level=level+1 end
 s.level=level
 s.base=25+math.floor(level+level*level/60)
 s.strength=(s.base-25)*20
end
function R.earn(s,points)
 if s.level==nil then R.progress(s) end
 local prior=s.level or 0
 s.xp=math.min(1e15,s.xp+points)
 R.progress(s)
 local charges=math.floor(s.level/10)-math.floor(prior/10)
 s.charges=s.charges+charges
 s.cards[2]=s.cards[2]+math.floor(s.level/5)-math.floor(prior/5)
end
-- name, price, range, luck, color
R.hats = {
 {"Starter Cap",0,25,1,0xF45545},{"Bucket Hat",500,40,1.2,0x39D4C0},
 {"Cowboy Hat",2500,60,1.5,0xBE7136},{"Top Hat",10000,85,2,0x393260},
 {"Viking Helmet",50000,120,3,0x92B6CE},{"Samurai Helmet",250000,170,4,0xC92252},
 {"Golden Crown",1e6,230,6,0xFFBB19},{"Volcano Fedora",1e7,320,10,0xFF5524},
 {"Angel Halo",1e8,450,15,0xFFE88A},{"Galaxy Hat",1e9,600,25,0x8851FF},
 {"Black Hole Crown",1e11,850,50,0x34235B},{"Crown of Creation",1e12,1200,100,0x3CFBE0}
}
-- name, far boundary, base income, turf, species
R.zones = {
 {"Grasslands",29,5,0x86D66A,{"Rabbit","Chicken","Cow","Sheep","Cat"}},
 {"Forest",47,19,0x47B079,{"Deer","Fox","Wolf","Bear","Horse"}},
 {"Savannah",68,74,0xF5C766,{"Lion","Elephant","Giraffe","Zebra"}},
 {"Desert",94,245,0xF4AE68,{"Camel","Scorpion","Cobra"}},
 {"Arctic",131,980,0xABEAFF,{"Penguin","Polar Bear","Mammoth"}},
 {"Jungle",185,4250,0x38B787,{"Gorilla","Tiger","Crocodile"}},
 {"Dinosaur Valley",247,21000,0x97BF58,{"T-Rex","Triceratops","Spinosaurus"}},
 {"Candy Kingdom",289,72000,0xFF96C8,{"Chocolate Bunny","Gummy Bear"}},
 {"Enchanted Forest",350,170000,0xAF93ED,{"Unicorn","Griffin","Fairy Deer"}},
 {"Volcano",427,530000,0xA15A54,{"Phoenix","Lava Dragon","Magma Beast"}},
 {"Underworld",510,1800000,0x633F71,{"Cerberus","Shadow Wolf"}},
 {"Heaven",648,7800000,0xD4F5F7,{"Pegasus","Angel Lion"}},
 {"Galaxy",765,85000000,0x6556AD,{"Space Whale","Alien Dragon"}},
 {"Void",940,970000000,0x39365F,{"Void Serpent","Dark Leviathan"}},
 {"Creation",1240,5e9,0x72EDC8,{"World Turtle","Primordial Dragon"}}
}
R.mutations = {
 {"Normal",1,0xFFFFFF},{"Shiny",1.5,0xEBFFBC},{"Golden",3,0xFFC21C},{"Diamond",5,0x71E7FF},
 {"Rainbow",10,0xFF80EE},{"Infernal",20,0xFF602A},{"Frozen",25,0x98BCFF},{"Toxic",35,0x92FF28},
 {"Galaxy",50,0x9663FF},{"Glitched",100,0xFF2F87},{"Celestial",250,0xFFFBB6},{"Divine",500,0xFEFEFF}
}
R.sizes = {{"Tiny",0.75,0.78},{"Normal",1,1},{"Big",1.5,1.18},{"Huge",3,1.38},
 {"Giant",5,1.58},{"Titanic",10,1.88},{"Colossal",25,2.2}}
R.combos = {
 [3]={Horse="Wild West Horse"},[4]={Rabbit="Magician's Rabbit"},[5]={Mammoth="Ancient Warrior"},
 [6]={Tiger="Shogun Tiger"},[7]={Lion="King of the Jungle"},[8]={["Lava Dragon"]="Magma Emperor"},
 [9]={Unicorn="Heavenly Unicorn"},[10]={["Space Whale"]="Cosmic Leviathan"},[11]={Cat="Void Cat"}
}
R.catalog={}
R.byName={}
for z,zone in ipairs(R.zones) do
 for i,name in ipairs(zone[5]) do
  local tier=math.min(8,1+math.floor((z-1)/2)+math.floor((i-1)*2/#zone[5]))
  local item={name=name,z=z,tier=tier}
  R.byName[name]=item
  table.insert(R.catalog,item)
 end
end
R.cards={{"Clover",2,100},{"Comet",5,650},{"Eclipse",10,2500}}
function R.cardPrice(n,owned)
 return math.floor(R.cards[n][3]*math.max(1,R.hats[owned][2]/500))
end
function R.money(n)
 for i,u in ipairs({"Q","T","B","M","K"}) do
  local k=1000^(6-i)
  if n>=k then return "$"..string.format("%.2f",n/k):gsub("%.?0+$","")..u end
 end
 return "$"..tostring(math.floor(n))
end
function R.range(h,strength)
 return math.min(1240,R.hats[h][3]+strength/20)
end
function R.radius(h)
 return 1.1+h*0.13+(({[5]=2,[8]=5,[11]=7,[12]=11})[h] or 0)
end
R.targets={}
R.unlock={}
for z,zone in ipairs(R.zones) do
 local near=z==1 and 7 or R.zones[z-1][2]
 local rows=z==1 and 3 or math.max(2,math.ceil((zone[2]-near)/21))
 R.unlock[z]=math.ceil(near+(zone[2]-near)/(2*rows))
 for row=1,rows do
  for col=-2,2 do
   local id=#R.targets+1
   local species=zone[5][1+(col+2+(row-1)*(#zone[5]==5 and 2 or 5))%#zone[5]]
   R.targets[id]={id=id,z=z,name=species,x=col*(z==1 and 6 or 10),
    d=near+(zone[2]-near)*(row-0.5)/rows}
  end
 end
end
function R.position(a,t)
 local phase=t*(0.49+0.07*(a.id%5))+a.id*2.4
 return a.x+math.sin(phase)*(a.z==1 and 1.9 or 3.8),a.d+math.cos(phase*0.71)*1.3
end
function R.valid(a,t,reach)
 local x,d=R.position(a,t)
 return R.unlock[a.z]<=reach and x*x+d*d<=reach*reach
end
function R.shot(h,strength,charge,x,d)
 local max=R.range(h,strength)
 local len=math.sqrt(x*x+d*d)
 local minimum=math.max(12.5,max*0.22)
 local dist=math.min(len,minimum+(max-minimum)*math.min(1,charge/1.2))
 local duration=(0.35+dist/(46+max*0.78))*(h==6 and 0.63 or 1)
 return {x=x*dist/len,d=d*dist/len,flight=duration,hover=h==9 and 0.65 or 0,h=h,max=max}
end
function R.sample(s,t)
 local f=math.min(1,math.max(0,t/s.flight))
 if s.drop then f=math.min(f,s.drop) end
 local fall=s.drop and s.drop*s.flight or s.flight+s.hover
 local down=math.min(1,math.max(0,(t-fall)/0.24))
 local curve=f*f*(3-2*f)
 return (s.fromX or 0)*(1-f)+s.x*f+(s.bendX or 0)*curve,(s.fromD or 0)*(1-f)+s.d*f+(s.bendD or 0)*curve,
  (4.6+R.deck*(1-f)+math.sin(f*math.pi)*5+f*2)*(1-down*down)+down*down*0.45,down>=1
end
function R.steer(s,targets,cool)
 local best=3.5
 local t=s.at+s.flight+0.24
 for _,a in ipairs(targets) do
  if R.unlock[a.z]<=s.max and math.abs(a.d-s.d)<6 and (cool[tostring(a.id)] or 0)<=t then
   local x,d=R.position(a,t)
   local r=math.sqrt((x-s.x)^2+(d-s.d)^2)
   if r<best and x*x+d*d<=s.max^2 then
    best=r
    s.bendX=(x-s.x)*0.8
    s.bendD=(d-s.d)*0.8
   end
  end
 end
end
function R.grade(a,x,d,t,s)
 local ax,ad=R.position(a,t)
 local dx,dz=x-ax,d-ad
 local scale=1+(a.z-1)*0.04
 local r=math.sqrt(dx*dx+dz*dz)/scale
 if r<=0.56 then
  return "PERFECT FIT!",math.sqrt(x*x+d*d)>=s.max*0.9 and 10 or 5,r
 elseif r<=1.16 then return "Head hit",2,r end
 if math.sqrt(dx*dx+(dz-scale)^2)<=R.radius(s.h)+scale or r<=R.radius(s.h)+0.6 then
  return "Body hit",1,r
 end
end
local thresholds={0.16,0.045,0.012,0.003,0.0009,0.00032,0.00012,0.00005,0.000018,0.000005,0.000001}
function R.distribution(h,luck,event)
 local sizes={0.10,0.67,0.16,0.05,0.016,0.0035,0.0005}
 if event=="Giant Invasion" then sizes={0,0,0,0,0.996,0.0035,0.0005} end
 local weights={}
 local below=0
 for i,p in ipairs(thresholds) do
  local cumulative=(1-p)^luck
  if i<3 and (h==7 or event=="Golden Rain") then cumulative=cumulative*0.65 end
  if i<5 and event=="Rainbow Rush" then cumulative=cumulative*0.88 end
  weights[i]=cumulative-below
  below=cumulative
 end
 weights[12]=1-below
 return weights,sizes
end
local function roll(weights)
 local value=math.random()
 for i,weight in ipairs(weights) do
  value=value-weight
  if value<0 then return i end
 end
 return #weights
end
function R.reward(a,h,bonus,event,card,reel,rainbow)
 local luck=R.hats[h][4]*bonus*(R.cards[card] and R.cards[card][2] or 1)*(reel or 1)
 local mutations,sizes=R.distribution(h,luck,event)
 if rainbow and event~="Giant Invasion" then sizes={0.02,0.39,0.31,0.16,0.08,0.032,0.008} end
 local m,k=roll(mutations),roll(sizes)
 local odds=math.max(1,math.floor(1/(mutations[m]*sizes[k])+0.5))
 local combo=R.combos[h] and R.combos[h][a.name]
 local income=math.floor(R.zones[a.z][3]*R.mutations[m][2]*R.sizes[k][2]*(combo and 3 or 1)+0.5)
 return {name=a.name,h=h,m=m,k=k,combo=combo,income=income,luck=luck,odds=odds,
  sizeOdds=math.floor(1/sizes[k]+0.5),mutationOdds=math.floor(1/mutations[m]+0.5)}
end
function R.title(p)
 return (p.k~=2 and R.sizes[p.k][1].." " or "")..(p.m~=1 and R.mutations[p.m][1].." " or "")..(p.combo or p.name)
end
return R
