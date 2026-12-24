shader_type sky;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
uniform vec3 high:source_color;
uniform vec3 low:source_color;
uniform float dusk=0.;
uniform vec3 sun_dir=vec3(1.,.032,0.);
uniform float sun_strength=-1.;
uniform float wash=0.;
uniform float wind=0.;
uniform float slit=0.;
void sky(){
 vec3 dir=EYEDIR;
 float h=max(0.,dir.y);
 vec2 uv=dir.xz/(h+.13)*vec2(.074,.22);
 vec3 n=texture(paper,uv+vec2(wind,0.)).rgb;
 float cloud=smoothstep(.42,.72,n.r+.18*(n.g-.5));
 vec3 sky_color=mix(low,high,smoothstep(-.01,.56,h));
 vec3 sky=mix(sky_color,low*1.12,cloud*.28*smoothstep(.01,.13,h));
 float r=distance(dir,normalize(sun_dir));
 sky+=(sun_strength<0.?dusk:sun_strength)*(vec3(1.,.41,.14)*exp(-r*9.)+vec3(2.,1.51,1.23)*(1.-smoothstep(.019,.020,r)));

 vec3 red=mix(vec3(.95,.095,.13),vec3(.23,.026,.071),smoothstep(.00,.26,h));
 red+=vec3(.19,.057,.022)*cloud+vec3(1.5,.46,.23)*exp(-r*7.);
 red+=vec3(3.,2.4,2.3)*(1.-smoothstep(.057,.059,r));
 if(wash>.001){
  vec2 plane=dir.xz/(h+.22);
  vec2 at=plane*vec2(.154,.294)+vec2(.4*wind,.17);
  float shape=texture(paper,at*.51).g;
  float plume=texture(paper,at*vec2(1.3,2.4)+.021*shape).r;
  float paint=texture(paper,at*vec2(3.,10.)).b;
  float cirrus=smoothstep(.543,.706,shape*.71+plume*.24+.05*paint);
  vec3 blue=mix(vec3(.89,.968,.989),vec3(.49,.806,.953),smoothstep(.02,1.08,h));
  vec3 cloud_tint=mix(vec3(.85,.938,.99),vec3(1.,1.,.996),smoothstep(.54,.68,plume));
  vec3 day=mix(blue,cloud_tint,.95*cirrus+.046*n.r);
  day+=vec3(.27,.228,.14)*exp(-r*3.9)+vec3(1.42,.91,.59)*(1.-smoothstep(.02,.024,r));
  sky=mix(sky,day,wash);
 }
 COLOR=mix(sky,red,slit);
}

