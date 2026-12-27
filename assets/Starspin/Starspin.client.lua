-- Hat Throw for Animals | Starspin | standalone local cinematic, no economy or remotes.
-- Insert the model under StarterPlayer > StarterPlayerScripts. Press Play and use the replay button.
-- After importing Starspin.wav into your experience, put its numeric audio asset ID below.
local AUDIO_ID = 0
local SECONDS = 10
local S,C,P,abs,exp,sqrt = math.sin,math.cos,math.pi,math.abs,math.exp,math.sqrt
local function clamp(a) return math.max(0,math.min(1,a)) end
local function ramp(a,b,x) return clamp((x-a)/(b-a)) end
local function smooth(a,b,x) local k=ramp(a,b,x) return k*k*(3-2*k) end
local function mix(a,b,k) return a+(b-a)*k end
local function xyz(x,y,z) return {x,y,z} end
local function plus(a,b) return {a[1]+b[1],a[2]+b[2],a[3]+b[3]} end
local function mul(a,k) return {a[1]*k,a[2]*k,a[3]*k} end
local function lerp(a,b,k) return plus(a,mul(plus(b,mul(a,-1)),k)) end
local function cross(a,b) return {a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1]} end
local function norm(a) return sqrt(a[1]^2+a[2]^2+a[3]^2) end
local function unit(a) return mul(a,1/math.max(.00001,norm(a))) end
local X,Y,Z,O=xyz(1,0,0),xyz(0,1,0),xyz(0,0,1),xyz(0,0,0)
local function basis(p,x,y,z,k) return {p,x,y,z,k or 1} end
local function turn(p,ay,ax,az,k)
    local a,b,d,e,f,g=C(ay or 0),S(ay or 0),C(ax or 0),S(ax or 0),C(az or 0),S(az or 0)
    return basis(p,{a*f+b*e*g,d*g,-b*f+a*e*g},{-a*g+b*e*f,d*f,b*g+a*e*f},{b*d,-e,a*d},k)
end
local W=turn(O)
local function rotate(m,p) return plus(plus(mul(m[2],p[1]),mul(m[3],p[2])),mul(m[4],p[3])) end
local function point(m,p) return plus(m[1],mul(rotate(m,p),m[5])) end
local function compose(m,t)
    return basis(point(m,t[1]),rotate(m,t[2]),rotate(m,t[3]),rotate(m,t[4]),m[5]*t[5])
end
local function sub(m,x,y,z,a,b,c,k) return compose(m,turn({x,y,z},a,b,c,k)) end
local function bez(a,b,c,d,u)
    local j=1-u
    return plus(plus(mul(a,j^3),mul(b,3*u*j*j)),plus(mul(c,3*j*u*u),mul(d,u^3)))
end
local emit,look,overlay
local function part(m,t,col,x,y,z,w,h,d,glow,round)
    emit(t,col,point(m,{x,y,z}),m[2],m[3],m[4],w*m[5],h*m[5],d*m[5],glow or 0,round or .08)
end
local function box(m,col,x,y,z,w,h,d,g,r) part(m,0,col,x,y,z,w,h,d,g,r) end
local function ball(m,col,x,y,z,w,h,d,g) part(m,1,col,x,y,z,w,h,d,g,0) end
local function disc(m,col,x,y,z,w,h,d,g) part(m,2,col,x,y,z,w,h,d,g,.04) end
local function link(a,b,w,col,g,d)
    local v=plus(b,mul(a,-1))
    local y=unit(v)
    local x=unit(cross(y,abs(y[3])>.95 and X or Z))
    local m=basis(lerp(a,b,.5),x,y,cross(x,y))
    box(m,col,0,0,0,w,norm(v)+w*.18,d or w,g,.12)
end
local navy,blue,ice,white,red,dark,gold,lemon,orange=0x152040,0x1965e8,0x26f6f3,0xfffef1,0xff2739,0x9c1034,0xffba12,0xffef58,0xf87312
local function spark(m,x,y,z,r,col,g)
    local n=sub(m,x,y,z,0,0,.785)
    box(n,col,0,0,0,r*.21,r*.99,r*.18,g)
    box(n,col,0,0,0,r*.99,r*.21,r*.18,g)
    box(m,col,x,y,z,r*.18,r*1.55,r*.18,g)
    box(m,col,x,y,z,r*1.03,r*.18,r*.18,g)
