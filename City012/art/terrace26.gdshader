shader_type spatial;
render_mode diffuse_lambert;
uniform sampler2D paper:repeat_enable,filter_linear_mipmap;
varying vec3 pos;
varying vec3 wall;
varying vec3 n;
varying vec3 offset;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=MODEL_NORMAL_MATRIX*NORMAL;
 offset=VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 wall=INSTANCE_CUSTOM.rgb;
}
void fragment(){
 vec3 axis=abs(normalize(n));
 vec2 uv=axis.x>axis.z?offset.zy:offset.xy;
 vec2 coord=axis.x>axis.z?pos.zy:pos.xy;
 float dye=texture(paper,coord*vec2(.088,.01)).r-.5;
 float pulp=texture(paper,coord*.22).g-.5;
 float base=wall.x*(.76+.27*dye+.14*pulp);
 vec3 albedo=base*vec3(.983,1.,.96);
 if(wall.y>.5 && axis.y<.5){
  vec2 bay=uv/vec2(wall.y>2.5?3.6:4.6,4.2);
  vec2 half_size=wall.y>2.5?vec2(.22,.375):(wall.y>1.5?vec2(.33,.27):vec2(.455,.326));
  vec2 blend=max(fwidth(bay)*.56,vec2(.001));
  vec2 pane=1.-smoothstep(half_size-blend,half_size+blend,abs(fract(bay)-.5));
  float glass=pane.x*pane.y;
  float shade=fract(sin(dot(floor(bay),vec2(31.7,73.1))+wall.z)*1298.3);
  vec3 interior=vec3(.092,.143,.169)+vec3(.16,.19,.20)*pow(shade,4.);
  albedo=mix(albedo,interior,glass);
 }
 ALBEDO=albedo;
 ROUGHNESS=.92;
 SPECULAR=.1;
}
