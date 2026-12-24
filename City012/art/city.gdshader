shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
uniform vec2 climate=vec2(0.);
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
varying vec3 wp;
varying vec3 paint;
uniform float sunbeam=0.;
void vertex(){
 wp=VERTEX;
 paint=vec3(floor(UV.x/256.),mod(UV.x,256.),UV.y)/255.;
}
void fragment(){
 vec3 face=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 NORMAL=dot(face,VIEW)<0.?-face:face;
 vec3 n=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
 vec3 a=abs(n);
 bool horizontal=a.y>max(a.x,a.z);
 vec2 q=horizontal?wp.xz:vec2(a.x>a.z?wp.z:wp.x,wp.y);
 float noise=texture(paper,q*.016).r-.5;
 float dirt=texture(paper,q*vec2(.116,.003)).g-.5;
 vec3 c=mix(paint,vec3(dot(paint,vec3(.24,.62,.14))),.27);
 c=mix(c,vec3(.46,.49,.495),.1);
 c*=1.+.32*noise+.19*dirt;
 if(!horizontal){
  float v=smoothstep(.08,.3,dirt+.54*noise);
  c=mix(c,c*vec3(.77,.69,.61),.5*v);
 }else if(n.y>.62){
  c=mix(c,vec3(.84,.86,.84),smoothstep(.46,.88,paint.r)*.24);
 }
 float sky_face=smoothstep(.44,.91,n.y);
 vec2 field=wp.xz*.034;
 vec3 pulp=texture(paper,field).rgb-.5;
 float wetness=climate.x*(.28+.72*sky_face);
 float snowcap=climate.y*sky_face*smoothstep(-.38,.16,pulp.g+.27*pulp.r+.15);
 c=mix(c,vec3(dot(c,vec3(.24,.63,.13)))*vec3(.90,.99,1.04),.16);
 c*=1.+.13*pulp.b;
 c*=1.-wetness*.33;
 float pool=smoothstep(.04,.17,pulp.g+.08*pulp.b)*sky_face*wetness;
 c+=vec3(.085,.115,.14)*pool;
 c=mix(c,vec3(.795,.857,.87)+pulp.r*.11,.84*snowcap);

 vec3 pos=wp;
 float lane=smoothstep(654.,704.,pos.x)*(1.-smoothstep(878.,941.,pos.x))*(1.-smoothstep(.1,2.5,abs(pos.y-540.)));
 float path=abs(pos.z+1180.+.63*pulp.x);
 float shine=(1.-smoothstep(1.,5.,path))*.38+.83*exp(-path*.33);
 EMISSION=vec3(1.,.24,.105)*lane*shine*(.73+.5*pulp.g+.37*pulp.b)*sunbeam;
 ALBEDO=c;
 ROUGHNESS=.94;
 SPECULAR=.1;
 ROUGHNESS=mix(.91,.24,pool);
 SPECULAR=.12+.46*pool;
}

