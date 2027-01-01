// Orthographic depth and surface colour from the assembled city (bake48.gd).
#include <algorithm>
#include <cstdint>
#include <vector>
#include <cstdio>
#include <cmath>
using namespace std;
struct Point{float x,y,z;};
struct UV{float a,b;};
struct Pixel{float y=-10000;uint8_t b=0,g=0,r=0,shade=0;};
struct Sheet {
 int id,w,h;
 float x0,z0,s,low,high;
 vector<Pixel> pixels;
 void paint(Point a,Point b,Point c,UV uv){
  float ax=(a.x-x0)*s-.5f, az=(a.z-z0)*s-.5f;
  float bx=(b.x-a.x)*s,bz=(b.z-a.z)*s,cx=(c.x-a.x)*s,cz=(c.z-a.z)*s;
  float det=bx*cz-bz*cx;
  if(fabsf(det)<.001f)return;
  int left=max(0,int(ceilf(ax+min({0.f,bx,cx})))),right=min(w-1,int(floorf(ax+max({0.f,bx,cx}))));
  int top=max(0,int(ceilf(az+min({0.f,bz,cz})))),bottom=min(h-1,int(floorf(az+max({0.f,bz,cz}))));
  if(right<left||bottom<top)return;
  int r=int(uv.a)>>8,g=int(uv.a)&255,blue=int(uv.b)&255;
  if(r<5||r>255){r=138;g=145;blue=148;}
  float by=b.y-a.y,cy=c.y-a.y;
  for(int j=top;j<=bottom;++j){
   Pixel* line=pixels.data()+j*w;
   for(int i=left;i<=right;++i){
    float u=((i-ax)*cz-(j-az)*cx)/det,v=((j-az)*bx-(i-ax)*bz)/det;
    if(u<-.00001f||v<-.00001f||u+v>1.00001f)continue;
    float y=a.y+u*by+v*cy;
    auto& p=line[i];
    if(y<p.y||y<low||y>=high)continue;
    p.y=y;p.r=r;p.g=g;p.b=blue;
   }
  }
 }
 void save(){
  // Sun from the northwest. Sweep the skyline along each diagonal.
  vector<float> horizon(w+1,-10000);
  for(int z=0;z<h;++z)for(int x=w-1;x>=0;--x){
   auto& p=pixels[z*w+x];
   float top=horizon[x]-2.35f/s;
   p.shade=clamp((top-p.y)*65.f,0.f,255.f);
   horizon[x+1]=max(top,p.y);
  }
  char name[64];sprintf(name,"sheet%d.raw",id);
  auto f=fopen(name,"wb");
  fwrite(pixels.data(),sizeof(Pixel),pixels.size(),f);fclose(f);
 }
};
int main(){
 vector<Sheet> sheets;
 Sheet t;
 while(scanf("%d%d%d%f%f%f%f%f",&t.id,&t.w,&t.h,&t.x0,&t.z0,&t.s,&t.low,&t.high)==8){
  sheets.push_back(t);sheets.back().pixels.resize(t.w*t.h);
 }
 auto f=fopen("scene.bin","rb");if(!f||sheets.empty())return 1;
 int batch[3];vector<Point> p;vector<int> idx;vector<UV> color;
 while(fread(batch,sizeof(int),3,f)==3){
  int n=batch[0],m=batch[1];
  p.resize(n);idx.resize(m);color.resize(batch[2]?n:0);
  if(fread(p.data(),12,n,f)!=n||fread(idx.data(),4,m,f)!=m||fread(color.data(),8,color.size(),f)!=color.size())return 2;
  for(int j=0;j+2<(m?m:n);j+=3){
   int i=m?idx[j]:j;
   auto a=p[i],b=p[m?idx[j+1]:j+1],c=p[m?idx[j+2]:j+2];
   float lo=min({a.y,b.y,c.y}),hi=max({a.y,b.y,c.y});
   for(auto &layer:sheets)if(hi>=layer.low&&lo<layer.high)layer.paint(a,b,c,color.empty()?UV{}:color[i]);
  }
 }
 fclose(f);
 for(auto& sheet:sheets)sheet.save();
}
