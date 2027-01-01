// Colours in the same working space as the painterly sky and print pass.
// Keep the far end of every layer tied to the current weather, including dusk.
const vec3 INK_DAY56 = vec3(.302,.526,.653);
const vec3 RIM_DAY56 = vec3(.738,.878,.943);

vec3 horizon56(vec3 weather, float slit) {
 return mix(weather,vec3(.86,.24,.18),slit);
}

vec3 depth_air56(vec3 horizon, float elevation, float daylight) {
 float deep=smoothstep(.0,.36,-elevation);
 vec3 tint=mix(vec3(.86,.93,.96),vec3(.775,.86,.89),deep);
 vec3 blue=mix(vec3(.85,.942,.982),vec3(.725,.862,.918),deep);
 float cover=1.-smoothstep(-.25,.02,elevation);
 return mix(horizon,horizon*mix(tint,blue,daylight),cover);
}

float elevation56(float ray_y,float height) {
 return ray_y+clamp(height/14000.,0.,.082);
}
