shader_type spatial;
uniform vec3 tint : source_color = vec3(.42,.49,.56);
varying vec3 p;
void vertex(){p=VERTEX;}
float grain(vec3 v){
 v=fract(v*.1031);
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
void fragment(){
 float grit=grain(floor(p*96.));
 float brush=grain(floor(p*vec3(5.,130.,5.)));
 float wear=smoothstep(.91,1.,brush)*step(.5,grit);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 ALBEDO=tint*(.68+.28*grit+.2*brush)+vec3(.18)*wear;
 ROUGHNESS=.23+.32*grit;
 METALLIC=.58;
 EMISSION=vec3(.08,.18,.3)*edge;
}