end
local function cap(m,t)
    -- A full crown, floating star pin, layered bill, button, sweatband, back tab and contrast seam.
    ball(m,red,0,.32,0,2.08,1.45,2.06)
    disc(m,dark,0,.095,0,2.05,.22,2.05)
    disc(m,red,0,.24,0,2.09,.34,2.09)
    disc(m,gold,0,.035,0,2.08,.065,2.08,.14)
    local bill=sub(m,0,.045,.88,0,.065)
    disc(bill,dark,0,-.06,.14,2.07,.13,1.62)
    disc(bill,gold,0,0,.14,2.08,.085,1.65,.09)
    disc(bill,red,0,.064,.14,2.11,.115,1.64)
    disc(m,gold,0,1.049,0,.33,.15,.33)
    for _,side in ipairs({-1,1}) do
        local p=sub(m,0,0,0,side*.99)
        for j=1,4 do
            local a=(j-.5)*.355
            box(sub(p,0,.32+.73*C(a),1.038*S(a),0,a),white,0,0,0,.045,.028,.25)
        end
        box(sub(m,side*1.01,.34,-.1,side*1.65),lemon,0,0,0,.44,.09,.07,.15)
    end
    box(m,navy,0,.14,-1.02,.73,.17,.095)
    local badge=sub(m,0,.51,1.004,0,-.27)
    disc(sub(badge,0,0,0,0,P/2),gold,0,0,0,.80,.115,.80,.05)
    disc(sub(badge,0,0,.046,0,P/2),navy,0,0,0,.70,.098,.70)
    for j=0,4 do
        local p=sub(badge,0,0,.108,0,0,j*P*.4)
        box(p,lemon,0,.106,0,.142,.25,.068,.37)
        box(p,lemon,0,.23,0,.076,.09,.067,.38)
    end
end
local function chick(p,k,yaw,t,finish,hero)
    local bob=.052*S(5*t)+.032*C(9*t)
    local jump=hero and (.55*S(P*ramp(7.66,8.22,t))+.16*S(P*ramp(8.22,8.54,t))) or 0
    local m=turn(plus(p,{0,jump,0}),yaw,0,.028*S(t*4),k)
    local butter=finish and 0xffbd16 or 0xffdd40
    local wing=finish and 0xff8b06 or 0xffb522
    local cream=finish and 0xffec60 or 0xfff3ad
    local head=sub(m,0,1.30+bob,0,0,.035*S(6*t),.04*S(t*4))
    box(head,butter,0,0,0,2.1,1.81,1.78,0,.27)
    box(head,cream,0,-.51,.786,1.45,.60,.30,0,.22)
    local blink=(t>3.56 and t<3.66) or (t>7.42 and t<7.58) or (t>9.32 and t<9.42)
    for _,s in ipairs({-1,1}) do
        box(m,orange,s*.49,.218,.20,.62,.29,.84,0,.18)
        local w=sub(head,s*1.02,-.19,0,0,0,s*(.37+.27*S(12*t)+jump*1.2))
        box(w,wing,s*.2,-.08,0,.51,.81,1.03,0,.21)
        box(w,butter,s*.19,-.21,-.32,.44,.61,.89,0,.18)
        box(head,finish and 0xff7721 or 0xff9667,s*.78,-.205,.90,.32,.147,.09)
        if blink then box(head,navy,s*.524,.115,.91,.29,.073,.08)
        else
            ball(head,navy,s*.52,.112,.913,.332,.467,.20)
            ball(head,white,s*.52-.052,.21,.998,.105,.133,.064,.25)
            ball(head,white,s*.52+.05,.062,1.004,.05,.05,.038,.18)
        end
        if hero and finish then spark(head,s*1.044,.52,.836,.24,lemon,1.8) end
    end
    box(head,0xf16210,0,-.25,.997,.41,.173,.34)
    box(head,0xff9224,0,-.116,1.03,.549,.18,.444)
    if not hero or t<7.33 then
        box(sub(head,0,.935,0,0,-.17,-.24),butter,0,.09,0,.36,.44,.37)
        box(sub(head,-.24,.935,0,0,-.25,.35),wing,0,.02,0,.26,.32,.3)
    end
    return head
