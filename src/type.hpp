// Custom single-stroke geometric letterforms. Coordinates in a 6 by 10 design grid.
#include <map>
using Glyph=vector<pair<double,double>>;
struct Font{
 map<char,vector<Glyph>> letters;
 void add(char c,string a){
  vector<Glyph> s(1);
  for(int i=0;i<a.size();){if(a[i]==' '){s.emplace_back();i++;continue;}
   auto n=[](char c)->int{return c>='A'?c-'A'+10:c-'0';};
   int x=n(a[i++]);int y=n(a[i++]);s.back().emplace_back(x,y);}
  letters[c]=s;
 }
 void arc(char c,double x,double y,double rx,double ry,double start,double end){Glyph g;
 for(int j=0;j<=40;j++){double a=(start+(end-start)*j/40)*M_PI/180.;g.emplace_back(x+rx*cos(a),y+ry*sin(a));}letters[c].push_back(g);}
 Font(){
 add('A',"0A306A 1555");add('B',"0A0040 0545 0A4A");arc('B',4,2.5,2,2.5,-90,90);arc('B',4,7.5,2.25,2.5,-90,90);
 arc('C',3.45,5,3.45,5,315,45+360-360);add('D',"000A 0020 0A2A");arc('D',2,5,4.4,5,-90,90);
 add('E',"60000A6A 0555");add('F',"60000A 0555");add('G',"6636");arc('G',3.35,5,3.35,5,315,16);
 add('H',"000A 606A 0565");add('I',"101A");add('J',"6067");arc('J',3,7,3,3,0,180);
 add('K',"000A 6007 246A");add('L',"000A6A");add('M',"0A0037808A");add('N',"0A006A60");
 arc('O',3.5,5,3.5,5,0,360);add('P',"0A0030 0636");arc('P',3,3,3,3,-90,90);
 letters['Q']=letters['O'];letters['Q'].push_back({{4.3,7.3},{7.4,10.7}});
 letters['R']=letters['P'];letters['R'].push_back({{3.1,6.},{6.4,10}});
 arc('S',2.96,2.55,2.91,2.57,329,94);
 letters['S'].push_back({{2.75,5.11},{3.45,5.25}});
 arc('S',3.1,7.63,3.03,2.36,277,505);
 add('T',"0060 303A");add('U',"0007 6067");arc('U',3,7,3,3,0,180);
 add('V',"003A60");add('W',"002A526AA0");add('X',"006A 600A");add('Y',"003560 353A");add('Z',"00600A6A");
 arc('0',3,5,3,5,0,360);add('1',"02303A");add('2',"6355060A6A");arc('2',3,3,3,3,180,345);
 add('3',"006024");arc('3',3,7,3,3,251,514);
 add('4',"505A 500767");add('5',"60000434");arc('5',3,7,3,3,270,514);
 add('6',"500507");arc('6',3,7,3,3,0,360);add('7',"00601A");
 arc('8',3,2.4,2.55,2.43,0,360);arc('8',3,7.35,3,2.65,0,360);add('9',"1A6563");arc('9',3,3,3,3,0,360);
 add('-', "0555");add('/',"0B60");add('+',"0666 3339");add('.', "191A");add(':',"1314 1819");add('|',"101A");add(',',"190B");add('>',"016509");add('[',"20000A2A");add(']',"00202A0A");
 letters['2'][0]={{5.9,2.25},{6.,2.9},{5.66,4.1},{.0,10},{6,10}};
 letters['M'][0]={{0,10},{0,0},{4,7.9},{8,0},{8,10}};
 letters['W'][0]={{0,0},{2.25,10},{5,2},{7.75,10},{10,0}};
 }
 float width(char c){return c=='I'||c==':'||c=='.'||c==','||c=='|'?2:c=='M'?8:c=='W'?10:(c=='O'||c=='Q'?7:c==' '?3.9:c=='1'?4:6.2);}
};
static Font font;
static double fade(double a,double b,double w,double t){
 double k=clamp(min((t-a)/w,(b-t)/w),0.,1.);return k*k*(3-2*k);
}
void lettering(CGContextRef g,double t){
 auto txt=[&](string str,float x,float y,float h,float sp,float alpha,int col=0,float align=0.,float weight=.074){
 if(alpha<=.001)return;float k=h*.1f,s=-sp;for(char c:str)s+=font.width(c)+sp;x-=align*k*s;
 CGContextSetRGBStrokeColor(g,col?1.:.935,col?.714:.961,col?.40:.963,alpha);
 CGContextSetLineWidth(g,k*weight*11.35);CGContextSetLineJoin(g,kCGLineJoinRound);CGContextSetLineCap(g,kCGLineCapRound);
 CGContextBeginPath(g);
 for(char c:str){for(auto &stroke:font.letters[c]){
 bool f=true;for(auto pt:stroke){if(f)CGContextMoveToPoint(g,x+pt.first*k,y+pt.second*k);else CGContextAddLineToPoint(g,x+pt.first*k,y+pt.second*k);f=false;}}x+=(font.width(c)+sp)*k;}
 CGContextStrokePath(g);};
 auto lower=[&](double a,double b,string head,string body,string src=""){
 double l=fade(a,b,.9,t);if(l<=0)return;float x=126;
 txt(head,x,841,16,3.1,l,1,0,.098);txt(body,x,884,36.,1.76,l,0,0,.059);txt(src,x,946,15.,2.1,.83*l,0,0,.085);};
 auto mid=[&](double a,double b,string line1,string line2){
 double f=fade(a,b,1,t);
 txt(line1,960,471,55,3.+.13*(t-a),f,0,.5,.045);txt(line2,960,589,14,4.7,f*.93,1,.5,.095);};
 #include "titles.hpp"
}
