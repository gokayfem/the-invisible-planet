// Light transport and particulate layers in a column of open ocean.
float3 water(Tex no,float2 p,float t,float strength){
 float2 ray=p-float2(.29+.13*sin(t*.19),.76);
 float dist=length(ray); float2 w=float2(ray.x/(-ray.y+.12),t*.012);
 float g=.0;
 for(int i=0;i<6;i++){
  float s=.19*i;
  float4 nn=N(no,w*float2(.192+s*.19,.33)+float2(s*.45,.016*t+s),.7);
  g+=pow(nn.g*.51+nn.b*.49,3.)*(.21+.2*nn.a);
 }
 float3 c=float3(.002,.007,.014)+float3(.004,.18,.28)*exp(-1.63*dist)*(.57+1.9*g);
 c+=float3(.025,.2,.222)*pow(1.-sat(dist/1.52),3.)*(.34+3.2*g);
 c+=float3(.07,.48,.61)*glow(dist*4.)*(.47+g);
 c+=float3(.003,.013,.021)*N(no,p*.134+t*.002).b;
 return c*strength;
}
float3 snow(float2 p,float t){
 float3 c=0;
 for(int i=0;i<5;i++){float sc=5.+i*i*3.6; float2 m=p; m.y+=sin(i*3.+t*.25)*.025;float blur=i==0?.048:i==1?.015:.008;
 c+=stars(m,sc,t*.54,blur,float2(-.006-i*.0003,-.054/(1.+i)))*float3(.11,.245,.27)*(.47+.11*i);}
 return c;
}
// An articulated fusiform body. Axial wave, tail fork, dorsal and ventral fins.
float2 fishshape(float2 p,float time){
 float x=p.x;float k=sat(.5-x*.55);
 float yy=p.y-.085*k*k*sin(5.4*x+time)-.016*sin(x*2.8);
 float body=clamp(x+.72,0.,1.44)/1.44;
 float h=.242*sqrt(sat(4.*body*(1.-body)))*(.38+.93*body);
 float d=max(abs(yy)-h,abs(x)-.72);
 float tail=max(max(-1.13-x,x+.55),abs(yy)-(.037+(-x-.55)*.466));
 tail=max(tail,-x-.876-.94*abs(yy));
 float dors=max(max(x-.15,-.27-x),max(-yy,yy-.41+1.3*abs(x-.027)));
 float anal=max(max(x+.15,-.49-x),max(yy,-yy-.225+.65*abs(x+.34)));
 return float2(d,min(tail,min(dors,anal)));
}
float3 school(float2 p,float t,float sz,float depth,float3 c,float focus,float aa){
 float a=.11+.065*sin(t*.24+depth);
 p.y+=.51*sz*sin(8.2*p.x+depth+t*.52)*sin(9.*p.y-.29*t+3.2*depth);
 p.x+=sz*.73*sin(p.y*18.+t*.62+depth*3.);
 float2 g=rot(p,-a)/sz*float2(.355,.88)-float2(.36*t+depth*19.8,depth*78.23);
 g.y+=.087*sin(g.x*.78+t*.5)+.048*sin(g.x*2.2);g.x+=hash(floor(g.y)+5.3)*4.9;float2 id=floor(g);float3 v=hash3(id);
 float2 q=(fract(g)-.5-.32*(v.xy-.5))*float2(2.8,1.13);
 q.y+=.037*sin(t*1.4+v.z*21.)+.021*sin(p.x*5.+t);
 q.x+=.11;
 q=rot(q,-.115*sin(1.4*t+v.y*34.));
 float scale=.57+v.z*.374;
 float2 f=fishshape(q/scale,t*(5.+v.z*3.6)+v.y*27.);
 float aa2=max(.008,aa/sz*.76+focus);
 float body=soft(f.x,aa2),fin=soft(f.y,aa2);
 float3 out=.22*c+float3(.001,.008,.011)*(1.+depth*.2);
 out+=float3(.06,.165,.173)*(v.y*.79+.21)*soft(abs(f.x)-.026,aa2)*S(.0,.17,q.y);
 float m=.13*sq(.65+.35*sin(t*4.+v.z*54.))*(.45+.65*v.x);
 out+=float3(.22,.69,.95)*glow((q.y+.085)*37.)*m*soft(f.x,aa2)*smoothstep(.2,.53,v.y);
 float shine=pow(sat(cos(v.y*68.+p.x*3.+t*2.86)),18.);
 out+=float3(.16,.42,.56)*glow((q.y-.037)*29.)*shine*sat(sz*12.);
 return mix(c,out,max(body,fin*.62)*(.93-.18*depth)*S(.03,.21,v.x));
}
// Axial kinematics, ellipsoidal sections, a curved operculum and two corneas, in object space.
float spine(float x,float t){
 float w=sat(.515-.79*x);
 return w*w*(.091*sin(x*5.8+t)+.046*sin(x*2.85+.5*t));
}
float3 fishLocal(float3 p,float t){
 p.z-=spine(p.x,t);
 p.y+=.011*cos(p.x*4.)+.014*sq(sat(.44-p.x))*sin(t-4.*p.x);
 return p;
}
float fishH(float x){
 float u=clamp(x/.702,-1.,1.);
 float h=.182*sqrt(sat(1.-u*u))*(.91+.48*u+.105*cos(2.4*u));
 return h+.029*S(-.39,-.695,x);
}
float fishWidth(float x){return .607+.182*S(.04,.579,x);}
float3 eyeC(){return float3(.514,.038,.085);}
float bodyField(float3 p,float t){
 p=fishLocal(p,t);
 float h=fishH(p.x);
 float r=length(float2(p.y,p.z/fishWidth(p.x)));
 float d=(r-h)*.64;
 if(p.x<-.667)d=max(d,-p.x-.732);
 if(p.x>.633){
  float h0=(length(float3((p.x-.536)*.922,p.y,p.z*1.218))-.154)*.78;
  d=mix(d,h0,S(.633,.695,p.x));
 }
 float gill=p.x-.285+.108*sq(6.*p.y)-.022*sin(12.*p.y);
 d+=.0041*glow(140.*gill)+.0027*glow(164.*(gill-.054));
 float jaw=p.y+.084-.49*(p.x-.53)-.012*sin(15.*p.x);
 d+=.0052*glow(jaw*187.)*S(.467,.59,p.x);
 float eye=length(float3(p.xy,abs(p.z))-eyeC())-.082;
 return min(d,eye*.78);
}
float3 silver(Tex no,float3 m,float3 r,float3 n,float t,float3 eye,float aa){
 float x=m.x,y=m.y;float h=fishH(x);
 float a=clamp(y/max(h,.032),-.998,.998);
 float2 p=float2(x,asin(a)*.173);
 float4 V=N(no,p*float2(.604,1.39)+.45,.26);
 float4 G=N(no,p*float2(1.813,2.574),.48);
 float3 R=reflect(r,n);
 float3 key=normalize(float3(-.294,.786,.534));
 float edge=pow(1.-sat(dot(n,-r)),3.);
 float3 cyanLight=float3(.286,.884,1.13);
 float3 amber=float3(.723,.456,.161);
 float sun=pow(sat(R.y+.16),4.)*(.21+V.b);
 float3 shell=mix(float3(.002,.011,.016),float3(.013,.083,.094),sat(a+.17));
 float op=x-.285+.108*sq(6.*y)-.022*sin(12.*y);
 float scMask=S(.005,-.038,op);
 // Narrow, overlapping rows of scales. Vary their projection along the flank.
 float2 st=p;st.x+=.036*a*a+.014*sin(p.y*13.)+.004*V.z;
 st*=float2(58.,83.);
 st.x+=floor(st.y)*.5;
 float2 id=floor(st);
 float2 uv=fract(st)-.5; float3 scale=hash3(id);
 float width=.46-.667*uv.y*uv.y;
 float gap=uv.x+width;
 float scaleMask=sat(1.-S(.00097,.009,aa));
 float mount=glow(gap*11.)*scaleMask;
 float3 gn=normalize(n+.057*(V.rgb-.5)+scMask*(.12*float3(uv.x,uv.y,.23)+.115*(scale-.5)));
 R=reflect(r,gn);
 float frost=pow(sat(dot(R,key)),17.)+glow((R.y-.92)*19.)*.49;
 float lateral=y-.013-.035*sin(4.*x)-.012*x;
 float line=glow(lateral*95.);
 float silver=.07+.48*S(.38,-.24,a)+.75*glow((a+.13)*3.63);
 float3 interference=.5+.5*cos(float3(.04,2.36,3.78)+8.2*a+.82*x+1.23*t*.12+V.g*3.+4.6*gn.x);
 float3 irid=mix(float3(.172,.426,.52),float3(.36,.67,.54),interference);
 float glint=sq(sat(dot(R,normalize(float3(.1,.42,1.)))))+.19*frost;
 float stripes=pow(.5+.5*sin(46.*x+4.1*a+3.*V.b),4.)*S(-.08,.54,a)*scMask;
 float mottled=(.43+.75*G.b+.23*V.a+.29*G.r)*(.83+.17*V.a-.55*stripes);
 shell+=silver*irid*(.11+.44*glint+sun*.31);
 shell*=.74+(.27*scale.g+.17*mount)*scMask;
 shell+=cyanLight*scMask*(.041*line+.057*mount*silver);
 shell+=float3(.32,.124,.056)*glow((a+.14)*27.)*scMask*.21;
 shell*=mottled*(.65+.24*sat(n.y)+.64*sq(R.x));
 shell+=frost*cyanLight*(.23+.31*V.b+.19*scale.r)*(.27+mount*scMask);
 shell+=cyanLight*edge*(.15+.36*sat(n.y));
 // Bony gill plate catches the moving overhead key.
 float band=op-.019*sin(14.*y);
 for(int i=0;i<4;i++){
  float cut=band-.027*i+.003*sin(38.*y+i*.63);
  shell*=1.-(.81-.14*i)*glow(cut*399.);
  shell+=mix(cyanLight,amber,.39)*glow((cut-.0074)*270.)*(.091+.145*V.g);
 }
 float jaw=m.y+.084-.49*(x-.53)-.012*sin(15.*x);
 shell*=1.-.95*glow(jaw*262.)*S(.458,.58,x);
 shell+=float3(.25,.122,.087)*glow((jaw+.009)*271.)*S(.49,.613,x);
 float nose=length((m.xy-float2(.637,.036))*float2(.713,1.));
 shell*=1.-.92*soft(nose-.0074,.0025);
 shell+=float3(.072,.194,.179)*glow(469.*(nose-.011));
 // The eye is a separate solid with a view-dependent pupil and a wet outer surface.
 float3 q=float3(m.xy,abs(m.z))-eyeC();
 float dl=length(q);float3 normal=normalize(q);
 float rr=length(float2(q.x-.023,q.y+.005));
 float ring=length(q.xy);
 shell*=1.-.837*glow((ring-.089)*72.);
 shell+=amber*.26*glow((ring-.103)*294.)*S(-.008,.069,q.y);
 if(dl<.0844){
  float2 b=q.xy-float2(.014+.004*sin(t*.64),.001);
  b.x-=.045*(q.z-.068);
  float rad=length(b);float angle=atan2(b.y,b.x);
  float speck=N(no,float2(angle*.23,rad*1.76)).a;
  float radial=.6+.24*sin(angle*137.+speck*3.)+.16*sin(259.*angle+rad*28.);
  float3 iris=mix(float3(.031,.134,.157),float3(1.05,.674,.264),sat(.75*speck+.35-.51*normal.y));
  iris*=radial*radial*(.24+sat(-normal.y+.37));
  iris+=.54*amber*glow((rad-.048)*610.)+cyanLight*.24*glow((ring-.076)*920.);
  float3 pupil=float3(.00053,.001,.0021)+float3(.003,.012,.014)*glow((rad-.029)*102.);
  iris=mix(pupil,iris,S(.043,.046,rad));
  iris*=.074+.926*S(.082,.068,ring);
  float3 ref=reflect(r,normal);
  float4 refl=N(no,ref.xy*.061+float2(.35,.003*t));
  float y0=ref.y+.031*sin(9.*ref.x+t*.19)+.12*refl.b;
  iris+=cyanLight*(.19+.78*sq(refl.a))*glow((y0-.738)*11.)*S(-.22,.54,ref.z);
  iris+=float3(.36,.85,1.26)*sat(normal.y)*.27;
  iris+=float3(1.1,1.73,1.95)*(1.71*pow(sat(dot(ref,key)),384.)+.35*pow(sat(dot(ref,normalize(float3(.25,.71,.66)))),480.));
  shell=mix(shell,iris,S(.0844,.082,dl));
 }
 // Photophores embedded inside dark-edged sockets, in two irregular rows.
 for(int j=0;j<2;j++){
  float x0=(x+.54)*(j==0?18.4:13.1);
  float b=hash(floor(x0)+36.*j);
  float w=pulse(-.55,j==0?.434:.232,.039,x);
  float2 g=float2((fract(x0)-.5)*.053,y+h*(.654+.179*j)-.008*sin(x*16.+j)-.003*b);
  float rad=length(g)*(.75+.57*b);
  float intensity=(.37+.58*b+.24*sin(.61*t+6.*b))*w;
  shell*=1.-.84*glow(rad*69.)*w;
  shell+=float3(.105,.91,1.26)*intensity*(.087*glow(rad*39.)+1.7*glow(rad*265.)+.055*glow((rad-.009)*912.));
 }
 return shell;
}
float3 lantern3D(Tex no,float2 p,float t,float3 bg,float aa,thread float &coc){
 float f=ease((t-41.)/8.5);
 float tt=t*4.57;
 float yaw=.612-.764*f+.055*sin(tt*.54);
 float3 right=float3(cos(yaw),0.,-sin(yaw));
 float3 back=float3(sin(yaw),0.,cos(yaw));
 float3 up=float3(0.,1.,0.);
 float3 look=mix(eyeC(),float3(-.114,0.,0.),f*.942);
 float range=1.05+2.14*f;
 float3 ro=look+range*back+float3(.02,-.21+.325*f,0.);
 float3 fw=normalize(look-ro);
 up=normalize(cross(right,fw));
 float2 s=rot(p-float2(.02+.106*f,.046+.048*sin(tt*.24)),.071+.034*sin(t*1.36));
 float3 rd=normalize(fw*1.57+right*s.x+up*s.y);
 float d=max(.01,length(ro)-1.118);float h=.01;
 for(int j=0;j<76;j++){
   h=bodyField(ro+rd*d,tt);if(h<.000131||d>range+1.21)break;
   d+=max(.000083,h*.851);
 }
 float3 C=bg;
 float3 P=ro+rd*d;
 float focus=dot(eyeC()-ro,fw)-.072;
 float z=99.;
 if(h<.000131){
  const float2 e=float2(.000194,0.);
  float3 n=normalize(float3(bodyField(P+e.xyy,tt),bodyField(P+e.yxy,tt),bodyField(P+e.yyx,tt))-h+1e-8);
  float3 m=fishLocal(P,tt);
  C=silver(no,m,rd,n,tt,ro,aa*range*.74);
  C+=float3(.003,.026,.045)*sat(d-1.)*.33;
  z=d;
 }
 // Flexible translucent fin membranes intersected independently of the opaque body.
 float df=(-ro.z)/rd.z;
 float lo=df-.211/max(.016,-rd.z),hi=df+.211/max(.016,-rd.z);
 for(int it=0;it<13;it++){
  float3 pos=ro+df*rd;
  if(pos.z>spine(pos.x,tt))lo=df;else hi=df;
  df=.5*(lo+hi);
 }
 if(df>0.&&df<z+.003){
  float3 m=fishLocal(ro+df*rd,tt);
  float x=m.x,y=m.y;
  if(x>-1.19&&x<.33){
   float v=sat((-x-.604)*2.08);
   float caudal=max(max(-x-1.147,x+.564),abs(y)-(.021+.202*pow(v,1.42)));
   caudal=max(caudal,-x-.879-1.13*abs(y));
   float u=sat((x+.328)/.47);
   float height=.154*pow(u,.67)*S(1.,.74,u);
   float dors=max(max(x-.14,-.328-x),max(y-fishH(x)-height,-y+.062));
   float anal=max(max(x+.076,-.574-x),max(-y-fishH(x)-.074*sin(PI*sat((x+.574)*2.)),y+.032));
   float d1=min(caudal,min(dors,anal));
   if(d1<.003){
    float2 anchor=caudal<min(dors,anal)?float2(-.563,0.):dors<anal?float2(.16,.105):float2(-.108,-.064);
    float2 v=m.xy-anchor;
    float a=atan2(v.y,-v.x);float l=length(v);
    float ray=sin(a*103.+2.23*sin(l*12.12)+.097*sin(125.*a));
    float3 fin=bg*.47+float3(.046,.218,.29)*(.16+.23*sq(ray)+.087*ray+.34*glow((d1+.004)*242.));
    C=mix(C,fin,soft(d1,aa*range*.81));z=min(z,df);
   }
  }
 }
 float t0=(.15-ro.z)/rd.z;
 if(t0<z+.018){
   float2 q=(ro+t0*rd).xy-float2(.242,-.025);
   q=rot(q,-.41-.18*sin(tt*.65));
   float v=sat(-q.x/.313);
   float d1=max(abs(q.y+.038*sin(v*PI))-.051*sqrt(sat(v))*S(1.,.74,v),max(q.x,-q.x-.313));
   if(d1<aa){
    float r=.5+.5*cos(121.*atan2(q.y+.02,-q.x)+7.*v);
    C=mix(C,C*.336+float3(.035,.121,.14)*(.36+.69*r+.45*glow(414.*d1)),soft(d1,aa*range*.76)*.91);
    z=min(z,t0);
   }
 }
 if(z<50.)coc=clamp(abs(z-focus)*(2.01-f*.96)-.13,0.,1.32);
 else coc=.681+.4*(1.-f);
 return C;
}
// Suspended particulates with depth-stratified flow, below the sunlit layer.
float3 drift(float2 p,float t,float amount){
 float3 c=0;
 for(int j=0;j<8;j++){
  float x=(j+.5)/8.;
  float2 q=p+.044*float2(sin(t*.374+x*5.+p.y*3.),cos(t*.25+4.*p.x+x*3.));
  float2 grid=q*mix(4.,73.,x*x)+float2(t*(.226+.176*x),-.39*t+j*24.186);
  float3 r=hash3(floor(grid));
  float2 k=fract(grid)-.5-(r.xy-.5)*.727;
  float d=length(k);
  float size=mix(.057,.014,S(.0,.23,x))+.004;
  float lum=sq(r.z)*r.z*(.65+.35*cos(r.x*7.1+1.61*t));
  float v=glow(d/size)*(.55+.45*soft(d-size,.007))+glow((d-size)*182.)*.22;
  c+=mix(float3(.097,.354,.59),float3(.612,.923,.819),r.x)*v*lum*(.064+.48*x);
 }
 return c*amount*(1.+.77*p.y);
}
float3 rays(Tex no,float2 p,float t){
 float2 q=p-float2(.23+.061*sin(.241*t),.738);
 float a=atan2(q.x,-q.y);
 float f=.0;
 for(int j=0;j<5;j++){
  float l=.25+.11*j;
  float2 w=float2(a*(.21+.045*j)+.0037*t,l+.002*t);
  float4 r=N(no,w,.72);
  f+=pow(max(.01,.68*r.z+.318*r.g),4.);
 }
 return float3(.08,.301,.328)*f*pow(sat(.69+p.y*.684),2.23)*glow(a*.83);
}
// Transparent medusa. Front and rear bell surfaces, radial canals, scalloped rim,
// dangling marginal tentacles and four frilled oral arms.
float3 animal(Tex no,float2 v,float time,float3 c,float seed,float scale){
 float swing=time*1.837+seed;
 float drive=.5+.5*sin(swing-.5*cos(swing));
 float2 p=v; p.y-=.073*sin(swing+.43);
 p.x+=.043*p.y*sin(p.y*1.84+.71*time);
 float W=.804+.212*drive;
 float H=.838-.145*drive;
 float x=p.x/W;
 float r=sqrt(sat(1.-x*x));
 if(abs(x)>1.69||p.y>1.16||p.y< -3.95)return c;
 float4 noise=N(no,p*.34+seed,.6);
 float3 thin=float3(.094,.438,.673);
 float3 core=float3(.988,.265,.069);
 float3 rimColor=float3(1.22,.556,.25);
 float3 k=0;
 float a=asin(clamp(x,-.9999,.9999));
 float yy=p.y-.053*sin(17.*a+.34*sin(time))*.34;
 float3 q=float3(x,yy/H,0.);
 float d=length(q.xy);
 float sub=cos(a*27.)*.012;
 float rim0=.157*r*sin(.74+seed)+.025*sin(23.*a+seed)+sub;
 if(d<1.13&&yy>-.3){
   float z=sqrt(sat(1.-d*d));
   float3 n=normalize(float3(q.x,q.y,z));
   float fr=pow(1.-z,3.);
   float radii=atan2(q.x,z+.002);
   float hf=S(-.035,.006,yy+rim0);
   float4 rip=N(no,float2(radii*.233+.67,yy*.47));
   float vein=sin(radii*12.+.292*sin(yy*6.42)+.53*rip.g);
   float fringe=glow((d-1.)*163.)+.22*glow((d-.963)*173.);
   float score=glow(vein*5.)+.32*glow(sin(radii*49.+rip.y*2.)*9.);
   float3 film=thin*(.039+.61*fr+.36*fringe)+rimColor*.057;
   float spots=pow(sat((noise.w-.49)*2.2),4.)*S(.34,.93,d);
   film+=float3(.69,.97,1.3)*spots*.63;
   film+=rimColor*score*(.14+.23*rip.b)*(.26+.74*S(1.,.1,yy));
   film+=float3(.29,.615,.89)*pow(sat(dot(n,normalize(float3(-.37,.86,.41)))),19.)*(.27+.64*noise.b);
   k+=film*hf*S(1.02,.992,d);
   k+=(.43*rimColor*glow((yy+rim0)*87.)+.32*thin*glow((yy-rim0)*79.))*S(1.015,.97,abs(x));
   float2 xy=float2(x,yy-.217);
   float dome=length(xy*float2(1.,1.65));
   float ang=atan2(xy.x,.33-dome);
   float lobes=pow(sat(.52+.47*sin(ang*11.+4.*noise.w)),2.);
   k+=core*glow(dome*2.71)*(.052+.51*noise.b+lobes*.9)*S(.73,.17,dome);
 }
 if(yy<.32){
  float Y=-yy;
  for(int j=0;j<38;j++){
    float id=float(j);
    float f=hash(id+seed+11.);
    float az=TAU*(id+.13)/38.;
    float edge=sin(az);
    float root=-rim0*cos(az);
    float top=exp(-1.76*max(0.,Y));
    float stream=Y+.53*sin(.93*time);
    float xx=edge*(.795+.26*drive*top)+(.068+.041*f)*sin(stream*3.2+az+.59*time)+.063*cos(2.37*stream+az);
    xx+=.082*sin(1.481*Y+time*1.34+f*.65)*S(.07,.73,Y)+.017*sin(Y*12.+id+time);
    xx=mix(edge*W,xx,S(.0,.32,Y));
    float z=p.x-xx;
    float wid=.0023+.0035*f;
    float val=glow(z/wid)+.047*glow(z*32.);
    k+=mix(thin,rimColor,f)*val*S(.16,-.04,p.y+root)*S(.78+2.911*f,.0,Y)*(.18+.24*noise.b)*(.52+.48*cos(az));
  }
  for(int j=0;j<4;j++){
    float i=float(j);
    float d=i-1.5;
    float ta=Y*6.2-time*1.76+i*2.69;
    float y=Y+.165*noise.z;
    float u=p.x-.081*d*(1.+.59*y)-.069*sin(ta*.54)-.061*sin(.5*i+time+y*2.3);
    float width=.1+.054*sin(ta*2.);
    float frill=sin(ta*4.3+sin(ta*.79)+noise.w*3.);
    float x=u-.038*frill;
    float valley=glow((abs(x)-width*.56)*82.);
    k+=mix(core,rimColor,.21+.23*frill)*(.065*glow(x*7.)+.12*valley+.061*glow(u*41.))*(.38+noise.w)*S(2.43-.27*abs(d),.11,Y)*S(.33,.05,yy);
  }
 }
 return c+k*scale;
}
KERNEL{
 START
 float2 q=p; C=water(noise,p,t,.59);
 float blur=0;
 if(t<23.){
  C=water(noise,p*1.24-.11,t,.175)+rays(noise,p,t)*.341+snow(p,t)*.22;
  C*=S(15.,17.,t)*S(23.,21.6,t);
 }else if(t<41.){
  float rise=ease((t-31.)/11.);
  float tt=t-23.;q=rot(p,.065-.008*tt);
  C=water(noise,q,t,.58)+rays(noise,q,t)*.68;
  for(int i=0;i<8;i++){
   float k=float(i)/7.;float s=.0023*exp(3.14*k)*(1.+.045*tt);
   float2 pp=q;pp.x+=.06*k*sin(t*.25);
   float x=pp.x;
   float yy=-.22+.15*k+(.28+.27*k)*rise-.13*x-.051*sin(6.*x+k*3.-t*.4)-.044*sin(1.83*x+t*.44);
   float d=pp.y-yy;
   float w=.058+.12*k+.04*sin(x*5.+k);
   float band=soft(abs(d)-w,.08+.062*k);
   pp.y-=yy;
   if(band>.01){float3 cloud=school(pp,t,s,k*2.,C,0.,aa);
   C=mix(C,cloud,band);C+=cyan()*.0035*band*pow(N(noise,pp*float2(.68,1.97)+t*.02).a,4.);
   }
  }
  float2 nearQ=rot(q-float2(.02,.2+rise*.113),-.23);
  float3 school2=school(nearQ,t,.142,.11,C,.034,aa);
  C=mix(C,school2,.83*S(36.,40.99,t)*S(.43,.04,abs(nearQ.y)));
  C+=snow(p,t)*.45;C*=S(23.,24.3,t);
 }else if(t<49.5){
  float g=ease((t-41.)/8.5);
  C=water(noise,q,t,.56)+rays(noise,q,t)*.78;C=school(q-.26,t,.104,2.,C,.115,aa);
  C=school(q+.26,t,.064,1.,C,.14,aa);
  C=lantern3D(noise,p,t,C*.69,aa,blur)+snow(p,t)*.39;
 }else if(t<57.){
  float g=t-49.5;
  C=water(noise,p,t,.156)+rays(noise,p,t)*.15;
  C=animal(noise,rot(p+float2(.52,.085-.044*g),-.17)/.105,t*.79,C,1.,.38);
  C=animal(noise,rot(p-float2(.55,-.36+.055*g),.14)/.153,t*.65,C,4.,.51);
  C=animal(noise,rot(p-float2(.028+.02*g,-.11+.069*g),-.23+.03*g)/(.32+.012*g),t,C,2.,.9);
  C+=snow(q,t)*.35; C=mix(C,water(noise,p,t,.19),S(55.1,57.,t));
 }else if(t<73.5){
  float tt=t-57.;float n=ease((t-63.4)/5.4); float st=(t-57.)/16.5;
  float2 cxy=p;
  C=water(noise,p,t,.19);float layer=0;
  // The same measured day and night depths set the focal plane of each animated section.
  for(int i=20;i>=0;i--){
   int j=(i+10)%21;
   float day=data[5004+j*4+1],night=data[5004+j*4+2];
   float dep=mix(day,night,n);float z=float(i)*.128;
   float x=(p.x-.055*z)*(1.+z*.45);
   float y=.336-dep*.00133;
   float tilt=.037*x-.042*z;
   float perturb=.018*sin(10.*x-tt*.39+float(i))+.039*(N(noise,float2(x*.24+tt*.008,i*.09)).b-.5);
   if(i==0)perturb*=S(.0,.24,abs(p.x+.655));float d=p.y-(y+tilt+perturb)/(1.+z*.38);
   float4 v=N(noise,float2(x*.205+t*.006,.24*i+d*1.7));
   float d0=abs(d)*float(1.+z*.85);
   float b=glow(d0*(137.-72.*v.b));
   float dots=pow(v.r,5.);
   float3 col=mix(cyan()*.255,gold()*1.21,float(i==0));
   C+=col*(.074*b+glow(d0*228.)*.31+b*dots*2.4)*exp(-1.14*z)*S(.92,.51,abs(x))*S(56.6+z,59.+z,t);
   if(i==0)layer=y;
  }
  float px=p.x+.655;
  float yy=(.336-p.y)/.00133;
  float marker=abs(fract(yy/50.+.5)-.5);
  C+=cyan()*.46*soft(abs(px)-.00048,aa)*pulse(-30.,422.,28.,yy);
  C+=cyan()*.52*soft(abs(px-.009)-.009,aa)*soft(marker-.009,.008)*pulse(-9.,411.,8.,yy);
  C+=gold()*(.85*soft(abs(p.y-layer)-.00076,aa)*pulse(-.015,.15,.018,px)+glow(length(float2(px,p.y-layer))*230.));
  float d0=abs(p.y-(layer+.026*sin(6.*p.x+t*.42)));
  float detail=1.-S(57.,61.,t)+S(70.,73.5,t);
  if(detail>.001)for(int l=0;l<3;l++){
    C=mix(C,school(p-float2(0.,layer),t,.022+.018*l,1.5,C,.01,aa),detail*S(.17,.02,d0)*.85);}
  C+=snow(p,t)*.23;C*=S(73.5,72.45,t);
 }else{
  float k=ease((t-73.5)/9.);
  float2 pq=rot(p,.045);pq.y-=.45-.4*k;
  float2 o=float2(.09,.28)-pq;
  float2 m=o/(.36+length(o));
  float4 ca=N(noise,m*.73+float2(.017*t,.005*t));
  float4 cb=N(noise,m*float2(.65,.94)+ca.gb*.044-float2(.003*t,.009*t));
  float l=length(o+.06*(ca.gb-.5));
  C=water(noise,p,t,1.08)+float3(.055,.45,.55)*S(.81,.02,l)*(.27+.52*cb.b)+float3(1.4,2.,1.9)*glow(l*10.)*pow(.25+1.53*cb.a,3.);
  C+=.16*float3(.31,.76,.76)*glow((ca.b-cb.b)*24.)*S(.72,.14,l);
  for(int i=0;i<3;i++){
   float s=.014+.014*i; float2 gp=rot(p,-.29)-float2(.08*i,.145*k-.05*i);
   float band=soft(abs(gp.y+.31-.32*k-.19*i-.07*sin(gp.x*5.+t))-.077,.035);
   C=mix(C,school(gp,t,s,1.+i*.5,C,.03,aa),band);
  }
  for(int j=0;j<6;j++){
   float2 x=p*(5.+j*1.87)+float2(.063*t,-.33*t*(j+1));float2 r=floor(x);
   float3 rnd=hash3(r);
   float2 f=fract(x)-.5-.69*(rnd.xy-.5);float w=(.011+.052*pow(rnd.z,6.))*(.48+k);
   float d=length(f);
   float3 norm=normalize(float3(f,sqrt(sat(w*w-d*d))));
   float gl=glow((d-w)/(w*.113))+.97*soft(length(norm.xy-float2(.2,.75))-.22,.17)*soft(d-w,.009);
   C+=(float3(.15,.362,.45)*gl*sat(.3+norm.y)-C*.12*soft(d-w,.005))*S(.58,.96,rnd.y)*k;
  }
  C+=snow(p,t)*.43;
  C*=S(73.5,74.35,t);C=mix(C,float3(1.1,1.43,1.44),S(81.82,83.,t));
 }
 C+=drift(p,t,.96)*pulse(15.12,82.61,1.14,t)*(1.-.72*pulse(55.,73.,1.29,t));
 target.write(half4(half3(C),half(1.+blur)),tid);
}
