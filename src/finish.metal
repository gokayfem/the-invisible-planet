kernel void integrate(constant int &i[[buffer(0)]],Tex scene[[texture(0)]],texture2d<half,access::read_write> accum[[texture(1)]],uint2 z[[thread_position_in_grid]]){
 float4 v=scene.read(z);
 if(i>0)v=mix(float4(accum.read(z)),v,1./float(i+1));
 accum.write(half4(v),z);
}
// Per-pixel aperture integration. Reject high-frequency detail from a nearer focal plane.
float3 lens(Tex im,float2 pt,float4 c,float rad,float2 step0,float seed){
 float3 total=c.rgb*.43;
 float weight=.43;
 float2 v=rot(float2(1.,0.),seed*6.283);
 for(int j=0;j<32;j++){
   float q=sqrt((float(j)+.5)/32.);
   float4 a=im.sample(clampS,pt+v*step0*rad*q);
   float w=.04+.96*S(.16,.84,(a.a-1.)/(q*max(.01,c.a-1.)));
   w*=1.+.44*S(.56,2.6,max(a.x,max(a.y,a.z)));
   total+=a.rgb*w;weight+=w;
   v=float2(-.73736888*v.x-.67549029*v.y,.67549029*v.x-.73736888*v.y);
 }
 return total/weight;
}
kernel void reduceImg(Tex from[[texture(0)]],texture2d<half,access::write> to[[texture(1)]],uint2 i[[thread_position_in_grid]]){
 float2 k=1./float2(from.get_width(),from.get_height());float2 p=(4.*float2(i)+2.)*k;float3 v=0;
 for(int j=-1;j<=1;j+=2)for(int l=-1;l<=1;l+=2)v+=from.sample(clampS,p+k*float2(j,l)).rgb;
 to.write(half4(half3(v*.25),1),i);
}
float3 blur9(Tex x,float2 q,float2 d){
 float3 a=x.sample(clampS,q).xyz*4.;
 for(int i=-1;i<=1;i+=2)for(int j=-1;j<=1;j+=2)a+=x.sample(clampS,q+float2(i,j)*d).xyz;
 a+=2.*(x.sample(clampS,q+float2(d.x,0)).xyz+x.sample(clampS,q-float2(d.x,0)).xyz+x.sample(clampS,q+float2(0,d.y)).xyz+x.sample(clampS,q-float2(0,d.y)).xyz);
 return a*.0625;
}
kernel void grade(constant Params &u [[buffer(0)]],Tex frame[[texture(0)]],Tex layer[[texture(1)]],Tex fog[[texture(2)]],device ushort *o[[buffer(2)]],device const uchar4* ty[[buffer(3)]],uint2 xy[[thread_position_in_grid]]){
 uint2 p=xy*2;uint W=uint(u.w);float2 k=1./float2(u.w,u.h),uv=(float2(p)+1.)*k;
 float3 a=blur9(layer,uv,float2(.002,.00356)),b=blur9(fog,uv,float2(.009,.016));
 float3 bloom=.047*a+.062*b;
 // Long, faint optical streaks come only from blown highlights.
 float3 anam=0.;
 for(int m=-7;m<=7;m++) {
   float3 h=fog.sample(clampS,uv+float2(.015*float(m),0.)).rgb;
   anam+=max(h-.82,0.)/(1.+abs(float(m))*.56);
 }
 bloom+=.012*anam*float3(.57,.82,1.);
 float ft=u.t;float fade=S(299.98,298.8,ft);
 float2 chrom=0;
 for(int j=0;j<2;j++)for(int i=0;i<2;i++){
  uint2 z=p+uint2(i,j);uint ix=z.y*W+z.x;float2 qt=float2(z)*k-.5;
  float4 sharp=frame.read(z);float3 c=sharp.rgb;
  if(sharp.a>1.02){
   float radius=min(.023,(sharp.a-1.)*.0082);
   float2 pt=(float2(z)+.5)*k;
   c=lens(frame,pt,sharp,radius,float2(.568,1.),fract(52.982*fract(dot(float2(z),float2(.06711056,.00583715)))));
  }
  c=max(.0,(c*.949+bloom)*(1.-.96*dot(qt,qt)));
  float lum=dot(c,float3(.215,.704,.081));
  c=mix(c,float3(lum),.22*S(1.18,6.7,lum));
  c*=float3(.996,1.012,1.022);
  c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14);
  c=pow(sat(c),float3(.467));
  c=c*.993+float3(.004,.006,.010);
  float4 tx=float4(ty[ix])/255.;
  if(ft<2.&&tx.a>.0&&z.y>3&&z.y+3<uint(u.h)){
   float aTop=float(ty[ix-W*2].w)/255.,aBelow=float(ty[ix+W*2].w)/255.;
   float sn=h2(float2(z)*.319);
   float pat=sin(qt.x*8.7+qt.y*21.)*.013+.016*sn;
   tx.rgb*=.985+pat+(.153*(aBelow-aTop));
   tx.rgb+=float3(.026,.016,.0)*tx.a*glow((qt.x+.31+qt.y*.5-.04*ft)*29.);
  }
  float grain=fract(52.982f*fract(dot(float2(z)+u.i,float2(.06711056,.00583715))))-.5;
  c=sat((c*(1.-tx.a)+tx.rgb+grain*(.011+.011*c.g))*fade);
  float y=dot(c,float3(.2126,.7152,.0722));o[ix]=ushort(64.5+876.*y)<<6;
  chrom+=float2(c.b-y,c.r-y)*float2(.53891,.635);
 }
 uint ix=W*uint(u.h)+xy.y*W+p.x;ushort2 cp=ushort2(clamp(512.5+224.*chrom,64.,960.));o[ix]=cp.x<<6;o[ix+1]=cp.y<<6;
}
