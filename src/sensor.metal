// Millimeter-scale assembly. Machined relief and a pressure port over a dark perforated membrane.
float cube(float3 p,float3 b,float r){
 float3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;
}
float2 sensorMap(float3 p){
 float2 q=p.xz;float2 d=float2(p.y,0);
 float2 r=float2(length(q-float2(.38,-.12)),p.y);
 float base=cube(p-float3(0,.093,0),float3(1.01,.082,.878),.04);
 float lid=max(cube(p-float3(0,.28,0),float3(.942,.153,.802),.074),.151-r.x);
 float2 rim=r-float2(.197,.434);
 float bevel=box(rim,float2(.039,.009))-.007;
 float trench=.007-abs(box(q,float2(.805,.671))-.018);
 lid=max(lid,min(.017-abs(p.y-.444),trench));
 float seam=box(r-float2(.185,.332),float2(.05,.008))-.004;
 lid=min(lid,seam);
 if(base<d.x)d=float2(base,1);
 if(lid<d.x)d=float2(lid,2);
 if(bevel<d.x)d=float2(bevel,6);
 float2 b=abs(q);
 float pin=box(float2(abs(fract((q.x+.1667)*3)-.5)/3.,b.y-1.),float2(.081,.229))-.016;
 pin=max(pin,b.x-.795);
 pin=max(pin,abs(p.y-.035)-.032);
 if(pin<d.x)d=float2(pin,3);
 float solder=length(float2(b.y-.97,p.y-.04))-.065;
 solder=max(max(solder,b.x-.789),abs(fract((q.x+.1667)*3)-.5)/3.-.088);
 if(solder<d.x)d=float2(solder,5);
 float2 cell=float2(1.42,.68);
 float2 caps=(fract((q-float2(.31,.05))/cell+.5)-.5)*cell;
 float parts=cube(float3(caps.x,p.y-.163,caps.y),float3(.368,.157,.166),.036);
 parts=max(parts,-box(q,float2(1.32,1.54)));
 if(parts<d.x)d=float2(parts,abs(caps.x)>.233?5.:4.);
 return d;
}
float3 studio(float3 r,float t,float rough){
 float L=(.063+rough);
 float cold=(r.x+.66*r.z-.285+.04*t);
 float warm=r.z-.28*r.x-.46+.048*t;
 float3 e=float3(.016,.034,.051)*(.43+.57*sat(r.y));
 e+=float3(.32,.73,1.24)*(.72*glow(cold/L)+1.6*glow((cold+.137)/(.38*L)));
 e+=float3(2.6,1.17,.37)*(.42*glow(warm/L)+.63*glow((warm-.18)/(.53*L)));
 e+=float3(2.8,3.,3.19)*glow((r.x-.615+.023*t)/(.013+.31*rough))*S(.86,.4,r.z);
 return (.11+.89*S(-.23,.43,r.y))*e;
}
// An etched 7-segment batch code in microscopic strokes
float digit7(float2 a,int k){
 const int lut[10]={63,6,91,79,102,109,125,7,127,111};int b=lut[k];
 float g=3.;
 for(int i=0;i<7;i++){
  if((b&(1<<i))==0)continue;
  if(i==0||i==3||i==6)g=min(g,box(a-float2(.0,i==0?-.39:i==3?.39:0.),float2(.195,.028)));
  else g=min(g,box(a-float2(i>=4?-.212:.212,(i==1||i==5)?-.196:.196),float2(.028,.151)));
 }
 return g;
}
KERNEL{
 START
 bool ender=t>275.;float time=ender?t-280.+4.6:t;
 if(t>=289.7){C=deep()*.16;END return;}
 bool macro=time<4.6;
 float k=macro?time/4.6:(time-4.6)/10.4;
 float signal=ender?284.75:8.95;float beat=t-signal;
 float flash=S(-.085,.0,beat)*exp(-max(beat,0.)*1.44);
 bool detail=beat>1.32;
 float3 A=float3(.38,.375,-.12);
 float3 at=macro?A+float3(-.205+.221*k,.016,.043):float3(-.176+.283*k,.203,.135-.164*k);
 float3 ro=at+(macro?float3(-.79+.681*k,.69+.132*k,1.239-.309*k):float3(-1.85+1.54*k,2.24+.59*k,2.5-1.24*k));
 float len=macro?2.13:1.49;
 if(detail){at=A;ro=A+float3(.46-.053*beat,1.05-.09*beat,.305-.052*beat);len=1.915;}
 float3 fw=normalize(at-ro),rt=normalize(cross(fw,float3(0,1,0))),up=cross(rt,fw);
 float3 rd=normalize(fw*len+p.x*rt+p.y*up);
 float d=max(0.,(.452-ro.y)/rd.y);float2 v;
 for(int i=0;i<88;i++){v=sensorMap(ro+d*rd);if(v.x<.000098||d>12.)break;d+=v.x*.946;}
 float3 pos=ro+rd*d;float2 z=pos.xz;float e=.00022;
 float3 n=normalize(float3(sensorMap(pos+float3(e,0,0)).x,sensorMap(pos+float3(0,e,0)).x,sensorMap(pos+float3(0,0,e)).x)-v.x+float3(.0000001));
 float2 u0=z+.44*pos.y;
 float2 port=z-A.xz;
 float radius=length(port);float theta=atan2(port.y,port.x);
 float lod=max(0.,log2(1950.*d*aa/len));
 float4 tex=N(noise,u0*.562,lod),br=N(noise,u0*float2(.16,6.6),max(0.,lod-.54));
 float worn=tex.a-.5;float brush=br.b*br.a-.24;
 float3 mat=float3(.009,.053,.048);float metal=.05;float rough=.231;
 float3 extra=0;
 if(v.y<.5){
 float2 qq=z*9.;qq.x+=clamp(abs(qq.y)-11.,0.,6.)*sign(z.x);
 float circuit=smoothstep(.225,.245,abs(fract(qq.x)-.5));
 float via=length(fract(qq*float2(.5,.158))-.5);
 mat=mix(mat,mat*2.53,circuit);mat=mix(mat,float3(.5,.25,.07),soft(via-.136,.012));mat*=.05+.95*S(.056,.081,via);
 metal=.33+circuit*.1; mat*=.17+.83*S(.0,.29,box(z,float2(1.03,.88)));
 mat*=.59+.62*tex.a;
 }else if(v.y<1.5){
 mat=float3(.018,.023,.029);metal=.21;
 if(radius<.178){
  float2 grid=port*114.;grid.x+=.5*floor(grid.y);
  float m=length(fract(grid)-.5);
  mat=mix(float3(.004),float3(.19,.139,.07),S(.194,.354,m));
  mat*=.56+.44*cos(radius*410.);
  extra+=gold()*(.004+.06*flash)*glow(radius*21.);
 }
 }else if(v.y<2.5){
 mat=float3(.426,.452,.479);metal=.96;rough=.106+.087*worn;
 mat*=.77+.24*tex.g+brush*.63+.22*(br.r-.5);
 float2 c=z+float2(.664,.488);
 mat*=1.-.937*soft(length(c)-.044,.002);
 float2 m=z+float2(.59,-.341);
 if(abs(m.x)<.132&&abs(m.y)<.132){float2 cell=floor(53.*m);mat*=.177+.82*step(.52,h2(cell));}
 if(radius<.149)mat*=.111+glow((pos.y-.28)*36.)*.27;
 if(radius<.362)mat*=.784+.19*sin(680.*radius);
 mat*=1.-.76*soft(abs(box(z,float2(.815,.68)))-.003,.001);
 float2 qr=(z-float2(-.61,-.062))/.122;
 if(abs(qr.y)<.54&&qr.x>-.35&&qr.x<3.88){
  int idx=int(floor(qr.x/.689+.5));
  const int code[7]={0,1,1,5,2,2,0};
  float di=digit7(qr-float2(float(idx)*.689,0.),code[idx]);
  mat*=mix(.113,1.,S(-.013,.013,di));
 }
 float2 hashMark=(z+float2(.586,-.142))*float2(142.,22.);
 if(abs(hashMark.y)<.59&&hashMark.x>0.&&hashMark.x<61.)mat*=.21+.79*step(.48,hash(floor(hashMark.x)));
 }else if(v.y<3.5){mat=float3(.96,.485,.09);metal=.965;rough=.054;}
 else if(v.y<4.5){mat=float3(.014,.013,.016);metal=.04;}
 else{mat=float3(.41,.38,.33);metal=.94;rough=.128;}
 if(v.y==6.){
 float blade=sin(1311.*radius+.48*tex.a);
 mat=float3(.91,.572,.237)*(.76+.18*blade);rough=.069;
 n=normalize(n+float3(cos(theta),0.,sin(theta))*(.14*blade+.063*sin(theta*2.)));
 }
 float grit=(tex.r-.5);
 n=normalize(n+float3(brush,worn,grit)*(v.y==2?.072:.112));
 float3 L=normalize(float3(.735,.636,-.482));float3 r=reflect(rd,n);
 float fres=pow(1.-sat(dot(n,-rd)),4.);
 float occ=1.;
 for(int i=1;i<=4;i++){float h=.012*float(i*i);occ-=.26*sat(1.-sensorMap(pos+n*h).x/h);}
 float shadow=1.;float dst=.007;
 for(int j=0;j<12;j++){
 float g=sensorMap(pos+n*.0017+dst*L).x;
 shadow=min(shadow,6.8*g/dst);dst+=max(g,.007);if(dst>1.31||g<.0003)break;
 }
 shadow=sat(shadow);
 float3 ambient=studio(r,time*.76,rough);
 C=ambient*(mix(float3(.024),mat,metal)+.55*fres)*(.67+.33*shadow);
 C+=mat*(float3(.013,.024,.034)+float3(.108,.082,.058)*sat(dot(n,L))*shadow);
 C+=float3(2.19,1.24,.51)*pow(sat(dot(r,L)),97.)*shadow;
 C*=sat(occ);
 C*=ender?float3(.235,.42,.681):float3(.724,.891,1.);
 float em=glow((radius-.155)*361.)*S(.322,.413,pos.y);
 float focus=macro?length(A-ro)-.15+.121*S(.43,3.,time):dot(A-ro,fw)+.16*S(-.2,-3.,beat)+.195*S(1.55,3.48,beat);
 float coc=clamp(abs(dot(fw,pos-ro)-focus)*(macro?9.7:detail?7.:2.63)-.106,0.,2.42);
 C+=gold()*(em+.113*glow(radius*5.))*(flash*7.7+.012)+extra;
 if(detail){
 float y=beat-1.32;
 for(int i=0;i<4;i++){
 float line=radius-.063-y*.116+.064*i;
 C+=gold()*(glow(line*626.)+.097*glow(line*51.))*S(.015,.124,radius)*exp(-radius*4.95)*S(0.,.67,y);
 }
 }
 C*=1.-.932*S(.143,.469,-p.y)*S(.19,-.49,p.x);
 C*=ender?S(289.62,287.15,t):S(14.98,12.53,t)*S(1.999,2.54,t);
 target.write(half4(half3(C),half(1.+coc)),tid);
}
