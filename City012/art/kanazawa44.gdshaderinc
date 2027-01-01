// Paint 7. All facial marks follow the head in millimetres, including the
// far cheek in profile. The metal frames are separate solid geometry.
uniform vec2 glance44=vec2(0.);
uniform float finder44=0.;
vec3 surveyor_face(vec3 base,vec2 p){
 float aa=clamp(length(fwidth(p))*.44,.48,4.);
 vec3 line=vec3(.21,.156,.145);
 vec2 s=vec2(abs(p.x),p.y);
 vec3 c=mix(base,vec3(.83,.57,.43),.16*oval(s-vec2(88.,-66.),vec2(32.,16.),14.+aa));
 vec2 q=s-vec2(53.,-19.);
 float x=q.x;
 float focus=finder44*step(0.,p.x);
 float open_eye=lid*(1.-focus);
 float arch=39.-.16*x-.003*x*x+4.*(1.-open_eye)+2.*smile;
 c=mix(c,line,oval(vec2(x,q.y-arch),vec2(29.,3.1),aa));
 float crease=-17.+.009*x*x;
 c=mix(c,vec3(.71,.456,.36),.48*oval(vec2(x,q.y-crease),vec2(16.,1.),aa));
 if(open_eye<.09){
  c=mix(c,line,oval(vec2(x,q.y+4.-.01*x*x),vec2(21.,2.45),aa));
 }else{
  float upper=mix(-8.,10.-.12*x-.003*x*x,open_eye);
  float mask=ramp(q.y-upper,aa);
  float white=oval(q,vec2(20.,15.),aa)*mask;
  c=mix(c,vec3(1.,.985,.934),white);
  vec2 uv=q-vec2(-1.8+sign(p.x)*glance44.x,2.+glance44.y);
  vec3 iris=mix(vec3(.13,.10,.11),vec3(.37,.28,.21),smoothstep(2.,14.,-uv.y));
  iris=mix(iris,vec3(.12,.09,.09),oval(uv,vec2(4.5,10.),aa));
  iris=mix(iris,vec3(.98,.934,.85),oval(uv-vec2(-sign(p.x)*3.,5.),vec2(1.8,2.),aa));
  c=mix(c,iris,oval(uv,vec2(7.4,14.5),aa)*white);
  c=mix(c,line,oval(vec2(x,q.y-upper),vec2(23.,2.5),aa));
 }
 float curve=p.y+127.-(.003+.011*smile)*p.x*p.x;
 c=mix(c,vec3(.41,.247,.19),oval(vec2(p.x,curve),vec2(16.+5.*smile,1.55),aa));
 // Sparse whiskers, varying both spacing and inclination.
 for(int j=0;j<5;j++){
  float i=float(j);
  vec2 h=s-vec2(18.+11.*i+2.*sin(i*7.+p.x*.006),-162.+2.4*i+3.*sin(i*4.+sign(p.x)));
  c=mix(c,vec3(.42,.29,.24),.78*oval(vec2(h.x-.34*h.y,h.y),vec2(1.15,4.+mod(i,3.)),aa));
 }
 return c;
}
// Paint 8. A broad sky reflection and a narrow glint travel over the curved glass.
vec3 surveyor_glass(vec3 base,vec3 p,vec3 eye){
 float u=p.x+.65*(p.y-.12)+eye.x*.045;
 float strip=1.-smoothstep(.013,.016,abs(u+.058));
 float edge=1.-smoothstep(.002,.004,abs(u+.036));
 float glint=1.-smoothstep(.003,.005,abs(u-.068));
 return mix(base,vec3(.53,.62,.73),.36*strip+.52*edge+.28*glint+.1*smoothstep(.08,.15,p.y));
}