end
local function field()
    local seed=128
    local function rnd() seed=(seed*16807)%2147483647 return seed/2147483647 end
    for z=-8,29 do
        for x=-5,5 do
            box(W,((x+z)%2==0 and 0x81dd39 or 0x72d836),x*4,-.21,z*4,4,.4,4,0,0)
        end
    end
    for _,s in ipairs({-1,1}) do
        for z=-8,28 do
            local height=6+math.floor(rnd()*3)
            local r=20.6+math.floor(rnd()*4)
            box(W,0x995132,s*(r+3),height*.5-1,z*4,7,height+1,4.05)
            box(W,0x70da33,s*(r+3),height-.39,z*4,7.5,1.24,4.14)
            box(W,0x4fc530,s*(r-.58),height-1.2,z*4+.7,.56,1.63,1.31)
            box(W,0x78cc36,s*29,height,z*4,7,3.9,4.04)
            box(W,0x53c847,s*(34+2*rnd()),height,z*4,7,6+rnd()*8,5)
            if z%2==0 then
                local a=sub(W,s*(r+2),height+.35,z*4,rnd(),0,0,.68+rnd())
                box(a,0x854b34,0,1.5,0,.9,3,.9)
                for i=0,2 do box(a,({0x128852,0x1bab5a,0x39c760})[i+1],0,2.7+1.2*i,0,4-i,1.8,4-i) end
            end
        end
        for z=-2,10 do
            local a=sub(W,s*(14.8+rnd()*3),0,z*10,rnd(),0,0,.7+rnd()*.75)
            box(a,0x8b4630,0,1.2,0,.7,2.4,.73)
            box(a,0x0f9658,0,2.65,0,3.82,1.85,3.6)
            box(a,0x20b753,0,3.96,0,3.05,1.98,3)
            box(a,0x51cc46,0,5.05,0,1.93,1.72,1.94)
            box(a,0x2cae53,1,4,0,1.35,1.33,1.66)
            if z%2==0 then
                local b=sub(W,s*19,0,z*10+4,0,0,0,1.1)
                box(b,0x693c30,0,2.9,0,.18,5.8,.18)
                ball(b,gold,0,5.9,0,.45,.47,.45)
                box(b,z%4==0 and red or blue,-s*1,4.69,0,2.01,1.65,.12)
                spark(b,-s,4.7,-.075,.79,white,.3)
            end
        end
        for i=1,95 do
            local m=sub(W,s*(4+rnd()*15),0,rnd()*103-16,rnd()*6,0,0,.4+rnd()*.8)
            if i%5==1 then
                box(m,0x2aae4a,0,.4,0,1.63,.9,1.71)
                box(m,0x45c339,.47,.86,0,1.09,.85,1.18)
            else
                box(m,0x4db52a,0,.17,0,.21,.48,.16)
                box(sub(m,.1,.15,0,0,0,-.6),0x46ab38,.073,.07,0,.17,.36,.11)
                if i%2==0 then box(m,i%4==0 and white or lemon,0,.515,0,.44,.31,.44) end
            end
        end
        for i=0,9 do
            local z=57+(i-4)*6
            box(W,0xfeb462,s*12,.87,z,.48,1.77,.48)
            box(W,0xffdb89,s*12,1.77,z,.65,.21,.65)
            if i<9 then for j=1,2 do box(W,0xffce79,s*12,j*.61,z+3,.23,.33,6) end end
        end
        for i=1,7 do
            local z=7+i*10+rnd()*4
            chick({s*(6.4+rnd()*3),0,z},.45+rnd()*.41,2*rnd()-1,i*2,false,false)
        end
    end
    for i=1,34 do
        local p=turn({rnd()*150-75,17+15*rnd(),(i%2==1 and -1 or 1)*62+25+rnd()*13},rnd())
        box(p,white,0,0,0,12,2.4,5)
        box(p,white,1,1.69,0,6,2.23,4.1)
    end
    for i=-4,4 do
        box(W,0xebb266,i*4,.09,-5,4,.27,14)
        box(W,0xffb523,i*4,.21,1.5,4,.33,1.48)
        box(W,0xfffda6,i*4,.4,2.21,4,.085,.13,1.2)
    end
