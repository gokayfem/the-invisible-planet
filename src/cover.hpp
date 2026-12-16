// Custom inscription capitals for the title shot. Local em height 100, baseline at 100.
void inscription(CGContextRef c,double sec){
  float alpha=fade(-1.,1.99,.71,sec);
  if(alpha==0)return;
  CGContextSaveGState(c);
  CGContextTranslateCTM(c,516,535);
  float sc=1.+.0081*sec;
  CGContextScaleCTM(c,sc,sc);
  CGContextTranslateCTM(c,-516,-535);
  auto width=[](char c)->double{
    switch(c){case 'I':return 34;case 'B':case 'P':return 68;case 'T':return 77;case 'E':case 'L':return 65;case 'N':case 'V':case 'A':return 85;case 'S':return 64;case 'H':return 83;}return 40;
  };
  auto glyph=[&](char k){
    auto M=[&](float x,float y){CGContextMoveToPoint(c,x,y);};
    auto L=[&](float x,float y){CGContextAddLineToPoint(c,x,y);};
    auto Q=[&](float a,float b,float x,float y){CGContextAddQuadCurveToPoint(c,a,b,x,y);};
    auto B=[&](float a,float b,float d,float e,float x,float y){CGContextAddCurveToPoint(c,a,b,d,e,x,y);};
    auto close=[&](){CGContextClosePath(c);};
    auto stem=[&](float x,float w=14){
     M(x-10,0);L(x+w+10,0);L(x+w+10,2.1);Q(x+w,2.1,x+w,9);L(x+w,91);Q(x+w,98,x+w+10,98);L(x+w+10,100);L(x-10,100);L(x-10,98);Q(x,98,x,91);L(x,9);Q(x,2,x-10,2);close();
    };
    auto bar=[&](int y,int x,int w){CGContextAddRect(c,CGRectMake(x,y,w,4.6));};
    switch(k){
    case 'I': stem(10);break;
    case 'H': stem(10);stem(59);bar(46,20,43);break;
    case 'A':
      M(0,100);L(0,98);Q(7,98,11,89);L(44,-1);L(47,-1);L(81,91);Q(83,97,88,98);L(88,100);L(55,100);L(55,98);Q(68,98,64,88);L(40,20);L(16,89);Q(13,97,24,98);L(24,100);close();bar(62,23,36);break;
    case 'V':
      M(-1,0);L(34,0);L(34,2);Q(22,2,26,11);L(49,79);L(74,10);Q(76,2,64,2);L(64,0);L(88,0);L(88,2);Q(82,2,78,12);L(45,101);L(42,101);L(10,12);Q(7,2,-1,2);close();break;
    case 'N':
      stem(9,5.3);stem(70,5.3);
      M(3,0);L(24,0);L(75.3,76);L(75.3,100);L(70,100);L(6,6);close();break;
    case 'E':case 'L':
      stem(9);
      M(18,95);L(48,95);Q(59,95,64,79);L(66,79);L(63,100);L(18,100);close();
      if(k=='E'){
        M(20,0);L(62,0);L(63,19);L(61,19);Q(58,5,48,5);L(20,5);close();
        M(19,45);L(44,45);Q(52,45,52,35);L(54,35);L(54,60);L(52,60);Q(52,50,44,50);L(19,50);close();
      }break;
    case 'P':case 'B':
      stem(9);
      M(21,0);L(36,0);B(56,0,65,9,65,25);B(65,42,52,52,34,52);L(20,52);L(20,47);L(32,47);B(47,47,50,37,50,25);B(50,9,42,5,34,5);L(21,5);close();
      if(k=='B'){M(19,47);L(37,47);B(61,47,68,59,68,72);B(68,90,55,100,35,100);L(15,100);L(15,95);L(32,95);B(47,95,53,86,53,73);B(53,59,46,52,33,52);L(19,52);close();}break;
    case 'T':
      stem(31.5);
      M(0,0);L(77,0);L(78,21);L(76,21);Q(71,5,62,5);L(16,5);Q(6,5,1,21);L(-1,21);close();break;
    case 'S':
      M(56,3);L(57,24);L(54,24);B(52,12,45,4,31,4);B(20,4,13,10,13,19);
      B(13,40,62,43,62,73);B(62,91,49,102,29,102);B(18,102,8,98,3,94);L(3,72);L(6,72);
      B(8,87,17,96,31,96);B(43,96,51,89,51,79);B(51,56,3,54,3,25);
      B(3,8,16,-2,33,-2);Q(45,-2,56,3);close();break;
    }
  };
  auto row=[&](const string &s,float center,float y,float h,float span,bool golden){
   float sum=0.;for(char k:s)sum+=width(k);
   float scale=h*.01;
   float delta=(span-sum*scale)/float(s.size()-1);
   float x=center-span*.5;
   CGContextBeginPath(c);
   for(char k:s){
     CGContextSaveGState(c);
     CGContextTranslateCTM(c,x,y);CGContextScaleCTM(c,scale,scale);glyph(k);
     CGContextRestoreGState(c);
     x+=width(k)*scale+delta;
   }
   CGContextSaveGState(c);CGContextClip(c);
   auto space=CGColorSpaceCreateDeviceRGB();
   CGFloat ivo[]={1.,.998,.982,alpha,.97,.943,.892,alpha,.893,.787,.638,alpha};
   CGFloat gold[]={1.,.904,.656,alpha,1.,.788,.427,alpha,.875,.591,.295,alpha};
   CGFloat loc[]={0,.63,1};
   auto grad=CGGradientCreateWithColorComponents(space,golden?gold:ivo,loc,3);
   CGContextDrawLinearGradient(c,grad,CGPointMake(center,y),CGPointMake(center,y+h),kCGGradientDrawsBeforeStartLocation|kCGGradientDrawsAfterEndLocation);
   CGGradientRelease(grad);CGColorSpaceRelease(space);CGContextRestoreGState(c);
  };
  row("THE",514,291,48,224,true);
  row("INVISIBLE",514,386,123,838,false);
  row("PLANET",514,560,163,843,false);
  CGContextRestoreGState(c);
}
