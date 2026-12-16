#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <CoreGraphics/CoreGraphics.h>
#include <algorithm>
#include <vector>
#include <iostream>
#include <chrono>
#include <string>
#include <cmath>
using namespace std;
#include "type.hpp"
#include "projection.hpp"
#include "grove.hpp"
#include "cover.hpp"
int main(int argc,char**argv){ @autoreleasepool{
 if(argc<5){fprintf(stderr,"usage: screen height frame count shader [step]\n");return 1;}
 int H=atoi(argv[1]),W=H*16/9,N=atoi(argv[3]),start=atoi(argv[2]),step=argc>5?atoi(argv[5]):1; long P=long(W)*H;
 id<MTLDevice> gpu=MTLCreateSystemDefaultDevice();
 id<MTLCommandQueue> q=[gpu newCommandQueue];
 auto read=[](const char*s){return [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:s]];};
 auto str=[](const char*s){return [NSString stringWithContentsOfFile:[NSString stringWithUTF8String:s] encoding:NSUTF8StringEncoding error:nil];};
 auto data=[&](const char*s){NSData *b=read(s);return [gpu newBufferWithBytes:b.bytes length:b.length options:MTLResourceStorageModeShared];};
 id<MTLBuffer> leaves=nil;id<MTLAccelerationStructure> forest=nil;
 if(string(argv[4]).find("forest.metal")!=string::npos||string(argv[4]).find("macro.metal")!=string::npos)grove::assemble(gpu,q,leaves,forest);
 auto cache=data("cache/measure.bin");
 auto tex=[&](int w,int h,MTLPixelFormat f,const char*path,int channels){
  MTLTextureDescriptor* d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:f width:w height:h mipmapped:path!=nullptr];d.usage=path?MTLTextureUsageShaderRead:(MTLTextureUsageShaderRead|MTLTextureUsageShaderWrite);
  d.storageMode=path?MTLStorageModeShared:MTLStorageModePrivate;
  auto a=[gpu newTextureWithDescriptor:d];if(path){NSData *m=read(path);[a replaceRegion:MTLRegionMake2D(0,0,w,h) mipmapLevel:0 withBytes:m.bytes bytesPerRow:w*channels];auto c=[q commandBuffer];auto enc=[c blitCommandEncoder];[enc generateMipmapsForTexture:a];[enc endEncoding];[c commit];}return a;};
 auto noise=tex(2048,2048,MTLPixelFormatRGBA8Unorm,"cache/noise.raw",4), earth=tex(8192,4096,MTLPixelFormatR8Unorm,"cache/land.raw",1);
 bool poster=string(argv[4]).find("poster.metal")!=string::npos;
 id<MTLTexture> relief=nil;if(poster||string(argv[4]).find("planet.metal")!=string::npos)relief=tex(7200,3600,MTLPixelFormatR16Float,"cache/elevation.bin",2);
 id<MTLTexture> clouds=nil;
 if(relief||string(argv[4]).find("volcano.metal")!=string::npos){
 auto d=[MTLTextureDescriptor new];d.textureType=MTLTextureType3D;d.pixelFormat=MTLPixelFormatRGBA8Unorm;
 d.width=d.height=d.depth=128;d.usage=MTLTextureUsageShaderRead;d.storageMode=MTLStorageModeShared;
 clouds=[gpu newTextureWithDescriptor:d];
 auto raw=read("cache/cloud.raw");
 [clouds replaceRegion:MTLRegionMake3D(0,0,0,128,128,128) mipmapLevel:0 slice:0 withBytes:raw.bytes bytesPerRow:512 bytesPerImage:65536];
 }
 auto accum=tex(W,H,MTLPixelFormatRGBA16Float,nullptr,0),scene=tex(W,H,MTLPixelFormatRGBA16Float,nullptr,0), glow=tex(W/4,H/4,MTLPixelFormatRGBA16Float,nullptr,0), halo=tex(W/16,H/16,MTLPixelFormatRGBA16Float,nullptr,0);
 auto opts=[MTLCompileOptions new];NSError *err=nil;
 NSString *code=[NSString stringWithFormat:@"%@\n%@\n%@",str("src/base.metal"),str(argv[4]),str("src/finish.metal")];
 if(poster)code=[code stringByReplacingOccurrencesOfString:@"// ORBIT_LIBRARY" withString:[str("src/planet.metal") componentsSeparatedByString:@"kernel void draw"][0]];
 if(forest)code=[code stringByReplacingOccurrencesOfString:@"// FOREST_LIBRARY" withString:str("src/grove.metalinc")];
 auto lib=[gpu newLibraryWithSource:code options:opts error:&err];if(!lib){fprintf(stderr,"%s\n",err.localizedDescription.UTF8String);return 2;}
 auto pipe=[&](NSString*name){NSError*err=nil;auto s=[gpu newComputePipelineStateWithFunction:[lib newFunctionWithName:name] error:&err];if(!s){fprintf(stderr,"pipeline %s\n",err.localizedDescription.UTF8String);exit(2);}return s;};
 auto blend=pipe(@"integrate"),draw=pipe(@"draw"),reduce=pipe(@"reduceImg"),grade=pipe(@"grade");
 const int B=3;id<MTLBuffer> out[B],title[B];id<MTLCommandBuffer> prev[B]={nil};CGContextRef cg[B];CGColorSpaceRef cs=CGColorSpaceCreateDeviceRGB();
 for(int b=0;b<B;b++){out[b]=[gpu newBufferWithLength:P*3 options:MTLResourceStorageModeShared];title[b]=[gpu newBufferWithLength:P*4 options:MTLResourceStorageModeShared];cg[b]=CGBitmapContextCreate(title[b].contents,W,H,8,4*W,cs,kCGImageAlphaPremultipliedLast|kCGBitmapByteOrder32Big);CGContextTranslateCTM(cg[b],0,H);CGContextScaleCTM(cg[b],W/1920.,-H/1080.);}
 auto begin=chrono::steady_clock::now();double gt=0;fprintf(stderr,"%s %d x %d @%d + %d\n",gpu.name.UTF8String,W,H,start,N);
 for(int j=0;j<N+B;j++)@autoreleasepool{
  int b=j%B;
  if(j>=B){[prev[b] waitUntilCompleted];if(prev[b].error){fprintf(stderr,"%s\n",prev[b].error.localizedDescription.UTF8String);return 3;}gt+=prev[b].GPUEndTime-prev[b].GPUStartTime;
   if(fwrite(out[b].contents,1,P*3,stdout)!=P*3)return 4;
   int n=j-B+1;if(n%120==0||n==N){double t=chrono::duration<double>(chrono::steady_clock::now()-begin).count();fprintf(stderr,"%d / %d  %.2f fps  %.1f gpu ms  %.1fs\n",n,N,n/t,gt*1000/n,t);}}
  if(j>=N)continue;
  int f=start+j*step;Params u{f/24.f,float(W),float(H),float(f)};
  projection(u);auto cb=[q commandBuffer];prev[b]=cb;auto e=[cb computeCommandEncoder];
  auto dispatch=[&](id<MTLComputePipelineState> ps,int w,int h){[e setComputePipelineState:ps];[e dispatchThreads:MTLSizeMake(w,h,1) threadsPerThreadgroup:MTLSizeMake(16,8,1)];};
  int ss=getenv("SAMPLES")?max(1,atoi(getenv("SAMPLES"))):1;
  float sec=f/24.f;
  for(int k=0;k<ss;k++){
  u.dx=(k+.5)/ss-.5;u.dy=ss==1?0.:fmod(.25+.5*k,1.)-.5;
  if(ss>2)u.dy=fmod(.5/ss+3.*k/ss,1.)-.5;
  u.t=sec+u.dx*.48/24.;
  [e setBytes:&u length:sizeof(u) atIndex:0];[e setBuffer:cache offset:0 atIndex:1];
  if(clouds)[e setTexture:clouds atIndex:4];
  if(relief)[e setTexture:relief atIndex:3];
  if(forest){[e setBuffer:leaves offset:0 atIndex:4];[e setAccelerationStructure:forest atBufferIndex:5];}
  [e setTexture:noise atIndex:0];[e setTexture:earth atIndex:1];[e setTexture:scene atIndex:2];dispatch(draw,W,H);
  if(ss>1){
  [e setBytes:&k length:4 atIndex:0];[e setTexture:scene atIndex:0];[e setTexture:accum atIndex:1];dispatch(blend,W,H);}
  }
  u.t=sec;u.dx=u.dy=0;auto finalScene=ss>1?accum:scene;
  [e setBytes:&u length:sizeof(u) atIndex:0];
  [e setTexture:finalScene atIndex:0];[e setTexture:glow atIndex:1];dispatch(reduce,W/4,H/4);
  [e setTexture:glow atIndex:0];[e setTexture:halo atIndex:1];dispatch(reduce,W/16,H/16);
  CGContextClearRect(cg[b],CGRectMake(0,0,1920,1080));if(poster){if(!getenv("CLEAN"))inscription(cg[b],u.t);}else{locations(cg[b],u,(const float*)cache.contents);lettering(cg[b],u.t);}CGContextFlush(cg[b]);
  [e setTexture:finalScene atIndex:0];[e setTexture:glow atIndex:1];[e setTexture:halo atIndex:2];[e setBuffer:out[b] offset:0 atIndex:2];[e setBuffer:title[b] offset:0 atIndex:3];dispatch(grade,W/2,H/2);[e endEncoding];[cb commit];
 }
 return 0;
}}