end
local function avatar(t)
    local crouch=smooth(.40,1.65,t)-smooth(1.74,2.31,t)
    local step=smooth(1.83,2.45,t)
    local back=smooth(.65,1.67,t)
    local reach=smooth(.14,.74,t)
    local whip=smooth(1.77,2.51,t)
    local body=turn({0,2.6-.53*crouch+.055*S(5*t)+.1*step,-.63*crouch+.68*step},-.12+1.23*back-2.09*whip,.08+.17*crouch+.1*step,.14*crouch)
    local skin=0xffbf81
    local head=sub(body,0,1.5,0,.15-1.04*back+1.41*whip,.05+.14*crouch,.08*crouch)
    box(body,blue,0,.01,0,1.95,1.83,1.08,0,.13)
    box(body,navy,0,-.846,0,1.96,.31,1.09)
    box(body,ice,0,-.64,0,1.96,.08,1.092)
    box(body,white,0,.01,.54,.074,1.41,.044)
    for _,side in ipairs({1,-1}) do
        box(body,ice,side*.291,.48,.558,.077,.57,.067)
        box(body,lemon,side*.291,.19,.56,.106,.14,.09)
    end
    spark(body,.63,.003,.56,.32,white,.13)
    box(body,0x1043b6,0,.62,-.53,1.58,.86,.69,0,.24)
    box(body,0x2682fd,0,.86,0,1.73,.42,1.31,0,.21)
    box(head,skin,0,.17,0,1.73,1.57,1.61,0,.21)
    box(head,navy,0,.35,-.47,1.84,1.37,.85,0,.2)
    box(head,navy,0,.843,0,1.86,.61,1.81,0,.18)
    for i=-2,2 do box(sub(head,.316*i,.582,.696,0,0,.23),navy,0,0,0,.382,.47+.11*S(i*2.1),.34) end
    for _,side in ipairs({1,-1}) do
        box(head,navy,side*.412,.055,.803,.137,.302,.053)
        box(sub(head,.41*side,.286,.81,0,0,.174*side),navy,0,0,0,.313,.076,.046)
        box(head,skin,side*.834,.009,0,.22,.475,.432)
        box(head,navy,side*.855,.38,.35,.143,.622,.35)
        box(head,0xe98b63,side*.622,-.12,.81,.196,.061,.055)
        local hip=point(body,{side*.49,-.78,0})
        local ankle={side*.73,.52+.04*step,side*(.26+.51*crouch+.61*step)+.24*step}
        local knee=plus(lerp(hip,ankle,.5),{0,.03,.14+.45*crouch})
        link(hip,knee,.83,navy,0,.85)
        link(knee,ankle,.817,0x203261,0,.78)
        local shoe=turn(ankle,side*.24)
        box(shoe,red,0,-.036,.152,.932,.512,1.324,0,.12)
        box(shoe,white,0,-.219,.196,.963,.187,1.402)
        box(shoe,white,0,.18,.34,.647,.083,.242)
    end
    for i=-2,2 do box(head,navy,.09*i,-.296+.029*i*i,.81,.105,.083,.045) end
    local worn=sub(head,0,.75,0,0,-.064,.035,1.12)
    local grip=point(worn,{-1.05,.12,.91})
    local left=point(body,{1.27,.59,0})
    local elbow=point(body,{1.71,-.02,.26+.31*back})
    local hand=point(body,{1.59,-.59+.85*crouch,1.05+.42*crouch})
    local shoulder=point(body,{-1.27,.59,0})
    local wrist=lerp(point(body,{-1.464,-.91,.37}),grip,reach)
    local take=smooth(.76,1.62,t)
    local snap=smooth(1.78,2.34,t)
    local h=lerp(worn[1],{-2.24,3.5,-1.77},take)
    h=plus(h,{-.65*S(P*take),1.30*S(P*take),.18*S(P*take)})
    h=bez(h,{-3.31,2.82,-1.41},{-3.355,2.85,1.28},{-.59,3.52,2.74},snap)
    local hat=turn(h,(-.07*back)+snap*2*P,-.07+.28*take-.29*snap,.04+.29*take-.56*snap,1.12)
    if t<.76 then hat=worn end
    local aim=lerp({-1.05,.12,.91},{.71,.07,.51},smooth(.75,1.57,t))
    local touch=plus(h,mul(unit(lerp(aim,{.23,.09,-.99},snap)),1.15))
    wrist=lerp(wrist,touch,smooth(.75,1.11,t))
    wrist=lerp(wrist,point(body,{-.18,-.22,1.68}),smooth(2.34,2.8,t))
    local bend=plus(lerp(shoulder,wrist,.51),{-.39-.36*reach+.67*take,-.15+.057*take,.33+.25*reach-.47*take})
    for _,a in ipairs({{shoulder,bend,wrist},{left,elbow,hand}}) do
        link(a[1],a[2],.755,blue,0,.81)
        link(a[2],lerp(a[2],a[3],.823),.705,0x174fca,0,.731)
        link(lerp(a[2],a[3],.61),lerp(a[2],a[3],.806),.741,ice,0,.76)
        box(turn(a[3],whip*.62,-snap*.32),skin,0,0,0,.622,.657,.658,0,.13)
    end
    return hat
