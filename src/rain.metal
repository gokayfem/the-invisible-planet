float rivers(Data data,float2 p){
 float2 xy=clamp((p+.5)*3072.,0.,3070.9);float2 f=fract(xy);int i=16384+int(xy.y)*3072+int(xy.x);
 return mix(mix(data[i],data[i+1],f.x),mix(data[i+3072],data[i+3073],f.x),f.y);
}
float airMass(Tex no,float2 p){
 float4 x=N(no,p,.42);
 float4 y=N(no,p*2.983+x.zw*.046,.59);
 float4 z=N(no,p*7.83+y.zw*.031,.8);
 float field=.43*x.g+.23*x.b+.24*y.g+.146*y.z+.12*z.b-.082;
 return S(.567,.764,field);
}
float3 overhead(Data data,Tex no,float2 p,float t){
 float stage=ease((t-140.)/18.);
 float t1=t-140.;
 float2 q=rot(p-float2(-.092+.21*stage,.019),-.32+.59*stage);
 q.y*=1.12;
 float sc=.041+.36*stage;float2 uv=q*sc*float2(1.,1.364);
 float r=rivers(data,uv);
 float4 m=N(no,uv*4.);
 float4 n=N(no,uv*21.);
 float3 surface=mix(float3(.011,.055,.035),float3(.099,.162,.048),sat(m.g+.43*n.b-.34));
 surface*=.36+.4*n.w+.44*m.b+.4*pow(n.a,2.);
 float4 forest=N(no,uv*24.+.095*m.ba,max(0.,log2(39.*sc)));
 float4 det=N(no,uv*56.,max(.0,log2(38.*sc)));
 float4 shade=N(no,uv*24.+.095*m.ba+.0023,max(0.,log2(39.*sc)));
 float3 pine=mix(float3(.023,.052,.025),float3(.118,.174,.047),forest.g);
 surface=mix(surface,pine,.62);
 surface*=.47+.76*forest.a+.44*det.b+1.37*(forest.z-shade.z);
 float beach=glow((r+.14)*1.76);
 surface+=float3(.243,.16,.06)*beach*(.27+.81*n.a);
 surface+=float3(.005,.013,.019);
 float3 stream=mix(float3(.019,.048,.059),float3(.175,.13,.077),sat(.4+m.b-.56*m.g));
 stream*=.36+.48*n.z+.28*forest.g;
 stream+=float3(.069,.086,.092)*glow(5.7*(q.y-.22))*(.52+.46*det.a);
 float3 c=mix(surface,stream,soft(r+2.78*(m.w-.49),.27+sc*3.));
 float f=S(145.,152.,t);
 c=mix(c,deep()*(1.2+1.8*n.b),f);
 c+=mix(cyan(),gold(),S(146.,152.,t)*S(1.,.0,length(q)))*f*(soft(r,1.+sc*3.)*.59+glow(r/4.)*.31);
 float2 q0=uv*1.88+float2(t1*.0016,.168);
 float amount=airMass(no,q0),cloudShadow=airMass(no,q0+.0081);
 float cloudDiff=amount-airMass(no,q0-float2(.0011,.00182));
 c*=1.-.67*cloudShadow*(1.-f);
 float3 sky=mix(float3(.158,.196,.227),float3(.91,.94,.93),sat(.36+.94*cloudDiff+.16*n.b+.21*forest.b));
 c=mix(c,sky,amount*(1.-f)*.933);
 c+=float3(.007,.019,.031)*(.72+p.y*.92)*(1.-f);
 float glow0=length(q);
 c+=gold()*(glow(glow0*211.)+glow((glow0-.022)*840.)*.43+glow((glow0-.023-.1*fract(t1*.46))*736.)*.32*(1.-fract(t1*.46)))*S(143.,145.,t);
 return c;
}
float height0(Data d,float x){
 x=clamp(x,0.,.999999)*364.;int i=int(x);return mix(d[1024+i],d[1024+i+1],fract(x));
}
float3 ground(Data d,Tex no,float2 p,float t,float3 c){
 float kk=S(151.,156.,t);
 float tt=(t-153.)/20.;float cur=mix(.0,.458,ease(tt*2.15))+.415*ease((tt-.465)*2.29)+.127*ease((tt-.9)*10.);
 c=mix(c,c*.043+float3(.001,.004,.009),kk);
 float x=p.x/1.36+.5;
 float y=p.y;float mask=pulse(-.005,1.005,.009,x);
 float igrid=abs(fract(y*10.+.5)-.5);
 float grid=soft(igrid-.004,.006)*mask*pulse(-.21,.317,.014,y);
 float3 img=cyan()*.038*grid;
 float raw=(height0(d,x)-30.)*.005;
 float next=(height0(d,x+.00069)-30.)*.005;
 float dy=(y-raw)*max(.175,rsqrt(1.+sq((next-raw)*1017.)));
 float tracking=S(x-.025,x+.025,cur);
 float june=S(161.75,163.5,t),nov=S(168.14,171.,t);
 float begin=-.15,end=begin+.005*d[1410];
 float reveal=mix(.19,1.,tracking);
 float depth=sat((raw-y)*4.31);
 float day=floor(x*364.+.5);
 float2 id=float2(day,floor(y*399.));
 float dotGrid=abs(fract(y*399.)-.5);
 float lines=glow((x*364.-day)*16.);
 float field=pulse(-.218,raw,.017,y)*mask*(.62+.38*hash(day));
 img+=float3(.037,.193,.31)*field*reveal*exp(-depth*1.74)*(.17+.56*lines+.34*h2(id)*soft(dotGrid-.14,.119));
 img+=float3(.074,.424,.492)*mask*glow(dy*183.)*.35*reveal;
 img+=gold()*mask*(.831*glow(dy*789.)+.092*glow(dy*231.))*reveal;
 for(int j=0;j<12;j++){
   float px=(j+.5)/12.;
   float h=d[1400+j];float yy=(h-30.)*.005;
   float2 diff=float2((x-px)*1.36,y-yy);
   float l=length(diff);
   float accent=(j==5?june:j==10?nov:0.);
   float m=S(px-.024,px+.014,cur);
   img+=cyan()*(.055+.077*m)*glow(diff.x*1703.)*pulse(-.21,.304,.01,y);
   img+=gold()*(.11+.89*m)*(2.3*glow(l*301.)+.157*glow(diff.x*790.)*pulse(-.219,yy,.008,y));
   img+=gold()*accent*(glow((l-.015)*1363.)+glow(l*87.)*.28);
 }
 float line=glow((x-cur)*1241.)*pulse(-.225,.303,.02,y);
 img+=line*cyan()*.17;
 img+=gold()*1.38*glow(length(float2((x-cur)*1.36,y-(height0(d,cur)-30.)*.005))*119.);
 float a=pulse(.459,.96,.003,x);
 float dashed=S(.0,.17,sin(x*349.));
 img+=gold()*.41*dashed*a*glow((y-begin)*1282.)*june;
 img+=gold()*.41*dashed*pulse(.876,.96,.003,x)*glow((y-end)*1282.)*nov;
 img+=gold()*.724*nov*(glow((x-.953)*1644.)*pulse(begin,end,.004,y)+glow((min(abs(y-end),abs(y-begin)))*1397.)*S(.009,.008,abs(x-.953)));
 return c+img*kk;
}
KERNEL{
 START
 C=overhead(data,noise,p,t)*S(140.,141.,t);
 C=ground(data,noise,p,t,C);
 C*=S(175.,173.3,t);
 C*=1.-.97*S(.155,.361,-p.y)*S(.43,-.33,p.x);
 END
}
