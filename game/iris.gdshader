shader_type spatial;
void fragment(){
 vec3 p=normalize(NORMAL);
 float a=atan(p.y,p.x);
 float r=length(p.xy);
 float rays=sin(a*92.+sin(a*21.)*4.+r*6.)*.17+sin(173.*a+r*13.)*.13;
 vec3 iris=mix(vec3(1.,.44,.025),vec3(.35,.008,.002),smoothstep(.32,.95,r))*(.85+rays);
 iris*=1.-smoothstep(.79,.98,r);
 float pupil=smoothstep(.98,1.06,length(p.xy/vec2(.15+.023*sin(TIME*3.),.66)));
 ALBEDO=mix(vec3(.003,.001,.009),iris,pupil);
 EMISSION=iris*pupil*1.4;
 ROUGHNESS=.12;
}
