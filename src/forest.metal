// FOREST_LIBRARY
float ripples(float2 p,float t){
 float m=0.;
 for(int j=0;j<3;j++){
  float2 q=p*1.22+float2(j*.477,.276*j);float3 a=hash3(floor(q));
  float l=length(fract(q)-.5-.322*(a.xy-.5));
  float f=fract(t*.971+a.z);
  float k=l-.287*pow(f,.68);
  m+=sin(192.*k)*glow(k*60.)*S(.0,.089,f)*sq(1.-f);
 }
 return m;
}
kernel void draw(constant Params &u [[buffer(0)]],Data data[[buffer(1)]],Tex noise[[texture(0)]],Tex land[[texture(1)]],texture2d<half,access::write> target[[texture(2)]],Stand trees[[buffer(4)]],primitive_acceleration_structure scene[[buffer(5)]],uint2 tid[[thread_position_in_grid]]){
 START
 float T=t-117.5;
 float f=S(116.,141.,t);
 float water=.116+.855*f;
 float a=S(115.,132.,t);
 float3 ro=float3(-.342+.49*a,1.247-.156*a,4.716-3.62*a);
 float3 fw=normalize(float3(.077-.121*a,.018+.088*a,-1.));
 float zoom=1.065;
 if(t>=130.){
   float h=S(129.,141.,t);
   ro=float3(.282+.49*h,1.46-.083*h,.712-.079*h);
   fw=normalize(float3( .472-.151*h,-.19+.061*h,-1.));
   zoom=1.42+.134*h;
 }
 float3 rt=normalize(cross(fw,float3(0,1,0))),up=cross(rt,fw);
 float3 rd=normalize(fw*zoom+p.x*rt+p.y*up);
 float3 light=normalize(float3(.177,.317,-1.));
 float zmax=rd.y<0.?min(61.,(water-ro.y)/rd.y):61.;
 float hit=0;
 C=getForest(noise,trees,scene,rd,ro,T,light,zmax,hit);
 bool reflectWater=hit>=zmax-.0006&&zmax<60.99;
 if(reflectWater){
   float3 wp=ro+rd*hit;
   float2 x=wp.xz;float w=ripples(x,T);
   float lod=max(0.,log2(hit*.592));
   float4 wave=N(noise,x*float2(.081,.17)+T*.0032,lod);
   float4 wave2=N(noise,x*float2(.13,.19)-T*.0023,lod);
   float2 nor=.052*(wave.ba-.52)+.022*(wave2.ba-.48);
   nor+=float2(ripples(x+float2(.001,0),T)-w,ripples(x+float2(0,.001),T)-w)*.52;
   nor*=S(13.,1.,hit);
   float3 n=normalize(float3(nor.x,1.,nor.y));
   float3 reflected=reflect(rd,n);reflected.y=max(.014,reflected.y);
   float d;
   float3 env=getForest(noise,trees,scene,reflected,wp+.005*n,T,light,50.,d);
   float fres=.123+.798*pow(1.-sat(dot(-rd,n)),3.);
   C=mix(float3(.003,.019,.016),env*float3(.68,.91,.841),fres);
   C+=float3(.93,.71,.361)*pow(sat(dot(reflected,light)),718.)*.64;
   C+=float3(.105,.153,.156)*sq(w)*.61;
   C=mix(C,sunlit(noise,rd,light,T,hit)*.719,1.-exp(-.057*hit));
 }
 float blur=max(.0,(1.65-hit)*.35);
 for(int j=0;j<3;j++){
   float2 q=rot(p,.143)*float2(162.+j*28.,6.+j*3.);
   q.y+=T*(10.+5.*j);
   float3 h=hash3(floor(q));
   float2 v=fract(q)-.5-.56*(h.xy-.5);
   C+=float3(.016,.022,.023)*soft(abs(v.x)-.027,.078)*soft(abs(v.y)-.123,.132)*S(.74,.97,h.z)*(1.-f);
 }
 if(t>=130.&& !reflectWater)blur+=clamp((hit-3.9)*.2,0.,1.47);
for(int l=0;l<4;l++){
 float2 q=(p+float2(.009*T-.013*sin(.52*T+p.y*3.+float(l)),.011*T-.014*cos(.63*T+p.x*4.)))*(5.+float(l)*4.6);
 float3 rnd=hash3(floor(q));
 float d=length(fract(q)-.5-(rnd.xy-.5)*.77);
 float f=glow(d/(.008+.002*l))*.14+.055*glow(d/.019);
 C+=float3(.97,.83,.43)*f*pow(rnd.z,3.)*(.46+.47*cos(2.1*T+rnd.y*41.));
 }
 if(!reflectWater){
  float a=atan2(rd.x-light.x,-rd.y+light.y);
  float v=N(noise,float2(a*.142,.064+.0011*T)).z;
  C+=float3(.131,.084,.025)*sq(v)*glow(3.*length(rd-light))*S(.811,8.,hit);
 }
 C*=S(140.,139.,t)*S(117.492,118.12,t);
 target.write(half4(half3(C),half(1.+blur)),tid);
}
