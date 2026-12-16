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
// Sweep of the shoulder, delayed wrist reversal, separate primaries with tapered tips.
float feather(float2 p,float2 a,float2 b,float w){
 float2 e=b-a;float f=clamp(dot(p-a,e)/dot(e,e),0.,1.);
 return length(p-a-e*f)-w*(.51+.51*sin(f*PI))*S(1.17,.74,f);
}
float2 arctic(float2 q,float phase){
 float k=sin(phase);
 float2 Q=float2(abs(q.x),q.y);
 float l=.59*k+.13;
 float2 bend=float2(.451*cos(l),.451*sin(l)+.047);
 float theta=.72*sin(phase-.71)-.27;
 float2 tip=bend+float2(.576*cos(theta),.576*sin(theta));
 float u=sat(Q.x/bend.x);
 float y=bend.y*u+.037*sin(PI*u);
 float d=max(abs(Q.y-y)-(.071+.024*sin(u*PI)+.028*u),Q.x-bend.x);
 d=min(d,length(Q-bend)-.123);
 float2 wingDir=normalize(tip-bend);
 float2 norm=float2(wingDir.y,-wingDir.x);
 float a=dot(Q-bend,wingDir);
 float v=dot(Q-bend,norm);
 float joint=max(abs(v-.009*sin(6.*a))-.144*S(.501,-.142,a),max(-.084-a,a-.459));
 d=min(d,joint);
 d=min(d,feather(Q,mix(float2(.042,.0),bend,.55),mix(bend,tip,.56),.098));
 float feathers=0.;
 if(length(Q-bend)<.754){
 for(int j=0;j<11;j++){
   float f=j/10.;
   float2 src=bend+wingDir*(.18-.136*f)+norm*(f-.48)*.163;
   float2 end=tip-wingDir*(.401*pow(f,1.36))+norm*(-.024+.265*f-.083*sin(phase-.42)*f);
   end+=norm*.033*sin(f*4.9);
   float ray=feather(Q,src,end,.019+.016*f);
   d=min(d,ray);feathers=max(feathers,.24*glow(ray*267.));
 }}
 float2 b=q-float2(0.,-.013);
 for(int i=0;i<7;i++){
   float k0=(float(i)-3.)*.021;
   d=min(d,feather(Q,float2(.017,-.108),float2(abs(k0),-.248-.032*abs(k0)*16.),.019));
 }
 float body=length(b*float2(1.,.5))-.082;
 float head=length(q-float2(0.,.111))-.062;
 float beak=feather(q,float2(0.,.137),float2(.001,.205),.021);
 float tail=length(b*float2(1.,.47))-.064;
 float f=min(min(head,body),min(beak,tail));
 if(f<d)feathers=.31*glow((q.x-.037)*62.);
 return float2(min(f,d),feathers);
}
float bird(float2 q,float time,float r){
 float f=sin(time),k=sin(time-.63);
 float2 p=float2(abs(q.x),q.y);
 float2 w=float2(.404,.194+.26*f);
 float2 tail=w+float2(.51-.081*abs(k),-.198+.3*k);
 float d=feather(p,float2(.036,0.),w,.102);d=min(d,length(p-w)-.061);
 d=min(d,feather(p,w,tail,.081));
 d=min(d,length(q*float2(1.,.48))-.079);
 d=min(d,max(p.x-.05+.29*(p.y+.071),abs(p.y+.197)-.083));
 return d;
}
float3 flock(float3 c,float2 p,float t,float scale,float i,float f,float aa){
 float2 q=rot(p,-.13+.057*i);
 q.y+=.052*sin(q.x*5.61+.47*t+i)*sin(i*4.+q.y*6.-.46*t);
 q.x+=.192*q.y+.024*cos(27.*p.y-.8*t);
 q=q/scale*float2(.309,.41)+float2(.34*t+i*19.,-.38*t+i*8.);
 q.y+=.62*sin(.42*q.x+.82*t)+.20*sin(q.x*1.08+.34*t);q.x+=hash(floor(q.y)*41.);
 float2 id=floor(q);float3 rnd=hash3(id);
 float2 b=(fract(q)-.5)*float2(3.22,2.44)-float2(.91,.868)*(rnd.yz-.5);
 float z=.54+.52*rnd.x;
 b=rot(b,.351*sin(rnd.z*42.+t*.71));
 float a=t*(10.82+4.*rnd.x)+rnd.y*34.;
 float m=soft(bird(b/z,a,rnd.y),aa/scale*1.26);
 return mix(c,mix(float3(.001,.002,.005),c*.14,i*.18),m*f*S(.32,.51,rnd.x));
}
float intensity(Data x,float2 st){
 float2 p=clamp(st*float2(144.,19.),0.,float2(143.999,18.999));int k=2048+int(p.x)*20+int(p.y);
 float2 q=fract(p);
 return mix(mix(x[k],x[k+20],q.x),mix(x[k+1],x[k+21],q.x),q.y);
}
KERNEL{
 START
 float T=t-83.;float g=ease((T-6.9)/5.5);
 float h=.024-.425*S(1.,11.,T);float2 sun=float2(.358-.008*T,.092-.0058*T);
 float2 q=rot(p,.008*sin(t))-.0;q.y-=h+.008*sin(t*1.2);
 C=sunSea(noise,q,T,sun);
 C+=float3(.126,.061,.024)*glow((q.y-sun.y)*119.)*glow((q.x-sun.x)*3.1);
 C=mix(C,float3(.002,.009,.021),g*.961);
 for(int i=0;i<4;i++){
  float line=.03*sin(p.x*5.+.8*i+t*.32)+.17*i-.16+.15*p.x*float(i-2);
  float sk=abs(q.y-(line+.252));
  float f=(1.-g*.86)*soft(sk-(.03+.031*i),.04);
  if(f>.001)C=flock(C,p,T,.0073+.0051*i,float(i),f,aa);
 }
 if(T<10.6){
 float2 b=rot(p-float2(-.71+.137*T,.623-.066*T+.039*sin(t*1.46)),-.22+.32*sin(T*.86));
 float w=.055+.029*T;
 float a=TAU*(1.86*T-.083*T*T)+1.22;
 float f=0;float gloss=0.;
 if(length(b)<1.413*w){
 for(int j=-2;j<=2;j++){
  float2 d=arctic(b/w,a+.019*j);f+=soft(d.x,aa/w)*.2;
  gloss+=(glow(d.x*244.)+.73*d.y)*.2;
 }
 float3 ink=float3(.0018,.0037,.0084)+C*.008;
 ink+=float3(.466,.175,.038)*gloss*(.16+.48*sat(2.1*b.x+.45));
 ink+=float3(.028,.010,.006)*glow(length(b/w-float2(.032,.12))*49.);
 C=mix(C,ink,f*S(10.2,8.27,T));}
 }
 if(T>8.){
 float2 a=float2((p.x+.686)/1.373,(p.y+.214)/.546);
 float focus=(T-9.)/12.;
 float2 st=clamp(a,.0,1.);
 float profile=intensity(data,st);
 float4 n1=N(noise,float2(1.52*a.x-.027*T,.67*a.y));
 float2 cell=float2(810.,322.);
 float2 xy=a*cell;xy.x+=hash(floor(xy.y))*8.;
 float3 r=hash3(floor(xy));
 float l=length((fract(xy)-.5)-(r.xy-.5)*.6);
 float s=sqrt(profile/61.2);
 float3 c=mix(float3(.027,.304,.62),gold(),S(.23,.843,s));
 float f=S(.0,.06,a.x)*S(1.,.98,a.x)*pulse(-.012,1.,.013,a.y);
 float m=S(focus+.016,focus-.04,a.x);
 float head=glow((a.x-focus)*264.);
 float dot0=soft(l-.224,.098);
 C+=f*((.062+.29*n1.a+1.36*dot0)*s*c*(.17+.83*m)+head*(.186+2.*s)*cyan())*S(8.,11.,T);
 float grid=abs(fract(a.y*4.+.5)-.5);
 C+=sat(.17*soft(grid-.0036,.007)*S(8.,11.,T)*pulse(-.01,1.01,.008,a.x)*pulse(-.04,1.04,.04,a.y))*float3(.48,.79,.86);
 }
 C*=1.-.94*S(.16,.40,-p.y)*S(.38,-.39,p.x)*pulse(86.,94.,.98,t);C=mix(C,float3(1.1,1.43,1.44),S(84.78,83.,t));
 C*=S(105.,103.4,t);
 END
}
