shader_type spatial;
render_mode unshaded;
uniform vec3 finish : source_color;
uniform float polish;
varying vec3 shade;
void vertex(){
	vec3 n=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
	float sun=max(0.,dot(n,vec3(-.42,.76,.49)));
	float rim=1.-abs(n.z);
	float glint=max(0.,dot(n,vec3(-.27,.52,.81)));
	glint*=glint;
	glint*=glint;
	shade=finish*(.48+.55*sun+.14*n.y)+vec3(.09,.16,.24)*rim*rim+polish*glint*glint;
}
void fragment(){
	ALBEDO=shade;
}
