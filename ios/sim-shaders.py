"""Specialize Godot 4.8's GLES templates for this game's CPU simulator.

All game meshes use uncompressed positions, no skinning or multiview, and
opaque albedo with lighting in the material. Keep the generated material
code. Avoid passing the entire scene uniform block to a function per vertex.
"""
from pathlib import Path

root = Path("drivers/gles3/shaders")
marker = "// Secret Station CPU renderer"

def specialize(name, start, end, body):
    path = root / name
    source = path.read_text()
    stamp = marker + " " + start.splitlines()[0]
    if stamp in source:
        return
    if source.count(start) != 1:
        raise RuntimeError(f"Unexpected {name} template at {start}")
    first = source.index(start)
    last = source.index(end, first) if end else len(source)
    path.write_text(source[:first] + stamp + "\n" + body + source[last:])

specialize("scene.glsl", "void vertex_shader(vec4 vertex_angle_attrib_input,", "/* clang-format off */\n#[fragment]", """
void main() {
    highp vec3 vertex = vertex_angle_attrib.xyz * compressed_aabb_size + compressed_aabb_position;
    highp mat4 model_matrix = world_transform;
    highp mat4 modelview = scene_data_block.data.view_matrix * model_matrix;
#ifdef NORMAL_USED
    vec3 normal = oct_to_vec3(axis_tangent_attrib.xy * 2.0 - 1.0);
    highp mat3 model_normal_matrix = mat3(model_matrix);
    if (bool(model_flags & uint(FLAGS_NON_UNIFORM_SCALE))) {
        model_normal_matrix = transpose(inverse(model_normal_matrix));
    }
    highp mat3 modelview_normal = mat3(scene_data_block.data.view_matrix) * model_normal_matrix;
#endif
#ifdef UV_USED
    uv_interp = uv_attrib;
#endif
#ifdef COLOR_USED
    color_interp = color_attrib;
#endif
    float point_size = 1.0;
    {
#CODE : VERTEX
    }
    gl_PointSize = point_size;
    vertex_interp = (modelview * vec4(vertex, 1.0)).xyz;
#ifdef NORMAL_USED
    normal_interp = normalize(modelview_normal * normal);
#endif
    gl_Position = scene_data_block.data.projection_matrix * vec4(vertex_interp, 1.0);
}

""")

specialize("scene.glsl", "void main() {\n#ifndef RENDER_MOTION_VECTORS\n\t//lay out everything", None, """
void main() {
    vec3 albedo = vec3(1.);
    vec3 emission = vec3(0.);
    float metallic = 0., roughness = 1., specular = .5, alpha = 1.;
#ifdef NORMAL_USED
    vec3 normal = normal_interp;
#ifdef DO_SIDE_CHECK
    if (!gl_FrontFacing) normal = -normal;
#endif
#endif
#ifdef UV_USED
    vec2 uv = uv_interp;
#endif
#ifdef COLOR_USED
    vec4 color = color_interp;
#endif
    {
#CODE : FRAGMENT
    }
#if !defined(RENDER_MATERIAL) && !defined(RENDER_MOTION_VECTORS)
    frag_color = vec4(albedo, 1.);
#endif
}
""")

specialize("canvas.glsl", "void main() {\n\tvec4 color = color_interp;", None, """
void main() {
#ifdef USE_PRIMITIVE
    frag_color = color_interp;
#else
    frag_color = color_interp * texture(color_texture, uv_interp);
#endif
}
""")
