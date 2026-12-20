shader_type canvas_item;
uniform vec2 drift;
uniform bool tracking = false;
uniform mat3 look;
float hash(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
 vec2 i=floor(p),u=fract(p);u=u*u*(3.-2.*u);
 return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
float clouds(vec2 p){
 float a=.5,s=0.;
 for(int j=0;j<7;j++){s+=noise(p)*a;p=mat2(vec2(1.6,1.23),vec2(-1.23,1.6))*p+7.;a*=.51;}
 return s;
}
void fragment(){
 vec2 p=(UV-.5)*vec2(1.6,1.)+drift;
 if(tracking){
  float yaw=atan(look[2].x,look[2].z);
  p.x-=yaw*1.15;
 }
 float sky_x=p.x;
 p.x=sin(p.x/1.15)*1.15;
 float m=clouds(p*3.+2.);
 float dust=clouds(p*7.+m*3.);
 float band=exp(-abs(p.y+.17+p.x*.43+m*.4-.21)*6.);
 vec3 c=vec3(.012,.023,.062)+mix(vec3(.05,.34,.54),vec3(.58,.23,.48),m)*band*dust*dust*2.;
 for(int i=0;i<3;i++){
  vec2 g=p*(350.-float(i)*145.);
  float h=hash(floor(g));
  if(h>.975){
   float d=length(fract(g)-.5);
   c+=vec3(.78,.88,1.)*pow(h,180.)*(exp(-d*(10.+float(i)*15.)) + .12*exp(-d*7.));
  }
 }
 p.x=sky_x;
 vec2 q=(p-vec2(-.56,.39))/.59;
 float r=length(q);
 vec3 light=normalize(vec3(.86,-.51,-.24));
 float rim=max(0.,dot(normalize(q),light.xy));
 c+=vec3(.14,.54,1.)*exp(-abs(r-1.)*19.)*rim;
 if(r<1.){
  vec3 n=vec3(q,sqrt(1.-r*r));
  vec2 uv=n.xy/(.38+n.z)+vec2(.8,.9);
  float land=clouds(uv*5.);
  float cloud=clouds(uv*12.+land*1.7);
  vec3 surface=mix(vec3(.016,.14,.31),vec3(.22,.34,.32),smoothstep(.52,.56,land));
  surface=mix(surface,vec3(.96,.98,1.),smoothstep(.45,.75,cloud));
  float sun=max(0.,dot(n,light));
  c=vec3(.009,.019,.052)+surface*pow(sun,.65)+vec3(.12,.45,.93)*pow(1.-n.z,3.)*rim;
 }
 c+=vec3(.57,.85,1.)*exp(-abs(r-1.)*180.)*rim;
 vec2 s=p-vec2(.57,-.27);
 c+=vec3(1.,.68,.38)*(.011/max(.005,length(s))+.26*exp(-8.*abs(s.x)-320.*abs(s.y)));
 COLOR=vec4(c,1.);
}
