// ORBIT_LIBRARY
// Prologue. The cover is a single continuous shot, rendered from the same numerical globe.
float3 heavens(Tex n,float2 p,float t){
 float2 w=rot(p,.73);
 float4 k=N(n,w*.074+float2(.025,.18));
 float4 d=N(n,w*float2(.236,.115)+k.zw*.103);
 float4 a=N(n,w*float2(.671,.49)+k.zz*.17);
 float cloud=pow(sat(.367*d.y+.316*a.w+.489*k.z),4.);
 float milky=glow((w.x-.193+.111*k.g)*5.8);
 float3 c=float3(.00086,.0021,.00485);
 c+=mix(float3(.036,.14,.271),float3(.136,.067,.039),S(.16,.85,d.b))*cloud*(.169+1.43*milky);
 c+=float3(.0015,.005,.011)*(.21+.69*k.b)*S(.55,-.56,p.y);
 for(int j=0;j<5;j++){
   float2 u=w*(31.5+37.3*j)+j*14.24;
   float3 v=hash3(floor(u));
   float2 q=fract(u)-.5-(v.xy-.5)*.74;
   float g=glow(length(q)/(.015+.019*j));
   float f=pow(v.z,31.);
   c+=mix(float3(.421,.68,1.22),float3(1.31,.842,.513),v.x)*g*f*(j==0?1.29:.259)*(.173+.576*milky);
 }
 return c;
}
kernel void draw(constant Params &u [[buffer(0)]],Data data[[buffer(1)]],Tex noise[[texture(0)]],Tex land[[texture(1)]],texture2d<half,access::write> target[[texture(2)]],Tex elevation[[texture(3)]],Vapour clouds[[texture(4)]],uint2 tid[[thread_position_in_grid]]){
 START
 t=max(.0,t);
 float h=t*.5;
 float radius=.751+.014*h;
 float2 center=float2(.801-.009*h,-.132+.005*h);
 float2 q=(p-center)/radius;
 float r=length(q);
 float dr=(r-1.)*radius;
 float2 ray=normalize(float2(-.699,.671));
 float2 sun=center+ray*(radius+.003+.011*h);
 float3 light=normalize(float3(ray,-.627));
 float theta=-.486+.032*t;
 float phi=.421;
 float3 E=float3(cos(theta),.0,-sin(theta)),V=float3(sin(theta)*cos(phi),sin(phi),cos(theta)*cos(phi));
 float3 U=cross(V,E);
 float3 R=E*cos(.386)+U*sin(.386);
 U=cross(V,R);
 float3 L=light.x*R+light.y*U+light.z*V;
 float3 sky=heavens(noise,p+float2(t*.002,.0),t);
 float mu=sat(dot(normalize(q),ray));
 float3 air=float3(.026,.189,.629)*(.10+1.75*mu);
 sky+=air*(.35*exp(-67.*max(.0,dr))+.967*exp(-384.*max(.0,dr)));
 sky+=float3(.04,.198,.44)*sq(mu)*exp(-max(.0,dr)*16.)*.174;
 C=sky;
 if(dr<aa*2.){
   float3 m=normalize(float3(q,sqrt(sat(1.-r*r))));
   float3 X=m.x*R+m.y*U+m.z*V;
   float3 planet=globe(noise,land,elevation,clouds,X,m,light,L,V,t+210.,radius,.022);
   float facing=dot(light,m);
   float2 at=float2(.5+atan2(X.x,X.z)/TAU,.5-asin(clamp(X.y,-1.,1.))/PI);
   float z=elevation.sample(samp,at,level(.0)).r;
   float l=land.sample(samp,at,level(.49)).r;
   float4 cl=fb(clouds,17.13*X);
   float4 detail=fb(clouds,X*4.16);
   float4 glints=N(noise,at*4.49,.0);
   float cloud=cyclone(clouds,X,t+210.);
   float spec=glow((m.x+.29)*6.)*glow((m.y-.414)*4.);
   planet+=float3(.003,.018,.034)*(.12+.76*l)*(.42+detail.g);
   planet+=float3(.026,.113,.226)*cloud*(.27+.82*cl.b)*(.41+.82*sat(m.y+.216));
   planet+=float3(.06,.131,.231)*spec*.12;
   float night=S(.062,-.162,facing);
   float coast=glow(z/611.);
   float marks=pow(sat(.78*glints.g+.46*cl.b+.34*detail.g-.121),6.);
   float lamps=l*coast*marks*night*(1.-.81*cloud)*S(.23,.92,glints.r);
   planet+=float3(.929,.438,.104)*lamps*(.09+1.97*pow(glints.r,9.));
   float3 focus=normalize(float3(.023,-.37,.832));
   float angular=acos(clamp(dot(focus,m),-1.,1.));
   float ring=(angular-(.789+.064*t))*radius;
   float4 lightgrain=N(noise,float2(atan2(m.x-.06,m.y+.385),angular)*.881);
   float lane=ring+.0013*(lightgrain.w-.485);
   float3 amber=float3(2.83,.76,.116);
   float width=.0015;
   float energy=.68+.53*lightgrain.w+.46*lightgrain.x;
   float filament=glow(lane/width)+.39*glow((lane-.0041)*1742.)+.21*glow((lane+.0098)*1312.);
   float scatter=glow(ring/.016)*(.151+.74*pow(sat(lightgrain.w+.07),5.));
   float mist=glow(ring/.066)*(.024+.106*cloud);
   planet+=amber*(energy*filament+scatter+mist);
   planet+=float3(4.78,2.42,.91)*glow(lane*1483.);
   planet+=float3(.077,.285,.43)*glow((ring+.166)*8.)*cloud*.51;
   C=mix(sky,planet,S(aa,-aa,dr));
 }
 float2 D=p-sun;
 float dist=length(D);
 float angle=atan2(D.y,D.x);
 float4 brush=N(noise,float2(.087*angle,.00047*t));
 float shaft=pow(sat(.46*brush.g+.62*brush.b),3.);
 float phase=glow(8.*D.x)*glow(6.*D.y);
 C+=float3(1.66,.421,.087)*glow(dr*79.)*glow(dist*4.81);
 C+=float3(1.98,.598,.126)*(glow(dist*21.)+.142*phase*(.31+shaft))*S(-.11,.067,dr);
 C+=float3(12.8,7.2,2.73)*glow(dist*109.)*S(-.018,.003,dr);
 C+=float3(1.471,.521,.13)*glow(451.*D.y)*glow(D.x*5.);
 C+=float3(.421,.157,.048)*glow(51.*D.y)*glow(D.x*4.)*S(-.059,.023,dr);
 C+=float3(.728,.183,.048)*glow(dist*7.)*shaft*.65*S(-.021,.036,dr);
 // Preserve a quiet exposure behind the inscription, with light above and below.
 C*=1.-.817*S(.078,-.144,p.x)*S(.386,.229,abs(p.y));
 C*=S(1.999,1.46,t);
 END
}
