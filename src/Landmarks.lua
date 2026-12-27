-- Course proportions and colour sequence based on the supplied 0:02.3 fly-through.
-- Each band ends at a depth in studs. Keep all target rows on the same -9 plane.
local A=require(game.ReplicatedStorage.Art)
local R=require(game.ReplicatedStorage.Rules)
local V,F,B=Vector3.new,CFrame.new,CFrame.Angles
local rng=Random.new(8761)
local bands={
 {42,0x57EE1D,0x8D492C,0x56ED15,"orchard"},
 {84,0x72EEC2,0x538057,0x79F4B6,"birch"},
 {122,0xFFD2DB,0xB26044,0xFFABC6,"blossom"},
 {162,0xFFE092,0xC77A42,0xFFDB75,"dunes"},
 {198,0xC6E461,0x9E6137,0xC2EA48,"grove"},
 {238,0xE3ECFF,0x60618A,0xE7ECFF,"frost"},
 {280,0x8EE0FF,0x3361AD,0x66D5FF,"ice"},
 {322,0x42B1E6,0x2852A7,0x33BEFF,"reef"},
 {362,0x407BD3,0x243CA0,0x298AFF,"deep"},
 {406,0xCDACFF,0x574287,0xB687FF,"crystal"},
 {450,0x743E66,0x392947,0xA36BF1,"dusk"},
 {498,0xFCC2A3,0xCE7044,0xFF9671,"sunset"},
 {R.lastDepth,0xFFE086,0x996342,0xFFD640,"gold"},
}
local function part(m,cf,w,h,d,c,face,glow)
 local p=A.block(m,V(w,h,d),cf.Position,c,false,glow)
 p.CFrame=cf
 if face then p:SetAttribute("StudFace",face) end
 return p
end
local function ground(m,cf,w,d,c)
 local p=part(m,cf*F(0,-1,0),w,2,d,c,"Top")
 p.TopSurface=Enum.SurfaceType.Studs p.CanCollide=true p.CanQuery=true
 return p
end
local function tree(m,cf,style,s)
 local trunk=style=="birch" and 0xFFF2D7 or 0x89502A
 part(m,cf*F(0,2.3*s,0),.96*s,4.6*s,.96*s,trunk)
 if style=="dunes" or style=="sunset" or style=="gold" then
  for j=1,6 do
   local a=cf*F(0,4.7*s,0)*B(0,j*math.pi/3,0)
   part(m,a*B(.35,0,0)*F(0,0,s*1.56),1.36*s,.48*s,3.65*s,j%2==0 and 0x47CF49 or 0x19A942,"Top")
  end
 elseif style=="frost" or style=="ice" or style=="grove" then
  for j=0,3 do
   local w=(5-j)*s
   part(m,cf*F(0,(2.6+j*1.15)*s,0),w,1.28*s,w,j==3 and style~="grove" and 0xF2FFFF or 0x26AE77,"Top")
  end
 else
  local color=style=="blossom" and 0xFFACE0 or style=="birch" and 0xA4DF48 or style=="crystal" and 0xDEBAFF or 0x39C73D
  for j,w in {4.1,5.8,4.25,2.45} do
   part(m,cf*F(0,(2.94+j*1.13)*s,0),s*w,s*1.28,s*w,color,"Top")
  end
 end
end
local function sprig(m,cf,c)
 for k=-1,1 do
  part(m,cf*B(0,.45*k,-k*.58)*F(0,.65,0),.55,1.5,.52,k==0 and 0x5FCC2D or 0x38A829)
 end
 part(m,cf*F(0,1.58,0),1.15,.48,.55,c)
 part(m,cf*F(0,1.57,0),.55,.53,1.15,c)
end
local function edgeProp(m,cf,style,index)
 if style=="reef" or style=="deep" then
  local coral=index%2==0 and 0xFF8966 or 0x21CE86
  for j=-1,1 do
   part(m,cf*F(j,1.7,0)*B(0,0,-.32*j),.8,3.8-math.abs(j),.8,coral)
  end
  if index%2==0 then
   local chest=cf*F(0,0,3)*B(0,1.1,0)
   part(m,chest*F(0,1,0),3.2,2,1.9,0xAA5022)
   for _,x in {-1,1} do part(m,chest*F(x,1,0),.28,2.13,2.03,0xFFD03E) end
   part(m,chest*F(0,1,1),.58,.68,.24,0xFFCE29)
  end
 elseif style=="crystal" or style=="dusk" or style=="ice" then
  for j=-1,1 do
   part(m,cf*F(j*1.2,1.5,0)*B(0,.52,-.38*j),1,4.8-math.abs(j)*2,1,style=="ice" and 0xB9FAFF or 0xE083FF,nil,true)
  end
 else
  tree(m,cf,style,.83)
  sprig(m,cf*F(0,0,2.2),index%2==0 and 0xFF4141 or 0xFFF554)
 end