end
local function sizeAt(t)
    return 1+.296*smooth(4.24,4.50,t)+.339*smooth(5.08,5.34,t)+.43*smooth(5.91,6.19,t)
end
local function orbit(t)
    local u=t-3.56
    local angle=2*P*u/1.68
    local r=3.5+.57*u
    return {r*S(angle),2.13+.96*u+.73*S(2*angle+.12),47+r*C(angle)}
end
local function flight(t)
    if t<3.56 then
        local u=ramp(2.34,3.56,t)
        return bez({-.59,3.52,2.74},{3.42,5.78,15},{-7.12,1.45,50.5},orbit(3.56),u)
    elseif t<6.32 then return orbit(t)
    elseif t<7.64 then
        local u=ramp(6.32,7.64,t)
        return bez(orbit(6.32),{-9,8.24,47},{3.72,10.37,47},{0,4.59,47},u)
    end
    return {0,4.59,47}
end
local function frame(t)
    local k=sizeAt(t)
    local hat
    if t<2.53 then hat=avatar(t) end
    local head=chick({0,0,47},k,.08+.21*S(t*3)*(1-smooth(6.5,7.8,t)),t,t>=7.64,true)
    if t>=2.34 then
        local u=smooth(6.32,7.64,t)
        local a=2*P*(1+3.5*(t-2.34)-.29*(t-2.34)^2)
        local p=flight(t)
        local settle=smooth(7.26,7.64,t)
        local worn=sub(head,0,.862,.048,.07,-.079,-.115,1.07)
        local target=a-((2*P*(1+3.5*5.30-.29*5.30^2))%(2*P)-.07)*settle
        hat=turn(lerp(p,worn[1],settle),target,(1-u)*(.23*S(6*t)-.08)-.08*u,(1-u)*(.31*S(7*t)-.03)-.115*u,1.12+.1*smooth(2.35,3.5,t)+.99*u)
        if t>=7.64 then hat=worn end
    end
    cap(hat,t)
    local cam,focus,angle,rot
    if t<2.51 then
        local a=.34-.81*smooth(.02,1.88,t)+.35*smooth(1.91,2.45,t)
        local r=10.4-1.7*smooth(0,.83,t)+2.1*smooth(.94,1.81,t)
        cam={r*S(a),3.36-1.41*smooth(.42,1.92,t)+1.48*smooth(1.85,2.49,t),r*C(a)}
        focus={-.15-.89*smooth(.72,1.72,t)+.81*smooth(1.85,2.51,t),3.08+.95*smooth(0,.74,t)-1.03*smooth(.81,1.61,t)+.38*smooth(1.85,2.48,t),0}
        angle=42+9*smooth(1.05,1.65,t)-7*smooth(1.78,2.33,t)
        rot=-.08*S(t*3.05)
    elseif t<3.56 then
        local u=ramp(2.51,3.56,t)
        local p=hat[1]
        cam=plus(p,{3.32*C(3.3*u),1.07+.6*C(5*u),-4.6-1.83*u})
        focus=plus(p,{0,-.11,1.09})
        angle=43+14*S(P*u)
        rot=.17*C(4*u)
    else
        local u=ramp(3.56,7.67,t)
        local a=.59*C(u*4.9)+.1
        local r=11.2+1.7*k+1.8*S(4*u)+6.6*smooth(6.23,6.84,t)-1.7*smooth(7.22,7.96,t)-.89*smooth(8.18,10,t)
        cam={r*S(a),3.89+1.46*C(u*7.82)+1.25*smooth(6.1,7.25,t)-2.97*smooth(7.46,8.26,t),47+r*C(a)}
        focus={0,1.43*k+.231+(1.73*smooth(6.15,6.91,t)-1.29*smooth(7.21,7.88,t))+.26*S(P*ramp(7.64,8.27,t)),47}
        angle=40+4*C(1.65*t)*(1-smooth(6.2,7.13,t))+4*smooth(7.62,7.99,t)
        rot=.062*S(t*3.17)*(1-smooth(7,8.26,t))
    end
    look(cam,focus,angle,rot)
    if t>=2.34 and t<7.85 then
        for j=1,23 do
            local a=t-(j-1)*.012
            local b=a-.012
            if b>=2.34 and a<7.6 then
                local p,q=flight(a),flight(b)
                local w=.23*(1-j/25)
                link(p,q,w,j<8 and white or ice,1.4)
                link(plus(p,{.06,.27,0}),plus(q,{.06,.27,0}),w*.4,lemon,1.6)
                link(plus(p,{0,-.24,0}),plus(q,{0,-.24,0}),w*.44,0x338aff,1.4)
                if j%3==0 then spark(W,p[1]+.32*S(2*j),p[2]+C(8*j)*.59,p[3],.17,white,1.6) end
            end
        end
    end
    if t>.49 and t<2.31 then
        for j=1,9 do
            local a=j*P*2/9+t*3
            local r=1.45+.5*S(13*t+j)
            local p=plus(hat[1],{r*C(a),.29+.95*S(j*16+6*t),r*S(a)})
            spark(W,p[1],p[2],p[3],(.08+.055*S(j+9*t))*smooth(.49,.96,t),j%2==0 and lemon or white,1.6)
        end
    end
    for n,start in ipairs({2.34,4.34,5.18,6.02,7.64}) do
        local u=(t-start)/(n==5 and 1.09 or .57)
        if u>=0 and u<1 then
            local rad=(1-(1-u)^3)*(n==1 and 3 or (n==5 and 9 or 5.7))+.31
            local col=({ice,0x60ff48,ice,0xda55ff,lemon})[n]
            local center=n==1 and {-.59,3.51,2.7} or {0,.56+.44*u,47}
            local function ring(a)
                if n==1 then return plus(center,{rad*S(a),rad*C(a),0}) end
                return plus(center,{rad*S(a),.28*S(a+.19*t),rad*C(a)})
            end
            for j=0,31 do
                link(ring(P*j/16),ring(P*(j+1)/16),.19*(1-u),col,1.45)
                if j%2==0 then
                    local p=ring(P*j/16)
                    spark(W,p[1],p[2]+(1.82+1.9*S(2*j))*u,p[3],.362*(1-u),white,1.6)
                end
            end
        end
    end
    if t>=7.64 then
        local u=t-7.64
        for j=1,78 do
            local a=j*2.4
            local r=(3.76+3.87*abs(C(j*18.46)))*(1-exp(-4*u))
            local p=turn({r*S(a),2+u*(8+4.33*S(14.31*j))-4.17*u*u,47+r*C(a)},a+u*5,j-u*4,a,1)
            if p[1][2]>.05 then box(p,({lemon,ice,red,white,gold,0xff58ae})[j%6+1],0,0,0,.15,.319,.057,.43) end
        end
        for j=1,18 do
            local a=P*j/9+t*.24
            local r=3.68+.66*S(4*t+2*j)
            spark(W,r*C(a),3.61+r*S(a)*.73,48+.62*S(5*j),.31+.2*S(j*3+6*t),j%2==0 and lemon or white,1.6)
        end
    end
    overlay(t)
