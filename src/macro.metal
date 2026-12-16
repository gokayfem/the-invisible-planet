// FOREST_LIBRARY
float3 rain(Tex n,float2 p,float t,float amp){
 float3 c=0;
 for(int i=0;i<3;i++){
 float2 sp=rot(p,.129)*float2(98.+i*33.,5.+i*5.);
 sp.y+=t*(11.+5.*i);
 float2 id=floor(sp);
 float3 j=hash3(id);
 float2 v=fract(sp)-.5-.57*(j.xy-.5);
 c+=float3(.18,.294,.31)*soft(abs(v.x)-.024,.039)*soft(abs(v.y)-.14,.115)*S(.72,1.,j.z)*.68;
 }return amp*c;
}
float3 backlit(Tex n,float2 p,float t){
 float4 e=N(n,p*.106+float2(.12,.16)+t*.00068,4.);
 float3 c=mix(float3(.006,.032,.031),float3(.11,.254,.066),e.b*e.b);
 for(int i=0;i<4;i++){
 float2 a=(p+float2(t*.004,t*.001))*(3.7+i*3.7)+i*.21;
 float3 k=hash3(floor(a));float d=length(fract(a)-.5-.35*(k.xy-.5));
 float r=.12+.19*k.z;
 c+=mix(float3(.35,.64,.41),float3(1.2,.77,.18),k.x)*pow(k.y,4.)*(.19*soft(d-r,.088)+.049*glow((d-r)*29.))*S(-.31,.37,p.y)*e.g;
 }
 return c*(.32+1.57*glow(length(p-float2(.39,.31))*3.));
}
// Vein network and cuticle relief. Signed distance to the two nearest stomatal cells.
float cellEdge(float2 q){
 float a=3.,b=3.;
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
  float2 r=float2(i,j);float2 p=hash3(floor(q)+r).xy;
  float d=length(fract(q)-r-.5-(p-.5)*.802);
  if(d<a){b=a;a=d;}else b=min(b,d);
 }
 return (b-a);
}
float3 blade(Tex no,float2 P,float3 bg,float t,float easeT){
 float2 q=rot(P-float2(.006,.0),.345);q.x=-q.x;
 float x=q.x;
 float4 g=N(no,q*.478);
 float4 m=N(no,q*1.32+.145);
 float v=q.y-.033*sin(x*5.83);
 float w=.392*pow(sat(sin(x*1.795)),.81)*(.86+.092*sin(14.27*x))+.008*sqrt(sat(x))*(m.b-.58);
 float d=abs(v)-w;
 if(x<0.||d>.002)return bg;
 float a=abs(v);
 float2 st=float2(x+.736*a+.924*a*a+.019*g.g+.004*m.a,a);
 float mid=glow((v+.00115*m.g)/(.00182+.0051*x));
 float vein=glow((fract(st.x*7.67)-.5)*24.);
 float sub=glow(sin((st.x-st.y*.51)*144.+g.b*4.)*18.);
 float micro=glow(cellEdge(st*124.+m.w)*8.);
 float shadow=.76+.28*m.a+.15*g.b-.14*g.w+.17*m.r;
 float green=sat(.71*g.g+.64*g.a-.162);
 float3 base=mix(float3(.017,.054,.005),float3(.213,.439,.028),.33+.59*green);
 base*=shadow*(.24+.76*S(-.209,.18,v))*(.57+.58*m.b);
 base+=float3(.166,.193,.028)*(.163*micro+.11*sub+.267*vein+.81*mid);
 base+=float3(.63,.77,.102)*glow(d*653.)*.67;
 float fres=pow(sat(.671+.28*g.y+.19*(m.b-.67)),8.);
 base+=float3(.119,.189,.205)*fres*(.11+.546*m.w);
 for(int j=0;j<3;j++){
   float2 u2=q*(j==0?13.:j==1?35.:91.);
   float3 r=hash3(floor(u2)+float(j));
   float2 pt=fract(u2)-.5-.37*(r.xy-.5);
   float R=.278*pow(r.z,2.2);
   if(R<.039)continue;
   float e=length(pt);float2 z=pt/R;
   float top=soft(e-R,.018);
   float3 n=normalize(float3(z,sqrt(sat(1.-dot(z,z)))));
   float3 ref=reflect(float3(0.,0.,-1.),n);
   float3 gl=base*.71+float3(.22,.37,.136)*pow(sat(-z.y),5.);
   gl+=float3(1.26,1.63,1.31)*pow(sat(dot(ref,normalize(float3(.27,.94,.05)))),31.);
   gl+=float3(.53,.717,.582)*pow(1.-n.z,3.)*.27;
   base*=1.-.58*soft(length(pt+float2(.17,.21)*R)-R,.069);
   base=mix(base,gl,top);
 }
 return mix(bg,base,soft(d,.0013));
}
kernel void draw(constant Params &u [[buffer(0)]],Data data[[buffer(1)]],Tex noise[[texture(0)]],Tex land[[texture(1)]],texture2d<half,access::write> target[[texture(2)]],Stand trees[[buffer(4)]],primitive_acceleration_structure scene[[buffer(5)]],uint2 tid[[thread_position_in_grid]]){
 START
 t-=105.;
 float f=ease((t+.63)/12.6);
 float fall=11.16;float s=max(t-fall,0.);
 float2 pos=float2(.237-.48*f,.134+.026*sin(t*.712)+.077*f);
 float scale=1.038+.656*f;
 float2 P=(p-pos)/scale;
 P.y-=.019*sin(34.*s)*exp(-s*5.);
 C=backlit(noise,p+float2(.055*t,.006*t),t)*float3(.381,.619,.703);
 C+=float3(.213,.172,.065)*glow(length(p-float2(.46,.338))*4.72);
 C=blade(noise,P,C,t,f);
 float blur=clamp(.06+abs(P.x+.18)*(P.x<-.2?2.7:1.1),.0,1.29);
 float detach=S(10.56,11.22,t);
 float stretch=.031*sin(t*4.1)+.32*detach*S(11.62,11.16,t)-.083*sin(s*19.)*exp(-4.*s);
 float rad=.093+.061*S(.4,10.7,t);
 float yy=-rad*(.899+.467*detach)-2.28*s*s;
 float2 p0=P-float2(.012+.006*sin(2.*t),yy);
 float2 q=p0*float2(1.+.27*stretch,1.-.48*stretch)/rad;
 q.x*=1.+.47*pow(sat(q.y),3.)*S(.31,.0,s);
 float d=length(q)-1.;
 float r=length(q);
 float bridge=sdseg(P,float2(.006,.0),float2(.012,yy+.07))-.018*S(11.32,10.85,t)-.007;
 bridge=max(bridge,s-.062);
 if(d<.004||bridge<0.){
   float3 n=normalize(float3(q.x*(1.+.27*stretch),q.y*(1.-.48*stretch),sqrt(sat(1.-r*r))));
   float3 eye=float3(0.,0.,-1.);
   float3 inside=refract(eye,n,1./1.333);
   float3 exitN=normalize(n-2.*inside*dot(n,inside));
   float3 rd=normalize(refract(inside,-exitN,1.333)+.00001);
   float3 R=reflect(eye,n);
   float3 sun=normalize(float3(.183,.317,-1.));
   rd.xz=rot(rd.xz,-.12+.029*t);
   float hit;
   float3 transmitted=getForest(noise,trees,scene,rd,float3(.0,1.118,3.95),t,sun,rd.y<-.015?min(60.,-.92/rd.y):60.,hit);
   if(rd.y<-.015&&hit>=(-.92/rd.y)-.001){
     float3 point=float3(.0,1.118,3.95)+hit*rd;
     float2 ripple=N(noise,point.xz*.18+t*.002,.97).zw-.51;
     float3 reflected=reflect(rd,normalize(float3(.093*ripple.x,1.,.075*ripple.y)));
     float rdist=0.;
     transmitted=getForest(noise,trees,scene,reflected,point,t,sun,60.,rdist)*float3(.464,.627,.61);
   }
   float fr=.023+.943*pow(1.-n.z,4.12);
   float3 env=backlit(noise,R.xy+.173,t)*1.2;
   float3 col=mix(transmitted*.917,env,fr);
   float3 key=normalize(float3(.43,.84,.39));
   col+=float3(.84,1.04,1.26)*(1.87*pow(sat(dot(R,key)),184.)+.34*pow(sat(dot(R,key)),34.));
   col+=float3(.19,.301,.282)*glow((d+.017)*119.)*(.32+.52*abs(n.y));
   col+=float3(.567,.894,.647)*glow((d+.12)*39.)*S(-.63,-.978,n.y);
   col+=float3(.198,.375,.37)*glow((R.y-.817)*48.)*S(.8,.33,abs(R.x));
   col*=1.-.56*S(.65,1.,q.y);col+=float3(.12,.165,.038)*glow((q.y-1.12)*13.);
   float m=soft(min(d,bridge*4.5),.007);
   C=mix(C,col,m);blur=mix(blur,.032+.134*r*r,m);
 }
 for(int j=0;j<4;j++){
  float x=.003+.013*j;
  float R=length(P-float2(x,-.021-1.882*sq(max(.0,s-.15*j))));
  C+=float3(.37,.583,.49)*glow((R-.006)*1001.)*S(.21,.44,s);
 }
 C+=rain(noise,p,t,.146);C*=S(0.,1.06,t)*S(12.5,12.153,t);
 C*=1.-.954*S(.12,.424,-p.y)*S(.12,-.343,p.x)*S(10.94,9.84,t);
 target.write(half4(half3(C),half(1.+blur)),tid);
}
