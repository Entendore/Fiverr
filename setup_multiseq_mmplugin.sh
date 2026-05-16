#!/bin/bash
set -e

# === Configuration ===
SDK_REPO="https://github.com/4ms/metamodule-plugin-sdk.git"
SDK_DIR="metamodule-plugin-sdk"
VCV_REPO="https://github.com/j4s0n-c/trowaSoft-VCV.git"
VCV_DIR="trowaSoft-VCV"
PLUGIN_DIR="multiSeq-mmplugin"
PLUGIN_NAME="trowaSoft-multiSeq"
SVG_TO_PNG_SCRIPT="${SDK_DIR}/scripts/SvgToPng.py"

# === Pre-checks ===

if ! command -v inkscape &> /dev/null; then
  echo "❌ inkscape is not installed or not in PATH. Please install inkscape."
  exit 1
fi

if [ ! -f "$SVG_TO_PNG_SCRIPT" ]; then
  echo "❌ SVG to PNG converter script not found at $SVG_TO_PNG_SCRIPT"
  exit 1
fi

# === Cleanup previous plugin directory ===

echo "Cleaning up previous plugin directory..."
if [ -d "$PLUGIN_DIR" ]; then
  rm -rf "$PLUGIN_DIR"
  echo "✅ Removed existing $PLUGIN_DIR"
fi

# === Clone repos ===

echo "Cloning MetaModule SDK..."
if [ -d "$SDK_DIR" ]; then
  echo "SDK directory '$SDK_DIR' already exists. Skipping clone."
else
  git clone --recursive "$SDK_REPO" "$SDK_DIR"
fi

echo "Cloning trowaSoft-VCV plugin source..."
if [ -d "$VCV_DIR" ]; then
  echo "VCV plugin directory '$VCV_DIR' already exists. Skipping clone."
else
  git clone "$VCV_REPO" "$VCV_DIR"
fi

# === Setup plugin folder ===

echo "Setting up plugin directory..."
mkdir -p "$PLUGIN_DIR/src"
mkdir -p "$PLUGIN_DIR/assets"

echo "Copying all files from src directory..."
cp -r "$VCV_DIR/src/." "$PLUGIN_DIR/src/"

echo "Removing unrelated Module_*.cpp files except multiSeq..."
find "$PLUGIN_DIR/src" -type f \( \
  -name 'Module_*.cpp' -o -name 'Module_*.hpp' \
\) ! -name 'Module_multiSeq.cpp' \
   ! -name 'Module_multiSeq64.cpp' \
   ! -name 'Module_multiSeq.hpp' \
   ! -name 'Module_multiSeq64.hpp' \
   ! -name 'Module_voltSeq.cpp' \
   ! -name 'Module_voltSeq.hpp' \
   ! -name 'Module_trigSeq.cpp' \
   ! -name 'Module_trigSeq.hpp' \
   ! -name 'Module_polyGen.cpp' \
   ! -name 'Module_polyGen.hpp' \
-exec rm -v {} \;

echo "Removing all files with 'OSC' in filename..."
find "$PLUGIN_DIR/src" -type f \( -iname '*osc*.cpp' -o -iname '*osc*.hpp' \) -exec rm -v {} \;

# === Write plugin-mm.json ===

echo "Writing plugin-mm.json..."
cat > "$PLUGIN_DIR/plugin-mm.json" <<EOF
{
  "MetaModuleBrandName": "trowaSoft",
  "MetaModulePlugins": [
    {
      "slug": "multiSeq64",
      "name": "multiSeq",
      "description": "64-step trigger/variable voltage/note sequencer adapted for MetaModule hardware (no OSC, encoder-based step selection).",
      "manualUrl": "https://github.com/j4s0n-c/trowaSoft-VCV#multiseq"
    }
  ]
}
EOF

# === Write plugin.json ===

echo "🧾 Writing plugin.json..."
cat > "$PLUGIN_DIR/plugin.json" <<EOF
{
  "slug": "trowaSoft-multiSeq",
  "name": "trowaSoft-multiSeq",
  "brand": "trowaSoft",
  "version": "2.0.9",
  "license": "BSD-3-Clause",
  "author": "j4s0n-c",
  "authorEmail": "trowasoft.vcv@gmail.com",
  "authorUrl": "https://github.com/j4s0n-c/",
  "pluginUrl": "https://github.com/j4s0n-c/trowaSoft-VCV",
  "manualUrl": "https://github.com/j4s0n-c/trowaSoft-VCV#multiseq",
  "sourceUrl": "https://github.com/j4s0n-c/trowaSoft-VCV",
  "changelogUrl": "https://github.com/j4s0n-c/trowaSoft-VCV/blob/v2/CHANGELOG.md",
  "donateUrl": "https://paypal.me/j4s0n",
  "modules": [
    {
      "slug": "multiSeq64",
      "name": "multiSeq",
      "description": "64-step trigger/variable voltage/note sequencer adapted for MetaModule hardware (no OSC, encoder-based step selection).",
      "manualUrl": "https://github.com/j4s0n-c/trowaSoft-VCV#multiseq",
      "tags": [
        "Sequencer"
      ]
    }
  ]
}
EOF