end
-- STUDIO PLAYER
-- Preview only. All geometry is local to a 16:9 viewport. No network or gameplay state.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
if not RunService:IsStudio() then return end
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local function new(class, parent, props)
    local obj = Instance.new(class)
    for key,value in pairs(props or {}) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local colors = {}
local function rgb(color)
    if not colors[color] then
        colors[color] = Color3.fromRGB(math.floor(color/65536),math.floor(color/256)%256,color%256)
    end
    return colors[color]
end
local function vec(p) return Vector3.new(p[1],p[2],p[3]) end
local ink = rgb(0x131329)
local middle = Vector2.new(.5,.5)
local full = UDim2.fromScale(1,1)
local center = UDim2.fromScale(.5,.5)
local screen = new("ScreenGui",playerGui,{
    Name="StarspinDemo", IgnoreGuiInset=true, ResetOnSpawn=false, DisplayOrder=95
})
local mat = new("Frame",screen,{Size=full, BackgroundColor3=ink, BorderSizePixel=0, Active=true})
local stage = new("Frame",mat,{
    AnchorPoint=middle, Position=center, Size=full, BackgroundTransparency=1, ClipsDescendants=true
})
new("UIAspectRatioConstraint", stage, {AspectRatio=16/9, AspectType=Enum.AspectType.FitWithinMaxSize})
local view = new("ViewportFrame",stage,{
    Name="HatField", Size=full, BorderSizePixel=0, BackgroundColor3=rgb(0x68caff),
    Ambient=rgb(0xbabed5), LightColor=rgb(0xffefc8), LightDirection=Vector3.new(-.53,-1,-.45)
})
local camera = new("Camera",view,{Name="CinemaCamera"})
view.CurrentCamera = camera
local world = new("WorldModel",view,{Name="Meadow"})
local scenery = new("Folder",world,{Name="Scenery"})
local cast = new("Folder",world,{Name="Motion"})
local fixed = true
local pools = {}
local function makePart(shape,parent)
    local obj = new("Part",parent,{
        Name="Prop", Anchored=true, CanCollide=false, CanQuery=false, CanTouch=false, CastShadow=false,
        TopSurface=Enum.SurfaceType.Smooth, BottomSurface=Enum.SurfaceType.Smooth,
        Shape=shape==2 and Enum.PartType.Cylinder or Enum.PartType.Block
    })
    if shape == 1 then new("SpecialMesh",obj,{MeshType=Enum.MeshType.Sphere}) end
    return obj
