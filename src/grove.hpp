// A deterministic stand of floodplain trees. All distances are meters.
#import <simd/simd.h>
#include <random>
namespace grove {
using V=simd_float3;
struct Vertex{float x,y,z,u,v;uint32_t id;};
struct Builder {
 std::mt19937 rng{1837};vector<Vertex> a;
 float R(float x=0,float y=1){return x+(y-x)*(rng()*.00000000023283064365);}
 V sub(float m){return V{R(-m,m),R(-m,m),R(-m,m)};}
 V H(float ang){return V{cosf(ang),0,sinf(ang)};}
 V up{0,1,0};
 void tri(V A,V B,V C,uint32_t i,float x0,float y0,float x1,float y1,float x2,float y2){
  a.push_back({A.x,A.y,A.z,x0,y0,i});a.push_back({B.x,B.y,B.z,x1,y1,i});a.push_back({C.x,C.y,C.z,x2,y2,i});}
 void tube(V p,V q,float r,float s,int n=6,float seed=0,bool crooked=false){
   V dir=simd_normalize(q-p);V e=simd_normalize(simd_cross(dir,V{.031f,.001f,1}));V h=simd_cross(e,dir);
   for(int k=0;k<n;k++){
     float t=6.2831853f*k/n,u=6.2831853f*(k+1)/n;
     auto around=[&](float g){V w=e*cosf(g)+h*sinf(g);if(crooked)w*=1+.088f*sinf(5*g+seed)+.067f*cosf(11*g+1.07f*seed);return w;};
     V i=around(t),j=around(u);
     V A=p+r*i,B=p+r*j,C=q+s*i,D=q+s*j;
     tri(A,B,C,0,t,p.y,u,p.y,t,q.y);tri(B,D,C,0,u,p.y,u,q.y,t,q.y);
   }
 }
 void leaf(V p,V dir,float len,float width,bool detailed){
   unsigned color=1+(rng()%5000);
   V l=simd_normalize(dir)*len;
   V w=simd_normalize(simd_cross(l,V{.02f,1,.01f}+sub(.395f)))*width;
   V mid=p+l*.43f+up*(.14f*len);
   V end=p+l-up*(.08f*len);
   V m=mid-w,n=mid+w;
   if(!detailed){
    V b=p+l*.747f+up*(.052f*len);
    tri(p,m,b-w*.69f,color,0,0,-1,.43,-.69,.747);tri(p,b-w*.69f,end,color,0,0,-.69,.747,0,1);
    tri(p,n,b+w*.69f,color,0,0,1,.43,.69,.747);tri(p,b+w*.69f,end,color,0,0,.69,.747,0,1);return;}
   mid+=.39f*width*up;
   for(int side:{-1,1}){
    V prev=p;float u=0;
    for(int j=1;j<=6;j++){
      float z=j/6.f;
      V edge=p+l*z+w*float(side*powf(fmaxf(.0f,sinf(z*3.14159f)),.79f))+(sinf(z*3.14f)*.154f-.08f*z*z)*len*up;
      tri(prev,edge,mid,color,u*side,(j-1)/6.f,(j==6?0.f:float(side)),z,0,.43);
      u=1;prev=edge;
    }
   }
 }
 void palm(V p,float size,int count){
   for(int i=0;i<count;i++){
    V forward=H(R(0,6.28)); V w=simd_cross(up,forward);float f=R(.68,1.26)*size,lift=R(.2,1.13);
    V last=p;
    for(int j=1;j<=10;j++){
      float t=j*.1;V tip=p+f*(t*forward+(lift*t-.69f*t*t)*up);
      tube(last,tip,.0064,.003,4);
      for(int k:{-1,1}){
       V e=forward*(.12f+.69f*t)+w*float(k)*.72f-up*(.04f+.81f*t);
       leaf(tip,e,(.12+.19*sinf(t*3.14))*size,.037*size,false);}
      last=tip;
    }
   }
 }
 void shoot(V p,V dir,float r,float len,int depth,bool near){
   V last=p;
   for(int j=1;j<=3;j++){
    float u=j/3.f;
    V end=last+dir*(len/3);
    tube(last,end,r*(1.23-.25*j),r*(.985-.25*j),depth>1?7:4);
    if(depth>0){
      V next=simd_normalize(dir*.57f+H(R(0,6.28))*.718f+sub(.37f)+up*R(-.14,.6));
      shoot(end,next,r*.47,len*R(.39,.738),depth-1,near);
    }else{
      for(int l=0;l<(near?8:4);l++){
       float a=R(0,6.28);
       V e=H(a)+up*R(-.78,.67);
       float sc=R(.096,.313);
       leaf(end+sub(.046),e,sc,sc*R(.134,.345),near&&end.y<3.8f&&l%2==0);
      }
    }
    last=end; dir=simd_normalize(dir+up*.17f+sub(.25));
   }
 }
 // Parallel rings on a spline keep the close root silhouettes continuous.
 void root(const vector<V>& p,float rad,float seed,bool near){
   int n=near?21:6,segments=near?48:8;
   auto point=[&](float t){
    t=clamp(t,0.f,7.99999f);int i=int(t);
    V a=p[max(i-1,0)],b=p[i],c=p[i+1],d=p[min(8,i+2)];float k=t-i;
    return .5f*(2.f*b+(c-a)*k+(2.f*a-5.f*b+4.f*c-d)*k*k+(3.f*(b-c)+d-a)*k*k*k);};
   vector<V> prev(n+1);V prevE=H(seed+1.57);
   for(int j=0;j<=segments;j++){
    float t=8.f*j/segments;
    V dir=simd_normalize(point(t+.005)-point(t-.005));
    V h=simd_normalize(simd_cross(prevE,dir)),e=simd_cross(dir,h);
    prevE=e;
    vector<V> cur(n+1);
    float R0=rad*(.345f-.033f*t+.038f*sinf(1.56f*t+seed)+.069f*expf(-t));
    for(int a=0;a<=n;a++){
      float angle=6.2831853f*a/n;
      float f=1+.121f*sinf(angle*4+.73f*t+seed)+.09f*sinf(7*angle-.91f*t);
      cur[a]=point(t)+(e*cosf(angle)+1.173f*h*sinf(angle))*R0*f;
      if(j&&a){
        float u=6.2831853f*(a-1)/n;
        tri(prev[a-1],prev[a],cur[a],0,u,t,angle,t,angle,t);
        tri(prev[a-1],cur[a],cur[a-1],0,u,t,angle,t,u,t);
      }
    }
    prev.swap(cur);
   }
 }
 void tree(V origin,float rad,float tall,bool near){
   float seed=R(0,6.28);V drift=H(seed)*R(.12,1.07);int steps=near?30:13;
   auto pos=[&](float u){return origin+up*(tall*u-.43f)+u*drift+H(u*8.1f+seed)*(.16f*sqrtf(fmaxf(0,u)));};
   V last=pos(0.f);
   auto radius=[&](float t){return rad*(1.f-.52f*t+.65f*expf(-19*t)+.11f*cosf(7*t+seed));};
   for(int j=1;j<=steps;j++){
    float u=j/float(steps); V cur=pos(u);
    tube(last-.023f*up,cur+.023f*up,radius((j-1)/float(steps)),radius(u),near?36:12,seed,true);
    last=cur;
   }
   for(int j=0;j<(near?13:6);j++){
     float a=seed+j*2.399965;V v=H(a);
     float f=rad*R(2.,6.14); V loc=origin+up*R(.59,1.77)+v*(rad*.21f);vector<V> path={loc};
     for(int l=1;l<=8;l++){
       float z=float(l)/8;V b=origin+v*(rad*.44f+f*z)+up*((loc.y+.31f)*(1.-z*z)-.31f)+sub(.034);
       b+=H(a+1.57)*(.083f*sinf(z*5.f+a)+.031f*sinf(z*9.1f)+.07f*z);
       path.push_back(b);loc=b;
     }
    root(path,rad,a,near);
    if(near){
      for(int m=0;m<3;m++){
        V tip=path[m+3];
        V dir=H(a+1.19f*sinf(m*2.3f+a));
        for(int l=0;l<7;l++){
          V end=tip+.103f*dir-.052f*up+H(float(l)*.77f)*.057f-up*(l*.046f);
          tube(tip,end,.042-.005*l,.037-.005*l,7);tip=end;
        }
      }
    }
   }
   for(int i=0;i<(near?9:6);i++){
     float a=seed+i*2.4;
     float u=R(near?.231:.19,.901);
     V e=H(a)+up*R(.031,.99);
     shoot(pos(u),simd_normalize(e),rad*R(.22,.49),R(1.32,3.59),near?2:1,near);
   }
   for(int i=0;i<(near?6:2);i++){
     float y=R(.98,5.81);float k=seed+R(-2.,2.);
     float length=R(1.6,6.8);V start=pos((y+.43)/tall)+H(k)*(rad*.81f);V prev=start;
     for(int j=1;j<=21;j++){
       float t=j/21.f;
       V end=start+H(k)*(.39f*sinf(t*2.6))-.98f*up*(t*length)+H(k+11*t)*.067f;
       tube(prev,end,.012,.011,4);
       if(R()>.47&&end.y>.51)leaf(end,H(k+j)+up*R(-1.,.3),R(.11,.26),.061,near);
       prev=end;
     }
   }
   if(near){
     for(int i=0;i<5;i++){
      float u=R(.13,.45),angle=R(0,6.28);
      V p=pos(u)+H(angle)*(radius(u)*.87f);
      for(int k=0;k<26;k++){
       V e=H(angle+R(-1.71,1.71))+up*R(-1.,1.3);
       leaf(p,e,R(.135,.667),R(.042,.106),true);
      }
      if(i<2)palm(p,R(.63,1.32),5);
     }
   }
 }
 void build(){
  a.reserve(4000000);
  tree(V{-1.82,0,-.91},.355,8.16,true);
  tree(V{1.96,0,-1.73},.429,9.4,true);
  tree(V{-3.31,0,-5.4},.61,11.4,true);
  tree(V{3.76,0,-5.72},.471,10.71,true);
  tree(V{-.93,0,-6.79},.243,9.27,true);
  tree(V{2.147,0,-8.73},.235,11.1,true);
  for(int i=0;i<143;i++){
   float d=R(6.7,48);
   float x=R(-1,1)*(.85*d+5.);
   if(fabs(x-d*.135)<.072*d&&d<20)continue;
   tree(V{x,0,-d},R(.094,.475),R(9.7,18.),d<12);
  }
  palm(V{-1.723,1.19,1.086},1.03,9);
  palm(V{1.95,1.8,-1.21},.96,6);
 }
};
void assemble(id<MTLDevice> gpu,id<MTLCommandQueue> queue,id<MTLBuffer> __strong &vertices,id<MTLAccelerationStructure> __strong &scene){
 Builder b;b.build();auto &mesh=b.a;fprintf(stderr,"Forest  %zu triangles\n",mesh.size()/3);
 vertices=[gpu newBufferWithBytes:mesh.data() length:mesh.size()*sizeof(Vertex) options:MTLResourceStorageModeShared];
 auto geom=[MTLAccelerationStructureTriangleGeometryDescriptor descriptor];
 geom.vertexBuffer=vertices;geom.vertexStride=sizeof(Vertex);geom.triangleCount=mesh.size()/3;geom.opaque=YES;
 auto desc=[MTLPrimitiveAccelerationStructureDescriptor descriptor];desc.geometryDescriptors=@[geom];
 auto info=[gpu accelerationStructureSizesWithDescriptor:desc];
 scene=[gpu newAccelerationStructureWithSize:info.accelerationStructureSize];
 auto tmp=[gpu newBufferWithLength:info.buildScratchBufferSize options:MTLResourceStorageModePrivate];
 auto cb=[queue commandBuffer];auto enc=[cb accelerationStructureCommandEncoder];
 [enc buildAccelerationStructure:scene descriptor:desc scratchBuffer:tmp scratchBufferOffset:0];
 [enc endEncoding];[cb commit];[cb waitUntilCompleted];
 if(cb.error){fprintf(stderr,"%s\n",cb.error.localizedDescription.UTF8String);exit(12);}
}
}
