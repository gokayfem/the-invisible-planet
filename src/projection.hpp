struct Params{float t,w,h,i,lon,lat,cx,cy,r,hrs,grid,pass,dx,dy;};
void projection(Params &c){
 double t=c.t;
 auto S=[t](double l,double h){double f=clamp((t-l)/(h-l),0.,1.);return f*f*(3.-2.*f);};
 if(t<185){
 c.lon=-80+(t-175)*2.4;c.lat=-38;c.cx=.15;c.cy=-2.56+.18*S(175,185);c.r=2.73;
 }else if(t<225){
 double g=S(204,218),a=S(218,226);
 c.lon=-175.38+59*g+24*a;c.lat=-20.54+37*g+13*a;
 c.r=2.56-2.084*pow(g,.45)+1.70*a;
 c.cy=.026-.054*a;c.cx=.045+.12*g-.152*a;c.hrs=9.378*S(204,219.6)+1.32*S(219.6,225);
 c.grid=S(209.5,217.8);c.pass=1;
 }else if(t<235){
 c.lon=-97.+(t-225)*3.4;c.lat=31;c.r=1.2;c.cx=0;c.cy=.0;c.grid=1.;c.pass=2;
 }else if(t<253){
 double g=S(234,254);
 c.lon=172.5-171.*g;c.lat=-15+32*g+12*sin(M_PI*g);c.r=.42+.56*S(240,253);
 c.cx=.153-.27*g;c.cy=.034;c.hrs=4.81+13.42*S(234,248.75)+1.37*S(248.75,253);
 c.pass=3;c.grid=.26+.69*S(245,252);
 }else if(t<266){
 c.lon=-54.49334;c.lat=-53.87483;c.cx=.202;c.cy=.01;c.r=.373;
 c.hrs=26.405*S(252.7,265.6);c.grid=.84;c.pass=4;
 }else{
 double g=S(265.8,279.7);
 c.lon=-48.-43.0912*g;c.lat=17+13.3695*g;c.cx=.15*(1-g);c.cy=0;
 c.r=.608+2.48*g*g;c.grid=.745+.246*g;c.hrs=23.2+3.205*S(265,278.7);c.pass=5;
 }
 c.lon*=M_PI/180.;c.lat*=M_PI/180.;
}
void locations(CGContextRef ctx,const Params &c,const float *data){
 if(c.pass!=1&&c.pass!=5&&c.pass!=2)return;
 double t=c.t;
 auto S=[](double a){a=clamp(a,0.,1.);return a*a*(3-2*a);};
 auto dot=[&](double x,double y,double r,double fade,int g){
  if(fade<.002)return;
  for(double k:{4.,2.,1.}){
   CGContextSetRGBFillColor(ctx,g?1.:.31,g?.70:.86,g?.38:1.,fade*(k==4?.072:k==2?.22:1.));
   CGContextFillEllipseInRect(ctx,CGRectMake(x-r*k,y-r*k,2*r*k,2*r*k));
  }
 };
 int second=c.pass==5;
 for(int i=0;i<int(data[0]);i++){
 const float *v=data+4+i*4;
 double lon=v[0]*M_PI/180.-c.lon,lat=v[1]*M_PI/180.;
 if(c.pass==2){
  double f=fade(225.,235.,1.1,t);
  double central=acos(clamp(sin(lat)*sin(-.35849)+cos(lat)*cos(-.35849)*cos(v[0]*M_PI/180.+3.06096),-1.,1.));
  double x=333.+central*6371./16000*1270.;
  for(int k=0;k<2;k++){
   double y=810.-v[2+k]*21.;
   double st=225.55+v[2+k]*.18;
   dot(x,y,i==0?6.:2.72,f*S((t-st)*3.5),k);
  }
  continue;
 }
 double xx=cos(lat)*sin(lon);
 double yy=sin(lat)*cos(c.lat)-cos(lat)*cos(lon)*sin(c.lat);
 double zz=sin(lat)*sin(c.lat)+cos(lat)*cos(lon)*cos(c.lat);
 if(zz<=0)continue;
 double x=960+1080*(c.cx+xx*c.r),y=540-1080*(c.cy+yy*c.r);
 if(x<0||x>1920||y<0||y>1080)continue;
 double dt=c.hrs-v[2+second];double f=second?fade(266.,280.,1.,t):fade(212.,225.,1.2,t);
 double amp=S((dt+.021)*16.);
 dot(x,y,1.85+2.9*exp(-abs(dt)*5.),(.21+.72*amp)*f*S(zz*6.),second);
 }
}