end
-- Maintain separate pools for each primitive so the cap and eyes keep the proper mesh.
for i=0,2 do pools[i]={items={},count=0,previous=0} end
emit=function(shape,col,p,x,y,z,w,h,d,g)
    local obj
    if fixed then
        obj = makePart(shape,scenery)
    else
        local pool=pools[shape]
        pool.count=pool.count+1
        obj=pool.items[pool.count]
        if not obj then
            obj=makePart(shape,cast)
            pool.items[pool.count]=obj
        end
        if obj.Transparency~=0 then obj.Transparency=0 end
    end
    local color = rgb(col)
    if obj.Color~=color then obj.Color=color end
    local material=g>.6 and Enum.Material.Neon or Enum.Material.SmoothPlastic
    if obj.Material~=material then obj.Material=material end
    w,h,d=math.max(.002,w),math.max(.002,h),math.max(.002,d)
    local size
    if shape==2 then
        size=Vector3.new(h,w,d)
        obj.CFrame=CFrame.fromMatrix(vec(p),vec(y),-vec(x),vec(z))
    else
        size=Vector3.new(w,h,d)
        obj.CFrame=CFrame.fromMatrix(vec(p),vec(x),vec(y),vec(z))
    end
    if obj.Size~=size then obj.Size=size end
end
look=function(eye,focus,angle,rot)
    camera.CFrame=CFrame.lookAt(vec(eye),vec(focus))*CFrame.Angles(0,0,rot)
    camera.FieldOfView=angle
end

local function banner(text,color,x,y,w,h,tilt)
    local label=new("TextLabel",stage,{
        Name="Caption", AnchorPoint=middle, Position=UDim2.fromScale(x,y), Size=UDim2.fromScale(w,h),
        Text=text, TextColor3=rgb(color), BackgroundTransparency=1, Rotation=tilt or -3,
        Font=Enum.Font.GothamBlack, TextScaled=true, ZIndex=5, Visible=false
    })
    new("UIStroke",label,{Color=ink,Thickness=3,LineJoinMode=Enum.LineJoinMode.Round})
    local scale=new("UIScale",label,{Scale=1})
    return function(k)
        label.Visible=k>.01
        if label.Visible then scale.Scale=k end
    end
