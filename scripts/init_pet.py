#!/usr/bin/env python3
"""Create local settings. Never overwrite an existing pet."""
from pathlib import Path
import json
import uuid

root = Path(__file__).resolve().parents[1]
dest = root / "config/pet_config.json"
if dest.exists():
    raise SystemExit("已有个人配置，未覆盖。请编辑 config/pet_config.json")
cfg = json.loads((root/"config/pet_config.example.json").read_text(encoding="utf-8"))
name = input("宠物名字 [My Pet] ").strip() or "My Pet"
species = input("物种 [cat] ").strip() or "cat"
mode = {"1":"static","2":"frames","3":"rig"}.get(input("1 单图 / 2 逐帧 / 3 四足分层 [2] ").strip(),"frames")
profiles = list(cfg["personality"]["profiles"])
for i,k in enumerate(profiles,1):
    print(i,cfg["personality"]["profiles"][k]["title"])
profile = input("选择性格 [1] ").strip()
pid = "pet-"+uuid.uuid4().hex[:12]
cfg["pet"].update(id=pid, name=name, species=species)
cfg["application"].update(name=name,bundleIdentifier="org.openpet."+pid)
cfg["animation"]["mode"] = mode
if profile in [str(i) for i in range(1,len(profiles)+1)]:
    cfg["personality"]["active"] = profiles[int(profile)-1]
for a in cfg["actions"].values():
    (root/a["directory"]).mkdir(parents=True,exist_ok=True)
pic = root/"assets/idle/000.png"
if pic.exists():
    try:
        from PIL import Image
        with Image.open(pic) as image:
            cfg["animation"].update(frameWidth=image.width,frameHeight=image.height)
    except ImportError:
        print("未安装 Pillow，请检查配置中的画布尺寸。")
if mode == "rig":
    rig = root/"config/rig.json"
    if not rig.exists():
        rig.write_bytes((root/"config/rig.example.json").read_bytes())
    print("请按你的素材调整 config/rig.json 和 assets/rig/ 图层。")
with dest.open("x",encoding="utf-8") as fp:
    json.dump(cfg,fp,ensure_ascii=False,indent=2)
    fp.write("\n")
print("已生成 config/pet_config.json。放入 assets/idle/000.png 后运行 ./build.sh")
