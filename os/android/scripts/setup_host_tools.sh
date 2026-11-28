#!/bin/bash
# Host shader tools required by the Android native build.
set -euo pipefail
. "$(dirname "$0")/env.sh"
DEST="$REPO/out/host-tools"
mkdir -p "$DEST"
cd "$DEST"

if [ "$_host" = windows-x86_64 ]; then
  DXC_URL="https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.9.2609/dxc_2026_09_29.zip"
  GLSLANG_URL="https://github.com/KhronosGroup/glslang/releases/download/16.6.0/glslang-16.6.0-windows-x86_64-release.zip"
  if [ ! -x dxc/bin/x64/dxc.exe ]; then
    curl -fsSL -o dxc.zip "$DXC_URL"
    powershell -NoProfile -Command "Expand-Archive -Force dxc.zip dxc"
  fi
  if [ ! -x glslang/bin/glslangValidator.exe ]; then
    curl -fsSL -o glslang.zip "$GLSLANG_URL"
    unzip -q -o glslang.zip -d glslang
    cp glslang/bin/glslang.exe glslang/bin/glslangValidator.exe
  fi
  dxc/bin/x64/dxc.exe --version
  glslang/bin/glslangValidator.exe --version | head -1
elif [ "$_host" = linux-x86_64 ]; then
  DXC_URL="https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.9.2609/linux_dxc_2026_09_28.x86_64.tar.gz"
  GLSLANG_URL="https://github.com/KhronosGroup/glslang/releases/download/16.6.0/glslang-16.6.0-linux-x86_64-release.tar.gz"
  if [ ! -x dxc/bin/dxc ]; then
    curl -fsSL -o dxc-linux.tar.gz "$DXC_URL"
    mkdir -p dxc
    tar -xzf dxc-linux.tar.gz -C dxc
  fi
  if [ ! -x glslang/bin/glslangValidator ]; then
    curl -fsSL -o glslang-linux.tar.gz "$GLSLANG_URL"
    mkdir -p glslang
    tar -xzf glslang-linux.tar.gz -C glslang
  fi
  export LD_LIBRARY_PATH="$DEST/dxc/lib:${LD_LIBRARY_PATH:-}"
  dxc/bin/dxc --version
  glslang/bin/glslangValidator --version | head -1
else
  echo "Unsupported host for Android shader tools: $_host" >&2
  exit 1
fi
