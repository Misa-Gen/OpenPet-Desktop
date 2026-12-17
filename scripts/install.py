"""Install an OpenPet bundle without merging stale assets or replacing unrelated apps."""
from pathlib import Path
import sys
import plistlib

stage = Path(sys.argv[1])
target = Path((stage/"target").read_text(encoding="utf-8"))
backup = stage / "previous"
if target.is_symlink():
    sys.exit("输出位置是符号链接，请更换应用名称或输出目录")
if target.exists():
    info = target/"Contents/Info.plist"
    if not info.is_file() or plistlib.loads(info.read_bytes()).get("CFBundleExecutable") != "OpenPet":
        sys.exit("输出位置有同名的其他应用，已停止。请修改 application.name")
    target.rename(backup)
try:
    (stage/"Wrapped").rename(target)
except OSError:
    if backup.exists() and not target.exists():
        backup.rename(target)
    raise
print("✓ 已生成",target)
