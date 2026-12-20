shader_type spatial;
render_mode unshaded;
uniform sampler2D capture : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D plates : source_color,filter_linear_mipmap,repeat_enable;
uniform vec3 finish : source_color;
uniform float panel_weight=0.7;
uniform float polish=0.28;
void fragment(){
	vec3 n=normalize(NORMAL);
	vec2 coord=n.xy*vec2(0.47,-0.47)+0.5;
	vec3 light=texture(capture,coord).rgb;
	vec3 plate=texture(plates,UV).rgb;
	vec3 surface=mix(vec3(1.),plate*1.17,panel_weight);
	float key=max(0.,dot(n,vec3(-.42,.76,.49)));
	float edge=1.0-abs(n.z);
	vec3 paint=finish*(vec3(.28+key*.34)+light*1.25);
	vec3 reflections=light*light*polish + vec3(.06,.14,.21)*edge*edge;
	ALBEDO=(paint+reflections)*surface;
	if(OUTPUT_IS_SRGB){
		ALBEDO=(finish*(.20+.28*key+light*.84)+reflections*.7)*surface;
	}
}
