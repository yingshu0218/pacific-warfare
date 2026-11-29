shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

// Original analytic masks. One material per reusable mesh slot; no TIME/random state.
uniform int effect_mode = 0; // Legacy modes 0–5; muzzle 6, flak 7, impact smoke 8, impact flare 9, sparks 10, barrel flare 11
uniform bool tracer_residue = false; // Last traveled streak without a live head.
uniform bool fixed_tracer = false; // High-contrast fixed aircraft gun representation.
uniform bool air_tracer = false; // Brighter aircraft-only branch of the crossed tracer ribbons.
uniform vec4 tint : source_color = vec4(1.0);
uniform float fade = 1.0;
uniform float phase = 0.0;
uniform float seed = 0.0;
uniform int burst_profile = 0;
uniform int muzzle_style = 0;
uniform float flash_bleed = 0.0;
uniform bool flash_volume = false;
uniform vec3 trail_axis = vec3(0.0);
uniform float trail_stretch = 1.0;
uniform float water_fade_m = 0.0;
varying float world_height_m;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453);
}
float noise2(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),f.x),f.y);
}
float cloud(vec2 p) {
	return noise2(p)*0.6 + noise2(p*2.1)*0.28 + noise2(p*4.3)*0.12;
}
float lobed_radius(vec2 p, float profile) {
	// Rounded, overlapping eddies with different silhouettes for each profile.
	if (profile == 6.0) {
		float shape = mod(float(burst_profile),3.0);
		float lean = (seed-.5)*.44;
		float jet = length((p-vec2(.12+lean,-.11+shape*.10))*vec2(1.24,1.06));
		float shoulder = length((p+vec2(.34,-lean))*vec2(1.65,1.78));
		float edge_lobe = length((p-vec2(-.04+lean,.37-shape*.24))*vec2(1.72+shape*.18,1.8));
		if (muzzle_style == 1) {
			float skim = length((p-vec2(-.14+lean,-.06))*vec2(.80,2.5));
			float curl = length((p-vec2(.52,.12+lean))*vec2(2.85,2.21));
			return min(skim,curl+.17);
		}
		float tuft = length((p-vec2(.41-shape*.25,-.42+lean))*vec2(2.2,1.48));
		return min(min(min(jet,shoulder),edge_lobe+.04),tuft+.12);
	}
	if (profile == 7.0) {
		if (burst_profile == 1) {
			float core = length((p-vec2(0.06,-0.12))*vec2(1.37,1.06));
			float peak = length((p-vec2(-0.21,0.33))*vec2(1.71,1.54));
			return min(core,peak);
		}
		if (burst_profile == 2) {
			float core = length((p-vec2(-0.15,0.08))*vec2(1.14,1.63));
			float satellite = length((p-vec2(0.39,-0.22))*vec2(1.62,1.89));
			float tuft = length((p-vec2(0.18,0.41))*1.78);
			return min(tuft,min(core,satellite));
		}
		float left = length((p+vec2(0.32,0.1))*1.5);
		float right = length((p-vec2(0.27,0.05))*1.35);
		float crown = length((p-vec2(0.03,0.37))*1.8);
		return min(crown,min(left,right));
	}
	float stem = length((p+vec2(0.05,0.23))*vec2(1.7,1.07));
	float head = length((p-vec2(0.05,0.23))*vec2(1.06,1.48));
	return min(stem,head);
}
void vertex() {
	if ((effect_mode == 0 || effect_mode >= 4) && !flash_volume) {
		vec2 axis = (VIEW_MATRIX * vec4(trail_axis,0.0)).xy;
		if (length(axis)>0.001) {
			axis=normalize(axis);
			VERTEX.xy=mat2(axis,vec2(-axis.y,axis.x))*vec2(VERTEX.x*trail_stretch,VERTEX.y);
		}
		// Camera-facing quad, retaining each pooled instance's world scale.
		MODELVIEW_MATRIX = mat4(vec4(length(MODEL_MATRIX[0].xyz),0,0,0),
			vec4(0,length(MODEL_MATRIX[1].xyz),0,0),
			vec4(0,0,length(MODEL_MATRIX[2].xyz),0), MODELVIEW_MATRIX[3]);
	}
	world_height_m=(INV_VIEW_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.0)).y;
}
void fragment() {
	vec2 p = UV*2.0-1.0;
	float radius = length(p);
	float grain = 0.0;
	if (effect_mode <= 8 && effect_mode != 3 && effect_mode != 5) {
		vec2 evolution = effect_mode >= 6 ? vec2(0.28,-0.33) : vec2(0.09,-0.12);
		grain = cloud(UV*5.0 + vec2(seed*29.0,seed*17.0) + phase*evolution);
	}
	float mask;
	vec3 color = tint.rgb;
	if (effect_mode == 0) {
		float contour = radius + (grain-0.5)*0.42;
		mask = (1.0-smoothstep(0.45,1.0,contour)) * mix(0.55,1.0,grain);
		color *= mix(0.7,1.3,grain);
	} else if (effect_mode == 1) {
		mask = mix(0.38,0.9,grain) * (1.0-smoothstep(0.65,1.0,UV.y));
		color *= mix(0.8,1.1,grain);
	} else if (effect_mode == 2) {
		float ring = smoothstep(0.16,0.45,radius) * (1.0-smoothstep(0.72,1.0,radius));
		mask = ring * smoothstep(0.24,0.64,grain) * 0.75;
	} else if (effect_mode == 3) {
		if (fixed_tracer) {
			// Crossed ribbon UV.y = 0 at the moving endpoint, +1 at the back.
			// A short pale cap and the warm after-trace are separate masks.
			float along = UV.y;
			float lateral = abs(p.x);
			float head = (1.0-smoothstep(0.18,0.66,lateral))
				* (1.0-smoothstep(0.045,0.14,along));
			float head_glow = (1.0-smoothstep(0.25,1.0,lateral))
				* (1.0-smoothstep(0.055,0.17,along)) * 0.52;
			float taper = mix(0.76,0.36,along);
			float pale_tail = (1.0-smoothstep(0.16,1.0,lateral/taper))
				* smoothstep(0.035,0.16,along)
				* (1.0-smoothstep(0.19,1.0,along));
			if (tracer_residue) {
				head = 0.0;
				head_glow = 0.0;
			}
			float amber = pale_tail * 0.48;
			mask = max(max(head,head_glow),amber);
			color = mix(tint.rgb,vec3(1.0,0.995,0.93),head);
			EMISSION = vec3(0.77,0.53,0.22)*head;

		} else if (air_tracer) {
			float core = 1.0-smoothstep(0.22,0.49,abs(p.x));
			float halo = 1.0-smoothstep(0.28,1.0,abs(p.x));
			float tail = 1.0-smoothstep(0.19,1.0,UV.y);
			mask = max(core, halo*0.40)*tail;
			color = mix(tint.rgb,vec3(1.0,0.90,0.55),core*tail);
			EMISSION = vec3(0.46,0.24,0.06)*core*tail;
		} else {
			float core = pow(max(0.0,1.0-abs(p.x)),1.5);
			mask = core * pow(max(0.0,1.0-UV.y),0.9);
			color = mix(tint.rgb,vec3(1.0,0.96,0.7),core*(1.0-UV.y));
		}
	} else if (effect_mode == 4) {
		mask = (1.0-smoothstep(0.12,1.0,radius+(grain-0.5)*0.5));
		color = mix(tint.rgb,vec3(1.0,0.86,0.25),max(0.0,1.0-radius*2.0));
	} else if (effect_mode == 5) {
		mask = pow(max(0.0,1.0-radius),1.5);
	} else if (effect_mode <= 8) {
		float profile = float(effect_mode);
		p.y = -p.y;
		// Dark cores with soft, broken outer lobes. Later air entrainment
		// erodes the edge as the CPU grows and fades the world-space volume.
		float twist = (seed-.5)*3.8 + phase*(seed-.5)*.47;
		vec2 form_p = effect_mode==7 ? mat2(vec2(cos(twist),sin(twist)),vec2(-sin(twist),cos(twist)))*p : p;
		float contour = lobed_radius(form_p,profile)+(grain-.47)*0.40+phase*0.14;
		float edge = mix(0.88,0.71,phase);
		mask = (1.0-smoothstep(0.24,edge,contour))*mix(0.54,1.0,grain);
		float lit = smoothstep(-0.6,0.55,p.y-p.x*0.37+(grain-.5)*1.4);
		color *= mix(.42,1.46,lit);
		if (effect_mode == 6) {
			vec2 seed_v=vec2(seed*21.0,seed*11.0);
			float macro = cloud(form_p*2.35+seed_v-vec2(phase*.5,phase*1.13));
			float detail = cloud(form_p*7.0 + seed_v.yx + vec2(phase*1.09,-phase*.3));
			// Uneven high-opacity center and a broken, separately lit perimeter.
			float pocket = smoothstep(.24,.66,macro*.79+detail*.21);
			float interior = 1.0-smoothstep(.12,.64,contour+(macro-.5)*.19);
			mask *= mix(.49,.99,pocket) * mix(.80,1.07,interior);
			color *= mix(.58,1.29,pocket);
			color = mix(color,color*vec3(.94,1.00,1.095),smoothstep(.06,.61,phase));
			if (muzzle_style == 1) {
				mask *= smoothstep(.13,.57,detail)*.83;
				color=mix(color, vec3(.63,.61,.56), .19);
			}
			if (muzzle_style == 3) {
				mask *= smoothstep(.23,.71,macro)*.81;
			}
			float light_core = flash_bleed * interior * smoothstep(.27,.60,macro);
			color = mix(color,vec3(.94,.74,.43),light_core*.63);
			EMISSION=vec3(.31,.16,.052)*light_core;
		}
	} else if (effect_mode == 9) {
		float flame = length(p*vec2(.85,1.4));
		float core = 1.0-smoothstep(0.10,0.48,flame);
		float halo = 1.0-smoothstep(0.15,0.87,flame);
		color = mix(tint.rgb,vec3(1.0,0.96,0.74),core);
		EMISSION = color*core*.65;
		mask = max(core,halo*.74);
	} else if (effect_mode == 11 && flash_volume) {
		float hot = step(.49, UV.x);
		float z = UV.y;
		float contour = abs(dot(normalize(NORMAL),normalize(VIEW)));
		float lobes = .86+.14*sin(UV.x*73.0+z*9.0+seed*5.0);
		float tip = 1.0-smoothstep(.64,1.0,z);
		float ignition = smoothstep(0.0,.09,z);
		float cool = smoothstep(.09,.83,z)*.57+phase*.35;
		vec3 skin = mix(vec3(1.0,.79,.30),vec3(.81,.22,.035),cool);
		vec3 inner = mix(vec3(1.0,1.0,.93),vec3(1.0,.77,.29),smoothstep(.43,1.0,z)*.73);
		color = mix(skin,inner,hot);
		mask = ignition*tip*lobes*mix(.09+.40*contour,.57+.38*contour,hot);
		EMISSION = color*mix(.27,1.05,hot)*(1.0-phase*.62);
	} else if (effect_mode == 11) {
		// Short white core at the muzzle, tapered amber lobes down the flash axis.
		float x = p.x;
		float f = max(0.0,x);
		float ripple = sin(x*12.0+seed*6.2832)*0.045;
		float flame = length(vec2((x-.12)*1.30,(p.y-ripple)*(2.5+f*1.9)));
		float core_field = length(vec2((x+.18)*1.55,p.y*4.5));
		float core = 1.0-smoothstep(.075,.56,core_field);
		float halo = 1.0-smoothstep(.15,.93,flame);
		float flank = 1.0-smoothstep(.08,.80,length((p-vec2(.27,.13+seed*.09))*vec2(2.75,4.2)));
		mask = max(core,max(halo*.77,flank*.39));
		color = mix(tint.rgb,vec3(1.0,.975,.89),smoothstep(.12,.8,core));
		EMISSION = vec3(.68,.45,.19)*core*(1.0-phase*.55);
	} else {
		// Five short streaks share one billboard and fan outward from contact.
		float angle = atan(p.y,p.x)+seed*6.2832;
		float spoke = fract(angle*0.7958+0.5)-0.5;
		float lane = floor(angle*0.7958+0.5);
		float end = 0.36+0.56*hash21(vec2(lane,seed));
		float front = end*mix(.32,1.0,phase);
		mask = (1.0-smoothstep(.009,.055,abs(spoke)*radius))
			* smoothstep(front-.18,front-.07,radius)*(1.0-smoothstep(front-.03,front,radius));
		color = mix(tint.rgb,vec3(1.0,.92,.65),smoothstep(front-.12,front,radius));
	}
	if (effect_mode == 0 || effect_mode == 4 || (effect_mode >= 6 && effect_mode <= 8)) {
		// Noise may expand the radial contour; UV edges must still be exactly clear.
		float edge=min(min(UV.x,1.0-UV.x),min(UV.y,1.0-UV.y));
		mask *= smoothstep(0.0,0.12,edge);
	}
	// A large billboard can intersect the opaque y=0 sea inside its UV mask.
	// Fade before that depth boundary rather than exposing a hard waterline cut.
	if (water_fade_m>0.0) mask *= smoothstep(0.05,water_fade_m,world_height_m);
	ALBEDO = color;
	ALPHA = mask * tint.a * fade;
	if (ALPHA < 0.012) discard;
}
