#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
if [[ "$(uname -s)" != Darwin ]]; then
  echo "构建 .app 需要 macOS 13+ 和 Xcode Command Line Tools。" >&2
  exit 1
fi
command -v python3 >/dev/null || { echo '请安装 Python 3.10+'; exit 1; }
xcrun -f swiftc >/dev/null || { echo '请运行 xcode-select --install'; exit 1; }
[[ -x .venv/bin/python ]] || python3 -m venv .venv
py=.venv/bin/python
if ! "$py" -c 'from PIL import Image; import jsonschema' 2>/dev/null; then
  "$py" -m pip install --disable-pip-version-check -r requirements.txt
fi
mkdir -p .build/modules
stage=$(mktemp -d "$PWD/.build/job.XXXXXXXX")
bundle="$stage/Wrapped"
contents="$bundle/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources" "$stage/OpenPet.iconset"
args=()
compileFlags=(-O)
testmode=0
for flag in "$@"; do
  case "$flag" in
    --example) args+=("$flag") ;;
    --test) args+=("$flag"); testmode=1; compileFlags=(-D TESTING Tests/*.swift) ;;
    *) echo '用法 ./build.sh [--example] [--test]' >&2; exit 1 ;;
  esac
done
"$py" scripts/prepare.py "$stage" "${args[@]}"
cp -R Resources/*.lproj "$contents/Resources/"
flags=(-swift-version 5 -module-cache-path "$PWD/.build/modules")
arch="${ARCH:-$(uname -m)}"
case "$arch" in
  universal) targets=(arm64 x86_64) ;;
  arm64|x86_64) targets=("$arch") ;;
  *) echo "ARCH 仅允许 arm64、x86_64 或 universal"; exit 1 ;;
esac
bins=()
for cpu in "${targets[@]}"; do
  xcrun swiftc "${flags[@]}" -target "${cpu}-apple-macosx13.0" "${compileFlags[@]}" Sources/**/*.swift -o "$stage/$cpu"
  bins+=("$stage/$cpu")
done
if (( ${#bins} == 1 )); then
  mv "$bins[1]" "$contents/MacOS/OpenPet"
else
  xcrun lipo -create "${bins[@]}" -output "$contents/MacOS/OpenPet"
fi
xcrun swift -module-cache-path "$PWD/.build/modules" scripts/build_icon.swift "$stage"
mv "$contents/Resources/icon.png" "$stage/icon.png"
iconutil -c icns "$stage/OpenPet.iconset" -o "$contents/Resources/OpenPet.icns"
codesign --force --sign - --timestamp=none "$bundle"
codesign --verify --strict "$bundle"
if (( testmode )); then
  mv "$bundle" "$stage/Test.app"
  "$stage/Test.app/Contents/MacOS/OpenPet"
else
  "$py" scripts/install.py "$stage"
fi
