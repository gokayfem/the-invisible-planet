// A two-layer cirrus and stratocumulus deck above an ocean of crossed gravity waves.
float3 skyDusk(Tex no,float2 p,float t,float2 sun){
 float d=length(p-sun);
 float y=max(.0,p.y);
 float3 tint=float3(1.26,.398,.135);
 float3 air=mix(float3(.72,.277,.116),float3(.133,.139,.235),S(.005,.269,y));
 air=mix(air,float3(.011,.043,.108),S(.13,.57,y));
 air+=float3(.935,.397,.094)*glow(4.27*d)*(.34+.64*exp(-4.31*y));
 float2 q=float2(p.x/(y+.16),.37/(y+.078))*.16+float2(t*.0021,.76);
 float4 a=N(no,q*.481,1.14),b=N(no,q*.967+a.yz*.048,.5);
 float4 c=N(no,q*1.925+b.zw*.013,.24);
 float4 cir=N(no,p*float2(.236,.716)+a.wy*.02-.051+.0005*t,.6);
 float ice=S(.497,.809,cir.y*.64+.27*cir.z+.216*cir.a)*S(.12,.33,y);
 air+=float3(.331,.116,.057)*ice*(.46+.54*a.a);
 float mask=.55*a.y+.374*b.y+.258*c.z-.13+.183*exp(-y*11.);
 float top=S(.547,.783,mask)*S(.001,.049,y);
 float3 lit=mix(float3(1.27,.48,.138),float3(.29,.13,.117),S(.006,.36,y));
 float3 under=mix(float3(.123,.046,.047),float3(.023,.034,.069),S(.021,.41,y));
 float shadow=sat((mask-.526)*3.1+.42*(b.z-.5));
 float3 cloud=mix(lit,under,shadow)*(.51+.48*c.z+.12*c.w);
 cloud+=tint*(.53+.62*a.w)*glow((mask-.613)*19.7)*glow(d*4.);
 air=mix(air,cloud,top*.97);
 air+=float3(.73,.28,.064)*exp(-15.*y)*(.42+.49*glow((p.x-sun.x)*5.));
 air+=float3(1.64,.57,.125)*glow(17.*d)*mix(.99,.18,top);
 air+=float3(10.31,6.2,2.84)*soft(d-.031,.00093)*mix(1.,.015,top*top);
 air+=float3(.96,.37,.103)*glow(d*5.)*(.36+.42*c.z);
 return air;
}
float3 seaNormal(Tex no,float2 q,float t,float lod){
 float3 grad=0.;float k=.43,amp=.064;
 float2 D=float2(.315,.949);
 for(int i=0;i<13;i++){
    D=rot(D,1.723+.082*i);
    float h=dot(q,D)*k+t*sqrt(9.81*k)*.79+float(i)*3.47;
    float sinT=sin(h);float crest=exp(.86*(sinT-1.));
    float slope=amp*cos(h)*crest;
    grad.xy+=slope*D;
    grad.z+=crest*amp;
    q+=D*slope/k*2.73;
    k*=1.625;amp*=.922;
 }
 float4 m=N(no,q*.246+t*float2(.023,.015),lod);
 float4 l=N(no,q*.083-m.wz*.06,.45+lod);
 grad.xy+=((m.wz-.5)*.252+(l.yw-.5)*.132)*(.57+.76*l.z);
 return grad;
}
float3 sunSea(Tex no,float2 p,float t,float2 sun){
 if(p.y>.0)return skyDusk(no,p,t,sun);
 float h=max(-p.y,.001);
 float dist=1.57/h;float2 q=float2(p.x*dist,dist+t*.713);
 float lod=clamp(log2(dist*.29),0.,8.);
 float3 slope=seaNormal(no,q,t,lod);
 float3 norm=normalize(float3(-slope.x,1.,-slope.y));
 float3 rd=normalize(float3(p,1.));
 float3 r=reflect(rd,norm);
 float mu=sat(dot(norm,-rd));
 float3 light=normalize(float3(sun,1.));
 float fres=.028+.783*pow(1.-mu,4.5);
 float3 floorCol=float3(.004,.031,.049)*(.415+slope.z*2.85);
 float2 look=r.xy/max(.51,r.z);
 float3 reflection=mix(float3(.547,.176,.087),float3(.089,.096,.163),S(-.021,.294,look.y));
 reflection=mix(reflection,float3(.013,.047,.119),S(.13,.69,look.y));
 float d=length(look-sun);
 reflection+=float3(2.24,.712,.141)*glow(8.*d);
 reflection+=float3(12.1,6.2,2.04)*soft(d-.032,.013+lod*.006);
 float glitter=glow((p.x-sun.x+1.15*slope.x)*21.)*glow((look.y-sun.y)*14.);
 float3 C=mix(floorCol,reflection,fres);
 C+=float3(1.157,.414,.061)*glitter*(.48+1.25*slope.z)*S(.0,.063,h);
 C+=float3(.011,.013,.023)*S(.21,.08,mu)*S(.41,.64,slope.z);
 float3 fog=float3(.47,.165,.085)+float3(.492,.245,.079)*glow((p.x-sun.x)*4.6);
 return mix(C,fog,.81*S(.034,.0,h));
}
typedef texture3d<float> Lattice;
float4 voxel(Lattice f,float3 q){return f.sample(samp,q,level(0.));}
// Three pressure regimes. An entraining central jet, a spreading umbrella, and a collar of steam.
float2 plume(Lattice f,float3 p,float t,float H,float W,bool detailed){
 float y=p.y,h=y/H;
 float2 offset=float2(.065,.017)*h*h;
 float2 q=p.xz+offset;
 float r=length(q);
 float rr=length(p.xz);
 float top=S(.57,1.073,h);
 float spread=.033+.157*h+.162*h*h+.076*exp(-.34*t);
 float core=max(r-spread,y-H-.081);
 float crown=.162*glow((r-.23*W)*8.)+.116*glow((r-.713*W)*12.)-.087*glow(r*7.);
 float cap=(length(float2(r,(y-H+.074-crown*top)*2.78))-W)*.57;
 float anvil=max(r-1.12*W,abs(y-H+.141)*2.1-.13);
 float skirt=length(float2(rr-.368*(1.-exp(-t*.214)),(y-.024)*1.81))-.057-.213*S(.01,6.,t);
 skirt=min(skirt,max(abs(y)*2.1-.099,rr-.78*S(.0,8.,t)));
 float d=min(min(core,skirt),min(cap,anvil));
 if(d>.327||y<-.041)return float2(0.,d);
 float3 a=float3(q.x,y-.156*t,q.y);
 float depth=length(float2(r-.315,y-H));
 float3 b=float3(q.x,(y-H)*1.54+.052*t,q.y)/(1.+.27*W);
 b.xz*=1.56-.64*S(1.,13.,t);
 float loft=sat(top+.75*S(.13,.58,r));
 float3 z=mix(a,b,loft);
 if(y<.17)z=mix(float3(p.x,-t*.046+p.y,p.z),z,S(.04,.17,y));
 float4 u=voxel(f,.302*z+float3(.119,.068,.476));
 float4 v=voxel(f,.76*z+.067*u.rbg+.021*t*float3(-.17,.165,.087));
 float4 e=voxel(f,1.789*z+.068*v.gbr);
 float turb=(u.r-.49)*.381+(v.r-.5)*.263+(e.g-.49)*.119+(.57-u.b)*.117;
 if(detailed){
   float4 l=voxel(f,z*4.71+.112*e.rbg);
   turb+=(l.y-.51)*.043+.026*(e.w-.47)+.018*(v.w-.54);
 }
 float amt=S(.046,-.03,d-turb*(.57+.46*sat(y))+.072*(.5-v.b));
 amt*=S(-.016,.031,y)*S(.316,.256,d)*S(-.11,1.3,t);
 amt*=.682+.318*e.y;
 return float2(amt,d);
}
float3 smoke(Lattice tex,float3 ro,float3 rd,float t,float3 sky,float3 key,float flash,float rnd,float H,float W,bool close){
 float d=max(.0,length(ro-float3(0,.55,0))-1.947);
 float dist=rd.y<-.0001?min(-ro.y/rd.y,d+3.89):d+3.89;
 float accum=1.;
 float3 rgb=0.;
 d+=rnd*.016;
 for(int i=0;i<168;i++){
   float3 p=ro+d*rd;
   float2 sample0=plume(tex,p,t,H,W,true);
   float a=sample0.x;
   float stepLen=.018+.013*sat(sample0.y*4.);
   if(a>.006){
     float x=plume(tex,p+.043*key,t,H,W,false).x;
     float y=plume(tex,p+.125*key,t,H,W,false).x;
     float z=plume(tex,p+.29*key,t,H,W,false).x;
     float r=plume(tex,p+.573*key,t,H,W,false).x;
     float visibility=exp(-1.151*x-1.662*y-2.21*z-1.69*r);
     float rim=sat(.23+(a-x)*1.38);
     float steam=S(.274,.081,p.y)*S(.111,.41,length(p.xz));
     float air=sat(.46*p.y+.25*steam);
     float red=glow(5.8*length(p-float3(.027,.123,.022)));
     float3 ambient=mix(float3(.011,.009,.015),float3(.051,.087,.135),air);
     float3 scattering=mix(float3(1.516,.431,.126),float3(1.168,.696,.407),air);
     if(close)scattering*=float3(.642,.824,1.07);
     float3 lit=ambient*(.38+.61*rim+.46*steam)+scattering*visibility*(.194+.773*rim+.16*air);
     lit+=float3(.214,.153,.121)*exp(-.43*x-.81*y-1.62*z-1.31*r)*(.212+.24*rim);
     lit+=float3(.184,.193,.217)*steam*(.21+.41*rim);
     lit+=float3(1.78,.178,.022)*red*red*(.31+.55*abs(sin(t*4.437))+flash*.24);
     lit+=float3(.283,.551,1.32)*flash*exp(-5.*length(p-float3(.051,H*.64,.168)))*(.35+.87*rim);
     float tr=exp(-stepLen*31.*a);
     rgb+=accum*(1.-tr)*lit;
     accum*=tr;
   }
   d+=max(stepLen,min(.098,.49*(sample0.y-.176)));
   if(accum<.006||d>=dist)break;
 }
 return sky*accum+rgb;
}
float arcFlash(Tex no,float2 p,float id){
 float l=p.y;float y=l+.018;
 float2 uv=float2(id,l*.603);
 float4 n=N(no,uv);
 float d=.114*(n.g-.5)+.024*(n.z-.51)+.015*(n.w-.47);
 float f=.03*sin(36.*l+id*.71)+.087*sin(11.*l+id*7.)+d;
 float v=0.;
 for(int j=0;j<5;j++){
   float b=float(j)*.067;
   float t0=.11-b;
   float fork=(j==0?.0:1.)*(.67+hash(id+j))*max(.0,t0-y)*(j%2==0?1.:-1.);
   float x=p.x-.182*(id-.5)-f-fork;
   v+=(glow(1391.*x)+.085*glow(148.*x))*pulse(-.26+.166*hash(id+j),j==0?.234:t0+.024,.039,y)*(j==0?1.:.26);
 }
 return v;
}
kernel void draw(constant Params &u [[buffer(0)]],Data data[[buffer(1)]],Tex noise[[texture(0)]],Tex land[[texture(1)]],texture2d<half,access::write> target[[texture(2)]],Lattice vol[[texture(4)]],uint2 tid[[thread_position_in_grid]]){
 START
 float tt=t-185.;
 bool close=tt>=10.;
 float k=S(.27,10.4,tt);
 float phase=fract(tt*.39);
 float seed=hash(floor(tt*.39)+.7);
 float flash=pulse(.341,.437,.038,phase)*(.86+.14*cos(tt*93.))+.47*pulse(.461,.484,.011,phase);
 float3 ro=float3(-.39+.51*k,.178+.211*k,3.33+.51*k);
 float3 aim=float3(.087,.47+.441*k,0.);
 float lens=1.338+.015*k;
 float H=.124+1.235*(1.-exp(-max(.01,tt-.61)*.229))+.036*tt;
 float W=.109+1.08*S(.46,11.5,tt)+.106*S(12.,19.,tt);
 if(close){
  float h=(tt-10.)/9.;
  float az=.45+1.41*h;
  ro=float3(sin(az)*(1.72+.827*h),2.66+4.95*h,cos(az)*(1.72+.827*h));
  aim=float3(0.,1.138+.132*h,0.);
  lens=1.148+.04*h;
 }
 float2 shake=(N(noise,float2(tt*.129,.14)).gb-.5)*.013*exp(-.71*max(.0,tt-1.));
 float3 fw=normalize(aim-ro),rt=normalize(cross(fw,float3(0,1,0))),up=cross(rt,fw);
 float3 rd=normalize(fw*lens+(p.x+shake.x)*rt+(p.y+shake.y)*up);
 float3 key=normalize(float3(.744,.286,-.529));
 float2 sun=float2(.285-.002*tt,.084);
 float2 q=rd.xy/max(.31,-rd.z);
 if(!close){
   C=sunSea(noise,q,tt,sun)*float3(.229,.289,.531);
   C+=float3(.84,.37,.116)*glow((q.y-sun.y)*327.)*glow((q.x-sun.x)*3.8);
   float2 w=q-float2(-.52+.06*k,.0);
   float4 n=N(noise,w*float2(.89,.27));
   float hill=(.012+.021*(n.g-.5)+.013*(n.z-.5)+.003*(n.w-.5))*glow(w.x*8.9);
   C=mix(C,float3(.005,.007,.013)*(.58+n.a),soft(w.y-hill,.001)*S(-.003,.0,w.y));
   float g=glow((q.x-.031)*16.)*S(.0,-.19,q.y);
   C+=float3(.54,.079,.014)*g*sq(n.b)*S(.5,2.,tt);
 }else{
   float2 globe=(ro-rd*ro.y/min(-.01,rd.y)).xz;
   float4 b=N(noise,globe*.034+float2(.001,.003)*tt,.82);
   float4 c=N(noise,globe*.18+b.zw*.062,1.);
   float r=length(globe);
   float v=S(.611,.898,.47*b.y+.41*b.w+.34*c.g);
   float spec=pow(sat(dot(reflect(rd,float3(0,1,0)),key)),28.);
   C=float3(.005,.042,.076)*(.46+.67*b.g)+float3(.93,.362,.088)*spec*(.16+1.13*c.w);
   C=mix(C,float3(.393,.435,.544)*(.26+.83*c.b),v);
   float f=r-1.72-(tt-10.)*.52;
   C+=float3(.218,.256,.25)*(glow(f*5.)+.54*glow((f+.34)*9.))*(.33+c.g);
   C=mix(C,float3(.21,.232,.314),S(.49,-.212,-rd.y)*.81);
 }
 float rnd=fract(52.982*fract(dot(float2(tid),float2(.06711056,.00583715))));
 C=smoke(vol,ro,rd,tt,C,key,flash*2.6,rnd,H,W,close);
 if(flash>.001&&!close)C+=float3(.677,.839,1.64)*arcFlash(noise,p,seed)*flash*1.922*S(.21,4.,tt);
 C*=1.-.95*S(.11,.461,-p.y)*S(.31,-.36,p.x);
 C*=pulse(185.,204.,.919,t);
 END
}