end
-- The wall's local +Z faces into the lane. Separate lips leave a ragged grass edge.
local function wall(m,cf,length,soil,grass,style,high)
 local h=high and 24 or 23
 local body=part(m,cf*F(0,h/2,-3.5),length,h,7,soil,"Back")
 body.Name="Cliff"
 for i=0,2 do
  local ledge=part(m,cf*F(0,h+2+i*4,-2.5-i*5),length,4,6,grass,"Back")
  ledge.TopSurface=Enum.SurfaceType.Studs
 end
 local n=math.ceil(length/3.6)
 for j=1,n do
  local x=length*((j-.5)/n-.5)
  local drop=rng:NextInteger(2,8)
  part(m,cf*F(x,h-drop*.5,.27),length/n+.01,drop,.45,grass,"Back")
 end
 local count=math.max(1,math.floor(length/14))
 for j=1,count do
  local x=((j-.5)/count-.5)*length
  local kind=style
  if style=="deep" or style=="reef" then kind="dunes" end
  tree(m,cf*F(x,h+12,-12)*B(0,rng:NextNumber(-.48,.48),0),kind,rng:NextNumber(.82,1.28))
  sprig(m,cf*F(x+2,h+4,-1.7),j%2==1 and 0xFFF2E6 or 0xFF4576)
 end
end
local function portal(m,cf,width)
 -- A double-width opening serves two neighboring migration rows.
 part(m,cf*F(0,3.55,.12),width,7.1,.16,0xACEEFF).Name="TunnelFrame"
 part(m,cf*F(0,3.07,.24),width-1.5,6.14,.15,0x100F23)
 part(m,cf*F(0,6.21,.24),width-3.3,.85,.17,0x100F23)
end
local function course(field)
 local start=0
 local rows={}
 local seen={}
 for _,a in R.targets do
  if not a.x and not seen[a.d] then table.insert(rows,a.d) seen[a.d]=true end
 end
 table.sort(rows)
 local tunnels={}
 for _,d in rows do
  local last=tunnels[#tunnels]
  if last and d-last[2]<8 then last[2]=d else table.insert(tunnels,{d,d}) end
 end
 for i,b in bands do
  local stop,floor,soil,trim,style=table.unpack(b)
  local depth=stop-start
  local mid=-(start+stop)*.5
  local m=A.model(field,string.format("%02d_%s",i,style))
  ground(m,F(0,-9,mid),112,depth,floor).Name="CourseFloor"
  part(m,F(0,-8.94,-stop),112,.12,.52,0xF9FFFF,nil,true).Name="Boundary"
  for _,s in {-1,1} do
   local cf=F(s*56,-9,mid)*B(0,-s*math.pi/2,0)
   wall(m,cf,depth,soil,trim,style)
   for _,span in tunnels do
    local d=(span[1]+span[2])/2
    if d>=start and d<stop then portal(m,cf*F(s*(-d-mid),0,0),6.6+span[2]-span[1]) end
   end
   for j=-1,1,2 do
    local x=j*depth*.25
    local variant=style=="orchard" and j==-s and "blossom" or style
    edgeProp(m,cf*F(x,0,2.6),variant,i+j+s)
   end
  end
  start=stop
 end
 -- Continue the perspective past the last catch without adding unreachable targets.
 local vista=A.model(field,"DistantCourse")
 for i=1,15 do
  local b=bands[(i+3)%#bands+1]
  local z=-R.lastDepth-32-(i-1)*64
  part(vista,F(0,-10,z),112,2,64,b[2])
  part(vista,F(0,-8.94,z-32),112,.12,.6,0xFFFFFF,nil,true)
  for _,side in {-1,1} do
   part(vista,F(side*60,2,z),8,22,64,b[3])
   part(vista,F(side*61,16,z),11,8,64,b[4])
   part(vista,F(side*66,23,z),10,7,64,b[4])
   for j=-1,1 do part(vista,F(side*56,12,z+j*19),1,8+j*2,8,b[4]) end
   local x=side*67
   part(vista,F(x,29,z),1.7,6,1.7,0x925131)
   part(vista,F(x,33,z),6,5,6,0x47C83C)
  end
 end
 local endWall=part(vista,F(0,22,-R.lastDepth-964),112,64,8,0x19132D)
 endWall.Name="Horizon"
end
local function yard(plaza)
 local m=A.model(plaza,"Courtyard")
 ground(m,F(0,0,65),180,130,0x59EB16)
 for _,s in {-1,1} do
  wall(m,F(90*s,0,65)*B(0,-s*math.pi/2,0),130,0x914D2E,0x52EE0B,"orchard",true)
  wall(m,F(73*s,0,0),34,0x914D2E,0x52EE0B,"orchard",true)
  local edge=part(m,F(90.5*s,12,65),1,30,130,0x824B2D)
  edge.CanCollide=true edge.Transparency=1
 end
 wall(m,F(0,0,130)*B(0,math.pi,0),180,0x914D2E,0x52EE0B,"orchard",true)
 local endStop=part(m,F(0,12,130.5),180,30,1,0x824B2D)
 endStop.CanCollide=true endStop.Transparency=1
 part(m,F(0,-5,1),112,9.95,2,0xD29B42,"Front")
 for j=0,2 do
  for k=-12,11 do
   local p=part(m,F((k+.5)*2,.13,1+j*2),2,.26,2,(j+k)%2==0 and 0xFFD23F or 0xFFA50D)
   p.TopSurface=Enum.SurfaceType.Studs p.CanCollide=true
  end
 end
 part(m,F(0,.24,6),48,.23,.52,0xFFFFFF,nil,true).Name="LaunchLine"
end
return function(plaza,field)
 yard(plaza)
 course(field)
end
