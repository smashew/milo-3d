#!/bin/bash
# Apple Silicon simulator fallback for the Intel-only Godot 4.8 release archive.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export PYTHONPATH="$root/.tools/scons"
cd "$root/.tools/godot-4.8-stable"
# The stock simulator only implements GLES3. Select it before Godot creates
# the display, including the iOS framebuffer that reads project settings.
sed -i '' 's|rendering_method = GLOBAL_GET("rendering/renderer/rendering_method");|rendering_method = "gl_compatibility";|' main/main.cpp
sed -i '' 's|if (GLOBAL_GET("rendering/renderer/rendering_method") == "gl_compatibility")|if (OS::get_singleton()->get_current_rendering_method() == "gl_compatibility")|' platform/ios/display_layer_ios.mm
# Match the software framebuffer, screen bounds and touch coordinates at 1x.
sed -i '' 's/self.contentScaleFactor = \[UIScreen mainScreen\].scale;/self.contentScaleFactor = 1.0;/' drivers/apple_embedded/godot_view_apple_embedded.mm
sed -i '' 's/return \[UIScreen mainScreen\].scale;/return 1.0;/' platform/ios/display_server_ios.mm
"${PYTHON:-python3}" "$root/ios/sim-shaders.py"
"${PYTHON:-python3}" -m SCons -j8 platform=ios target=template_release simulator=yes arch=arm64 \
  accesskit=no vulkan=no metal=no opengl3=yes optimize=none debug_symbols=no \
  modules_enabled_by_default=no module_gdscript_enabled=yes module_freetype_enabled=yes \
  module_text_server_fb_enabled=yes module_svg_enabled=yes module_regex_enabled=yes \
  module_godot_physics_2d_enabled=yes module_godot_physics_3d_enabled=yes \
  module_etc_enabled=yes module_basis_universal_enabled=yes module_webp_enabled=yes
