"""Only the validated, re-encoded assets are bundled."""
import json
import plistlib
import sys
import wave
from pathlib import Path
from check_assets import ROOT, local, settings, selection, pack, Problem

def prepare():
    stage = Path(sys.argv[1])
    resources = stage / "Wrapped/Contents/Resources"
    env = settings()
    config, root = selection("--example" in sys.argv)
    data = pack(config,root,resources)
    app = data["application"]
    out = env.get("PET_OUTPUT_DIR","dist")
    output = local(ROOT,out)
    if output.parts[len(ROOT.parts)] in (".git","Sources","scripts","assets","examples","config","Resources","Tests",".venv"):
        raise Problem("请选择独立的构建输出目录，如 dist")
    if "\n" in out or "\r" in out:
        raise Problem("输出路径不允许换行")
    output.mkdir(parents=True,exist_ok=True)
    plist = plistlib.loads((ROOT/"Resources/Info.plist.template").read_bytes())
    identifier = app["bundleIdentifier"] + (".tests" if "--test" in sys.argv else "")
    plist.update(CFBundleDisplayName=app["name"],CFBundleName=app["name"],
                 CFBundleShortVersionString=app["version"],CFBundleIdentifier=identifier)
    (resources.parent/"Info.plist").write_bytes(plistlib.dumps(plist))
    (stage/"target").write_text(str(output/(app["name"]+".app")),encoding="utf-8")
    if env.get("PET_DEBUG") == "true":
        print("资源根目录",root.relative_to(ROOT),"· 应用 ID",identifier)

if __name__ == "__main__":
    try:
        prepare()
    except (OSError,ValueError,EOFError,SyntaxError,wave.Error) as e:
        sys.exit(f"❌ 构建前检查失败\n{e}")
