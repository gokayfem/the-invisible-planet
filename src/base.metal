#include <metal_stdlib>
using namespace metal;
struct Params{float t,w,h,i,lon,lat,cx,cy,r,hrs,grid,pass,dx,dy;};
typedef texture2d<float> Tex;
typedef device const float* Data;
constexpr sampler samp(coord::normalized,address::repeat,filter::linear,mip_filter::linear);
constexpr sampler clampS(coord::normalized,address::clamp_to_edge,filter::linear);
#define PI 3.14159265359f
#define TAU 6.28318530718f
#define V2 float2
#define V3 float3
#define V4 float4
#define sat saturate
#define mixc mix
#define KERNEL kernel void draw(constant Params &u [[buffer(0)]],Data data [[buffer(1)]],Tex noise[[texture(0)]],Tex land[[texture(1)]],texture2d<half,access::write> target[[texture(2)]],uint2 tid[[thread_position_in_grid]])
#define START float t=u.t;float2 uv=(float2(tid)+float2(u.dx,u.dy)+.5)/float2(u.w,u.h);float2 p=(uv-.5)*float2(16./9.,-1.);float3 C=0;float aa=1./u.h;
#define END target.write(half4(half3(clamp(C,0.f,32.f)),1),tid);
float sq(float x){return x*x;}
float len2(float2 p){return dot(p,p);}
float S(float a,float b,float x){float t=saturate((x-a)/(b-a));return t*t*(3-2*t);}
float pulse(float a,float b,float w,float t){return S(a,a+w,t)*S(b,b-w,t);}
float soft(float d,float r){return S(r,-r,d);}
float ease(float x){x=sat(x);return x*x*x*(10+x*(-15+6*x));}
float2 rot(float2 p,float x){float s=sin(x),c=cos(x);return float2(c*p.x-s*p.y,s*p.x+c*p.y);}
float hash(float p){p=fract(p*.1031f);p*=p+33.33;p*=p+p;return fract(p);}
float h2(float2 p){float3 q=fract(p.xyx*float3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float3 hash3(float2 p){float3 q=fract(p.xyx*float3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);return fract((q.xxy+q.yzz)*q.zyx);}
float4 N(Tex n,float2 p,float l=0.){return n.sample(samp,p,level(l));}
float fbn(Tex n,float2 p){return N(n,p*.0625).b;}
float vn(Tex n,float2 p){float2 q=fract(p);return N(n,(floor(p)+q*q*(3.-2.*q)+.5)/2048.).r;}
float box(float2 p,float2 b){float2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
float sdseg(float2 p,float2 a,float2 b){float2 ab=b-a;return length(p-a-sat(dot(p-a,ab)/max(.0000001,dot(ab,ab)))*ab);}
float glow(float x){return 1./(1.+x*x);}
float3 cyan(){return float3(.19,.85,1.16);}
float3 gold(){return float3(1.8,.72,.215);}
float3 deep(){return float3(.002,.007,.014);}
float3 stars(float2 p,float scale,float t,float blur,float2 vel){float2 x=(p-vel*t)*scale;float2 id=floor(x);float3 r=hash3(id);float2 q=fract(x)-(.15+.7*r.xy);q.y+=.076*sin(.81*t+14.*r.x);q.x+=.07*sin(.53*t+17.*r.z);float rr=blur+.012+.022*r.y;float d=length(q);return float3(S(rr,rr*.35,d)*sq(r.z)*.00095/sq(rr)*(1.+.14*sin(t*1.6+r.z*42.)));}
