shader_type spatial;
varying vec3 local;
void vertex(){local=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float h(vec3 p){
 p=fract(p*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);
}
float n(vec3 p){
 vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 vec2 v;
 for(int j=0;j<2;j++){
 vec3 a=i+vec3(0,0,float(j));
 v[j]=mix(mix(h(a),h(a+vec3(1,0,0)),f.x),mix(h(a+vec3(0,1,0)),h(a+vec3(1,1,0)),f.x),f.y);}
 return mix(v.x,v.y,f.z);
}
void fragment(){
 float a=n(local*4.)*.65+n(local*14.)*.25+n(local*49.)*.1;
 float b=n(local*62.);
 ALBEDO=mix(vec3(.018,.006,.042),vec3(.41,.043,.087),smoothstep(.25,.78,a));
 ALBEDO+=vec3(.08,.14,.18)*pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
 ROUGHNESS=.18+b*.23;
 NORMAL_MAP=vec3(.5+.12*(b-.5),.5+.12*(a-.5),1.);
 SPECULAR=.7;
}