end
local luck=banner("LUCK x6",0x87ff56,.133,.14,.185,.067,-2)
local move=banner("STARSPIN!",0xffde56,.5,.822,.58,.141)
local beats={
    {4.34,banner("BIG!",0x79ff60,.5,.823,.34,.131)},
    {5.18,banner("LARGE!",0x6ffbff,.5,.823,.40,.131)},
    {6.02,banner("HUGE!",0xf392ff,.5,.823,.35,.131)}
}
local result=banner("GOLD SUN CHICK",0xffdf4a,.5,.117,.65,.117,-2)
local tier=banner("HUGE",0xeb99ff,.5,.783,.21,.07)
local income=banner("+$24/s",0x74ff6d,.5,.886,.31,.11)
local top=new("Frame",stage,{BorderSizePixel=0,BackgroundColor3=ink,ZIndex=2})
local bottom=new("Frame",stage,{
    BorderSizePixel=0,BackgroundColor3=ink,ZIndex=2,AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1)
})
local flash=new("Frame",stage,{
    Size=full,BackgroundColor3=rgb(0xfffed8),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=3
})
local function pop(t)
    local a=math.max(0,t-.047)
    return smooth(0,.115,t)*(1+.18*S(a*18)*exp(-math.max(0,t-.1)*14))
end
overlay=function(t)
    local bar=UDim2.fromScale(1,.047*(1-smooth(2.23,2.6,t)))
    top.Size=bar
    bottom.Size=bar
    local strength=0
    if t>=2.34 then strength=.38*(1-ramp(2.34,2.52,t))^2 end
    if t>=7.64 then strength=.52*(1-ramp(7.64,7.93,t))^2 end
    flash.BackgroundTransparency=1-strength
    luck((1+.05*S(6*t))*(1-smooth(2,2.26,t)))
    move(pop(t-2.52)*(1-smooth(3.36,3.58,t)))
    for _,b in ipairs(beats) do b[2](pop(t-b[1])*(1-smooth(b[1]+.62,b[1]+.83,t))) end
    result(pop(t-7.78))
    tier(pop(t-8.08))
    income(pop(t-8.35))
end
local function draw(t)
    for shape=0,2 do pools[shape].count=0 end
    frame(t)
    for shape=0,2 do
        local pool=pools[shape]
        for i=pool.count+1,pool.previous do pool.items[i].Transparency=1 end
        pool.previous=pool.count
    end
end
local function button(name,x,y,width)
    local b=new("TextButton",stage,{
        AnchorPoint=middle,Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(width,.071),
        Font=Enum.Font.GothamBold,Text=name,TextColor3=rgb(white),TextScaled=true,
        BackgroundColor3=ink,BackgroundTransparency=.12,ZIndex=8
    })
    new("UICorner",b,{CornerRadius=UDim.new(.28,0)})
    new("UIPadding",b,{
        PaddingTop=UDim.new(.16,0),PaddingBottom=UDim.new(.16,0),
        PaddingLeft=UDim.new(.09,0),PaddingRight=UDim.new(.09,0)
    })
    return b
end
local close=button("CLOSE",.917,.109,.116)
local replay=button("REPLAY",.899,.897,.146)
replay.Visible=false
local track=nil
local loaded=false
if AUDIO_ID>0 then
    track=new("Sound",screen,{Name="Starspin",SoundId="rbxassetid://"..tostring(AUDIO_ID),Volume=.75,Looped=false})
    task.spawn(function()
        pcall(function() ContentProvider:PreloadAsync({track}) end)
        if track and track.Parent then loaded=track.IsLoaded end
    end)
end
local stopped=false
local running=nil
local function stop()
    if running then running:Disconnect() running=nil end
    if track then track:Stop() end
end
local function exit()
    if stopped then return end
    stopped=true
    stop()
    screen:Destroy()
end
local function start()
    if stopped then return end
    stop()
    replay.Visible=false
    draw(0)
    if track and track.IsLoaded then
        track.TimePosition=0
        track:Play()
    end
    local started=os.clock()
    running=RunService.RenderStepped:Connect(function()
        if stopped then return end
        local t=math.min(SECONDS,os.clock()-started)
        draw(t)
        if t>=SECONDS then
            stop()
            replay.Visible=true
        end
    end)
end
close.Activated:Connect(exit)
replay.Activated:Connect(start)
script.Destroying:Connect(exit)
field()
fixed=false
draw(0)
local deadline=os.clock()+4
while track and not stopped and not loaded and os.clock()<deadline do task.wait(.08) end
if not stopped then
    if track and not track.IsLoaded then warn("Starspin audio unavailable. Playing silently. Check the asset permission and use Replay.") end
    start()
end