# === Asset conversion ===

echo "🎨 Converting SVGs from res/ to PNGs in assets/, preserving subfolder layout..."

SRC_RES="$(realpath "$VCV_DIR/res")"
DST_ASSETS="$PLUGIN_DIR/assets"

# Find all directories under res/, including res/ itself
mapfile -t all_dirs < <(find "$SRC_RES" -type d)

for src_dir in "${all_dirs[@]}"; do
  # Get relative path from res/
  rel_path="${src_dir#$SRC_RES/}"
  # If rel_path is the full path (meaning src_dir == SRC_RES), make rel_path empty string
  if [ "$rel_path" = "$src_dir" ]; then
    rel_path=""
  fi

  dst_dir="$DST_ASSETS/$rel_path"
  mkdir -p "$dst_dir"

  # Convert SVGs in this directory to PNG
  shopt -s nullglob
  svgs=("$src_dir"/*.svg)
  if [ ${#svgs[@]} -gt 0 ]; then
    echo "🔄 ${rel_path:-.}: Converting SVGs to PNG"
    python3 "$SVG_TO_PNG_SCRIPT" --input "$src_dir" --output "$dst_dir" --height=240 || {
      echo "⚠️ Failed to convert SVGs in $src_dir"
    }
  fi
  shopt -u nullglob

  # Copy non-SVG files (fonts, PNGs, etc.) from this directory
  find "$src_dir" -maxdepth 1 -type f ! -name "*.svg" -exec cp -u {} "$dst_dir" \;
done

# Remove any remaining SVG files from assets directory
find "$DST_ASSETS" -name '*.svg' -exec rm -f {} +

echo "✅ All assets converted. Folder structure preserved under: $DST_ASSETS"
echo "✅ All SVGs converted to PNG and stored in assets/"

# === Write CMakeLists.txt ===

echo "📝 Writing CMakeLists.txt..."
cat > "$PLUGIN_DIR/CMakeLists.txt" <<EOF
cmake_minimum_required(VERSION 3.22)

# Automatically set SDK path
if(NOT "\${METAMODULE_SDK_DIR}" STREQUAL "")
  message("METAMODULE_SDK_DIR set by CMake variable \${METAMODULE_SDK_DIR}")
elseif (DEFINED ENV{METAMODULE_SDK_DIR})
  set(METAMODULE_SDK_DIR "\$ENV{METAMODULE_SDK_DIR}")
  message("METAMODULE_SDK_DIR set by environment variable \${METAMODULE_SDK_DIR}")
else()
  set(METAMODULE_SDK_DIR "\${CMAKE_CURRENT_LIST_DIR}/../$SDK_DIR")
  message("METAMODULE_SDK_DIR set to default: \${METAMODULE_SDK_DIR}")
endif()

include(\${METAMODULE_SDK_DIR}/plugin.cmake)

project($PLUGIN_NAME VERSION 0.1 DESCRIPTION "MultiSeq for MetaModule" LANGUAGES C CXX ASM)

add_library($PLUGIN_NAME STATIC)

set(SOURCE_DIR \${CMAKE_CURRENT_LIST_DIR}/src)

file(GLOB_RECURSE SOURCE_FILES
  "\${SOURCE_DIR}/*.cpp"
)

target_sources($PLUGIN_NAME PRIVATE \${SOURCE_FILES})

target_include_directories($PLUGIN_NAME PRIVATE \${SOURCE_DIR})

create_plugin(
  SOURCE_LIB      $PLUGIN_NAME
  PLUGIN_NAME     $PLUGIN_NAME
  PLUGIN_JSON     \${CMAKE_CURRENT_LIST_DIR}/plugin.json
  SOURCE_ASSETS   \${CMAKE_CURRENT_LIST_DIR}/assets
  DESTINATION     \${CMAKE_CURRENT_LIST_DIR}/metamodule-plugins
)
EOF

echo "✅ Project setup is ready in: $PLUGIN_DIR"
echo ""
echo "🔧 To build it, run the following commands:"
echo ""
echo "  cd $PLUGIN_DIR"
echo "  # If your cmake version supports --fresh (>=3.25), use:"
echo "  cmake --fresh -B build -G Ninja"
echo "  # Otherwise fallback:"
echo "  # rm -rf build"
echo "  # cmake -B build -G Ninja"
echo ""
echo "  cmake --build build"
echo ""
echo "📁 Your .mmplugin will appear in: $PLUGIN_DIR/metamodule-plugins/"
