shader_type spatial;
// Packed sand, spun velvet, brushed gold and pearl hair use local
// coordinates so the grain follows the moving arm and the curled beard.
uniform float wet = 0.;
uniform float charge = 0.;
varying vec3 local;
void vertex() { local = VERTEX; }

float fleck(vec3 v) {
	vec3 p = fract(floor(v) * vec3(0.117,0.139,0.107));
	p += dot(p,p.yzx+17.52);
	return fract((p.x+p.y)*p.z);
}
void fragment() {
	float t = UV2.x;
	float near = 1.-smoothstep(.006,.026,length(fwidth(local)));
	float grit = (fleck(local*153.)-.5)*near;
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	vec3 c = vec3(1.,.75,.39);
	float shine = 0.12;
	ROUGHNESS = 0.8;
	if (t < .5) {
		shine=.26;
		c *= (1.+grit*.52) * (1.-.40*wet);
		ROUGHNESS = .91-.49*wet;
	} else if (t < 1.5) {
		c = vec3(.046,.146,.414) + rim * vec3(.1,.17,.25) + vec3(.013*grit);
		shine=.18;
	} else if (t < 2.5) {
		c = vec3(.043,.015,.008);
	} else if (t < 3.5) {
		c = vec3(1.,.51,.055);
		shine = 1.17+charge;
	} else if (t < 4.5) {
		c = vec3(.7,.36,.15)*(.86+.25*grit+.08*sin(local.y*97.)*near);
	} else if (t < 5.5) {
		c = vec3(1.,.61,.12)+.07*grit;
		METALLIC=.46;
		ROUGHNESS=.30;
		shine=.32;
	} else if (t < 6.5) {
		c = vec3(.98,.92,.79) * (1.+.045*sin(UV.y*42.+UV.x*4.)*near);
		shine=.27;
	} else if (t < 7.5) {
		c = vec3(.016,.039,.135)+rim*vec3(.023,.055,.14);
	} else {
		c=vec3(.023,.66,.72);
		shine=.50;
	}
	ALBEDO = c*UV2.y;
	EMISSION = ALBEDO*shine;
}
