// The 3-arc-minute elevation field samples the ETOPO1 grid. Approximate RGB scattering.
// Shadows from an advected weather layer, independent of the measured Lamb wave.
typedef texture3d<float> Vapour;
float4 fb(Vapour v,float3 p){return v.sample(samp,p,level(0.));}
float cyclone(Vapour v,float3 X,float t){
 float y=X.y;
 float3 q=X;
 q.xz=rot(q.xz,.133*sin(6.12*y-.15)+.03*cos(21.*y)+.0074*sin(45.*y)+.00036*t);
 float4 n=fb(v,q*.612+float3(.21,.143,.585));
 float3 k=q+(n.yzx-.5)*.052;
 float4 r=fb(v,k*1.76+float3(.1,.007,.0));
 float3 curl=k+(r.xyz-.5)*.0134;
 float4 d=fb(v,curl*4.31);
 float4 s=fb(v,curl*15.13+.003*d.yzx);
 float lat=.066*sin(17.*y+n.z*4.1)+.049*abs(y)+.082*glow(y*21.);
 float4 e=fb(v,q*23.93+float3(.017,0.,.012));
 float c=.504*n.r+.365*r.r+.234*d.y+.223*s.g+.095*d.w-.052*s.b+.123*e.y+lat;
 return S(.762,1.067,c)*(.784+.216*s.a);
}
float3 globe(Tex no,Tex land,Tex etopo,Vapour vol,float3 d,float3 m,float3 light,float3 L,float3 observer,float t,float rad,float tech){
 float facing=dot(m,light);
 float limb=1.-m.z;
 float2 uv=float2(atan2(d.x,d.z)/TAU+.5,.5-asin(clamp(d.y,-1.,1.))/PI);
 float lod=clamp(log2(.836/max(.081,rad*m.z)),0.,4.7);
 float M=land.sample(samp,uv,level(lod)).r;
 float z=etopo.sample(samp,uv,level(lod)).r;
 float2 du=float2(1./7200.,0.)*exp2(lod);
 float2 dv=float2(.0,1./3600.)*exp2(lod);
 float x1=etopo.sample(samp,uv+du,level(lod)).r;
 float x0=etopo.sample(samp,uv-du,level(lod)).r;
 float y1=etopo.sample(samp,uv+dv,level(lod)).r;
 float y0=etopo.sample(samp,uv-dv,level(lod)).r;
 float3 E=normalize(float3(d.z,.0,-d.x));
 float3 N0=cross(d,E);
 float3 dh=E*(x1-x0)-N0*(y1-y0);
 float3 nrm=normalize(d-dh*.000594);
 float3 texture=fb(vol,d*1.285).rgb;
 float3 detail=fb(vol,d*5.216+.018*texture.yzx).gba;
 float3 grain=fb(vol,d*17.83+.077*detail).rgb;
 float ocean=sat(-z/5400.);
 float shallows=S(-.55,-.005,min(.0,z*.001));
 float3 shallow=float3(.018,.201,.218)*(.412+.56*grain.z);
 float3 water=mix(float3(.0039,.023,.069),float3(.006,.055,.131),1.-ocean)+.0023*texture;
 water*=.72+.49*grain.g+.31*detail.b;
 water=mix(water,shallow,.86*shallows);
 float3 r=reflect(float3(0,0,-1),m);
 float spot=pow(sat(dot(r,light)),115.);
 water+=float3(.58,.482,.291)*spot*(.59+.65*grain.b);
 float tropic=exp(-sq((abs(d.y)-.419)*5.6));
 float desert=glow(length((uv-float2(.538,.363))*float2(10.7,14.9)));
 float amazon=glow(length((uv-float2(.336,.52))*float2(16.8,23.)));
 float dry=clamp(.64*tropic+.63*texture.r+.27*detail.g+.14*grain.z-.381+1.14*desert-.42*amazon,.0,1.);
 float3 rock=mix(float3(.031,.073,.026),float3(.146,.119,.066),S(.06,.621,dry));
 rock=mix(rock,float3(.53,.296,.126),S(.5,1.,dry));
 rock=mix(rock,float3(.157,.121,.091),S(1180.,3621.,z)*.72);
 rock*=.49+.71*detail.g+.43*grain.b;
 float snow=S(3930.,5442.,z+(abs(d.y)*abs(d.y))*3862.+674.*(grain.b-.531))+S(.913,.992,abs(d.y)+.039*texture.y);
 rock=mix(rock,float3(.738,.835,.872)*(.56+.684*grain.g),sat(snow));
 float mask=S(.146,.837,M);
 float3 albedo=mix(water,rock,mask);
 float waterLight=sat(facing);
 float mountLight=sat(dot(nrm,L));
 float diffuse=mix(waterLight,.256*waterLight+.744*mountLight,mask);
 float3 c=albedo*(.011+diffuse*S(-.101,.191,facing))+.0016*float3(.19,.34,.61);
 float3 atm=mix(float3(.013,.053,.134),float3(.119,.416,1.04),S(-.28,.32,facing));
 float3 sunColor=mix(float3(1.352,.531,.193),float3(.998,.99,.975),S(-.018,.343,facing));
 float3 cloudPoint=normalize(d+(.00136/max(.092,m.z))*(m.z*d-observer));
 float cloud=cyclone(vol,cloudPoint,t);
 float shade=cyclone(vol,normalize(d+.005*L),t);
 float diffuseCloud=cyclone(vol,normalize(cloudPoint+.00121*L),t);
 float silver=sat(.29+3.2*(cloud-diffuseCloud));
 float3 lit=pow(sat(facing+.09),.526)*sunColor*(.456+.412*silver+.344*grain.r+.15*detail.g);
 lit+=float3(.006,.017,.045)*S(-.42,.21,facing);
 c*=sunColor*(1.-.743*shade);
 c=mix(c,lit,.98*cloud);
 // High ice, near-horizontal air mass and a pale terminator.
 float high=S(.59,.866,texture.z*.51+.43*detail.g+.349*grain.r);
 c+=sunColor*high*.052*sat(facing+.113);
 c+=float3(.003,.028,.069)*sat(.113+facing);
 float2 lines=abs(fract(uv*float2(36,18)+.5)-.5);
 float co=abs(M-land.sample(samp,uv,level(lod+2.)).r);
 float2 uvline=float2(.0035)/max(.52,rad);
 float grat=glow(lines.x/uvline.x)+glow(lines.y/uvline.y);
 float relief=.19+.53*sat(dot(nrm,normalize(d*.39+E-.72*N0)));
 float3 model=float3(.001,.009,.023)+float3(.036,.091,.136)*mask*relief*(.54+texture.z);
 model+=float3(.009,.024,.028)*glow(z/381.)+cyan()*(.125*co+.017*grat);
 model+=cyan()*.005*glow(sin(z*.00252)*6.1)*S(-4200.,-910.,z);
 c=mix(c,model+c*.184,tech);
 float a=pow(sat(limb),3.4);
 c+=atm*(.009+.385*a)*(.028+S(-.32,.21,facing));
 c+=float3(.521,.814,1.31)*pow(sat(limb),18.2)*S(-.22,.51,facing);
 c+=float3(.083,.023,.006)*glow(facing*16.6)*pow(cloud,1.46)*(1.-tech);
 return c;
}
kernel void draw(constant Params &u [[buffer(0)]],Data data [[buffer(1)]],Tex noise[[texture(0)]],Tex land[[texture(1)]],texture2d<half,access::write> target[[texture(2)]],Tex elevation[[texture(3)]],Vapour clouds[[texture(4)]],uint2 tid[[thread_position_in_grid]]){
 START
 float2 cp=float2(u.cx,u.cy);
 float2 q=(p-cp)/u.r;float rad=length(q);
 float3 l=normalize(float3(.729,.323,.231+.478*sin(t*.071)));
 if(t>265.)l=normalize(float3(-.82,.343,-.349));
 if(t<185.)l=normalize(float3(.06,.81,-1.537+.077*(t-175.)));
 float3 sky=float3(.00073,.00168,.00376);
 float2 st=rot(p,-.23)+t*.002;
 for(int j=0;j<3;j++){
  float2 sv=st*(57.+63.*j);float3 ra=hash3(floor(sv));
  float r=length(fract(sv)-.5-(ra.xy-.5)*.75);
  sky+=mix(float3(.32,.63,.99),float3(.92,.71,.49),ra.x)*glow(r/(.019+.008*j))*pow(ra.z,27.)*.56;
 }
 float mu=dot(float3(q,0.),l);
 float dr=(rad-1.)*u.r;
 float3 rim=(.038+1.51*S(-.07,.95,mu))*float3(.044,.25,.676)*(exp(-66.*max(dr,0.))*.24+exp(-281.*max(dr,0.))*.85);
 C=sky+rim;
 const float3 A=float3(-.07542629,-.35086122,-.93338485);
 const float3 B=float3(-.86262645,.50557455,-.01643074);
 float3 R=float3(cos(u.lon),0.,-sin(u.lon)),V=float3(sin(u.lon)*cos(u.lat),sin(u.lat),cos(u.lon)*cos(u.lat));
 float3 U=cross(V,R);
 if(dr<aa*1.7){
  float3 m=normalize(float3(q,sqrt(sat(1.-rad*rad))));
  float3 X=m.x*R+m.y*U+m.z*V;
  float3 light=l.x*R+l.y*U+l.z*V;
  float3 body=globe(noise,land,elevation,clouds,X,m,l,light,V,t,u.r,u.grid);
  float theta=acos(clamp(dot(A,X),-1.,1.));
  float off=0;
  if(u.pass==1||u.pass==3||u.pass==5){
   float r0=u.hrs<9.378?u.hrs*1.668/9.378:1.668+(u.hrs-9.378)*(TAU-3.336)/17.027;
   float wave=min(abs(theta-r0),abs(TAU-theta-r0));
   float a=wave*u.r;float thickness=.0024*(.87+u.r);
   float shape=glow(a/(.73*thickness))+.126*glow(a/(.023*u.r));
   float w=dot(X,normalize(float3(.04,-.99,.31)));
   float thetaWave=atan2(X.y,X.x+.074*X.z);
   float4 speck=N(noise,float2(thetaWave*.227+X.z*.164,w*.89+.051*u.hrs+X.x*.187),.15);
   shape+=glow(a/(.017*u.r))*.34*pow(sat(speck.w+.18),4.6);
   float detail=glow((a-.012*u.r)/(.0011*u.r))+.56*glow((a-.029*u.r)/(.0015*u.r));
   float3 hue=u.pass==1?cyan():gold();
   body+=hue*(1.63*shape+.19*detail)*(.86+.14*m.z);
   float circ=length(X-A)*u.r;
   body+=gold()*(1.04*glow(circ*103.)+.63*glow((circ-.025)*373.));
   float arrival=length(X-B)*u.r;
   if(u.pass==1||u.pass==5){
    float f=u.pass==1?S(215.,219.,t):S(271.,275.,t);
    float rad0=fract(t*.57)*.056;
    body+=gold()*f*(glow(arrival/.006)+.8*glow((arrival-.017)*850.)+.49*glow((arrival-rad0)*760.)*(1.-rad0/.056));
   }
  }
  if(u.pass==2)body*=.17;
  C=mix(C,body,S(aa,-aa,dr));
 }
 if(u.pass==4){
  // Project the plane containing the two routes so the circular distances read true.
  float2 v=normalize(float2(dot(A,R),dot(A,U)));
  float2 w=normalize(float2(dot(B,R),dot(B,U)));
  float angle=atan2(q.y*v.x-q.x*v.y,dot(q,v));
  angle=angle>0?TAU-angle:-angle;
  float a0=acos(dot(A,B));
  float arc=angle<a0?angle:TAU-angle;
  float s=angle<a0?.024:.063;
  float3 tint=angle<a0?cyan():gold();
  float front=u.hrs<9.378?u.hrs*a0/9.378:a0+(u.hrs-9.378)*(TAU-2.*a0)/17.027;
  C+=float3(1.,.8,.56)*.52*(glow(sdseg(p-cp,v*u.r,v*(u.r+.063))*1060.)+glow(sdseg(p-cp,w*u.r,w*(u.r+.063))*1060.));
  C+=tint*glow((dr-s)*286.)*glow((arc-front)*83.)*2.51;
  float b=glow((dr-s)*714.)+.13*glow((dr-s)*131.);
  C+=tint*b*(.13+1.46*S(arc-.02,arc+.016,front));
  C+=float3(.12,.37,.48)*soft(abs(dr-.012)-.005,.0015)*glow(12.*sin(angle*180.));
  C+=cyan()*1.98*glow(length(q-v)*62.)+gold()*2.26*glow(length(q-w)*62.);
 }
 if(t<185.){
  float2 sol=float2(.16,.098+.036*(t-175.));
  float2 delta=p-sol;
  C+=float3(5.2,2.76,1.17)*glow(length(delta)*19.)*S(-.012,.044,dr);
  C+=float3(1.4,.62,.21)*glow(208.*delta.y)*glow(delta.x*2.6)*S(-.006,.08,dr);
  C+=float3(7.1,4.89,1.88)*soft(length(delta)-.028,.0034)*S(-.001,.007,dr);
  C+=float3(.326,.103,.04)*glow(length(delta)*6.12);
  C+=float3(.342,.128,.064)*glow(dr*215.)*glow((p.x-.16)*2.14);
  C*=pulse(175.,185.,1.32,t);
 }else if(u.pass==2){
  float x=(p.x+.58056)/1.17593;float y=(p.y+.25)*51.42857;
  float m=pulse(-.007,1.007,.009,x)*pulse(-.2,32.2,.4,y);
  C+=cyan()*.052*m*(glow(sin(PI*y/8.)*54.)+glow(sin(PI*x*4.)*54.));
  C*=pulse(225.,235.,.77,t);
 }else{
  if(u.pass==1)C*=pulse(204.,225.,.93,t);
  if(u.pass==3)C*=pulse(235.,253.,.69,t);
  if(u.pass==4)C*=pulse(253.,266.,.82,t);
  if(u.pass==5)C*=pulse(266.,280.,1.32,t);
 }
 if(u.pass==1||u.pass==3||u.pass==5)C*=1.-.88*S(.156,.38,-p.y)*S(-.14,-.54,p.x);
 END
}
