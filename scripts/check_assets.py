#!/usr/bin/env python3
"""Validate and optionally stage a self-contained OpenPet pack. No network."""
import argparse
import json
import math
import os
from pathlib import Path, PurePosixPath
import re
import sys
import wave

try:
    import jsonschema
    from PIL import Image
except ImportError:
    sys.exit("缺少依赖。请运行 python3 -m pip install -r requirements.txt 或 ./build.sh")

ROOT = Path(__file__).resolve().parents[1]
DEMO = ROOT / "examples/default-pet"
CONFIG = ROOT / "config"
IMAGE = re.compile(r"(\d{3})\.(png|gif|webp)\Z")
KNOWN = ("PET_CONFIG_PATH", "PET_ASSETS_DIR", "PET_OUTPUT_DIR", "PET_DEBUG")


class Problem(ValueError):
    pass


def local(root, name):
    parts = PurePosixPath(name)
    if not name or name in (".", "..") or parts.is_absolute() or ".." in parts.parts or "\\" in name or ":" in name:
        raise Problem(f"只允许目录内相对路径，收到 {name!r}")
    path = root
    for part in parts.parts:
        if path.is_dir() and (path / part).exists() and part not in os.listdir(path):
            raise Problem(f"文件名大小写不匹配 {name}")
        path = path / part
        if path.is_symlink():
            raise Problem(f"为保护隐私不读取符号链接 {name}")
    return path


def load(path, schema):
    def unique(pairs):
        data = {}
        for k, v in pairs:
            if k in data:
                raise Problem(f"键名 {k} 重复")
            data[k] = v
        return data
    if not path.is_file():
        raise Problem(f"没有找到配置 {path.name}")
    raw = path.read_text(encoding="utf-8")
    if re.search(r"(?i)(?:/(?:Users|home)/|[a-z]:\\\\|sk-[a-z0-9_-]{24,}|gh[pousr]_\w{20,})", raw):
        raise Problem("配置中疑似含私人路径或密钥，请改成相对路径并删除密钥")
    data = json.loads(raw, object_pairs_hook=unique, parse_constant=lambda x: None)
    spec = json.loads((CONFIG / schema).read_text(encoding="utf-8"))
    validator = jsonschema.Draft202012Validator(spec)
    errors = []
    for e in validator.iter_errors(data):
        hint = {"type":"类型不对", "required":"缺少必填字段", "additionalProperties":"未知字段",
                "minimum":"数值过小", "maximum":"数值过大", "enum":"选项无效",
                "pattern":"格式不符"}.get(e.validator, "请检查格式或范围")
        errors.append(f"{e.json_path} {hint} ({e.message[:140]})")
    if errors:
        raise Problem("\n".join(errors[:12]))
    return data


def settings():
    env = {}
    path = ROOT / ".env"
    if path.is_file():
        for line in path.read_text(encoding="utf-8").splitlines():
            if not line.strip() or line.strip().startswith("#"):
                continue
            k, sep, v = line.partition("=")
            if k.strip() not in KNOWN or not sep:
                raise Problem(".env 只支持 .env.example 中的 KEY=value")
            env[k.strip()] = v.strip()
    env.update({k: os.environ[k] for k in KNOWN if k in os.environ})
    return env


def selection(example=False):
    env = settings()
    personal = local(ROOT, env.get("PET_CONFIG_PATH", "config/pet_config.json"))
    if example:
        return DEMO / "pet_config.json", DEMO / "assets"
    if "PET_CONFIG_PATH" in env or personal.exists():
        return personal, local(ROOT, env.get("PET_ASSETS_DIR", "assets"))
    if "PET_ASSETS_DIR" in env or any(f.is_file() and f.name not in (".gitkeep","README.md",".DS_Store")
                                     for f in (ROOT / "assets").rglob("*")):
        raise Problem("检测到私人素材，请先运行 python3 scripts/init_pet.py 生成配置")
    return DEMO / "pet_config.json", DEMO / "assets"


def asset(root, name):
    if not name.startswith("assets/"):
        raise Problem(f"{name} 应以 assets/ 开头")
    return local(root, name[7:])


def references(data):
    actions = data["actions"]
    personality = data["personality"]
    if personality["active"] not in personality["profiles"]:
        raise Problem("personality.active 找不到对应性格")
    if not actions["idle"]["required"]:
        raise Problem("idle.required 必须为 true")
    if data["actions"]["idle"]["next"] != "idle":
        raise Problem("idle.next 必须指向 idle")
    if data["animation"]["mode"] == "static" and any(a["required"] for k,a in actions.items() if k != "idle"):
        raise Problem("单图模式只允许 idle 为必填动作")
    if not data["application"]["name"].strip() or not data["pet"]["name"].strip():
        raise Problem("名称不能为空")
    refs = set(data["sleep"]["wakeSequence"])
    refs.update(data["interaction"][key] for key in ("doubleClick","drag","hover"))
    refs.update(data["audio"]["sounds"])
    refs.update(data["dialogue"]["messages"])
    ranges = [data["sleep"]["durationSeconds"]]
    for profile in personality["profiles"].values():
        refs.update(profile["actionWeights"])
        ranges.extend([profile["actionIntervalSeconds"], profile["walkIntervalSeconds"]])
    if any(lo > hi for lo, hi in ranges):
        raise Problem("时间范围必须是 [最小秒数, 最大秒数]")
    for name, clip in actions.items():
        refs.add(clip["next"])
        current, seen = name, set()
        while current != "idle" and current in actions:
            if current in seen:
                raise Problem(f"动作 {current} 的 next 形成循环，请使用 loop 并以 idle 结尾")
            seen.add(current)
            current = actions[current]["next"]
    if refs - actions.keys():
        raise Problem("动作引用不存在 " + ", ".join(sorted(refs-actions.keys())))


def images(folder):
    if not folder.exists():
        return []
    if not folder.is_dir():
        raise Problem(f"{folder.name} 应为文件夹")
    files = sorted(p for p in folder.iterdir() if not p.name.startswith("."))
    for n, path in enumerate(files):
        match = IMAGE.fullmatch(path.name)
        if path.is_symlink() or not path.is_file() or not match:
            raise Problem(f"{path.name} 文件不合规，请用 000.png、001.png 或单个 000.gif / 000.webp")
        if int(match[1]) != n:
            raise Problem(f"缺少第 {n:03d} 帧，请从 000 开始连续编号")
    return files


def clean(im):
    result = im.convert("RGBA")
    result.info.clear()
    return result


def transparent(im):
    low, high = im.getchannel("A").getextrema()
    if high == 0:
        raise Problem("整张图都是透明的")
    if low == 255:
        raise Problem("没有透明背景，请抠图后导出带透明通道的图片")


def pack(config, root, stage=None):
    data = load(config,"pet_config.schema.json")
    references(data)
    animation = data["animation"]
    size = (animation["frameWidth"],animation["frameHeight"])
    clips, issues, missing = {}, [], []
    memory = 0
    icon_source = None
    for name, clip in data["actions"].items():
        try:
            folder = asset(root,clip["directory"])
            if animation["mode"] == "static" and name != "idle":
                continue
            files = images(folder)
            if not files:
                if clip["required"]:
                    raise Problem(f"缺少必填动作，放入 {clip['directory']}/000.png")
                missing.append(name)
                continue
            frames = []
            for path in files:
                with Image.open(path) as im:
                    if im.format != {"png":"PNG","gif":"GIF","webp":"WEBP"}[path.suffix[1:]]:
                        raise Problem(f"{path.name} 后缀与实际图片格式不符")
                    if im.size != size:
                        raise Problem(f"{path.name} 尺寸 {im.width}×{im.height}，应为 {size[0]}×{size[1]}")
                    if im.n_frames > 1 and len(files) > 1:
                        raise Problem("动画文件请单独使用，或先拆成逐帧图片")
                    for j in range(1 if animation["mode"] == "static" else im.n_frames):
                        memory += math.prod(size)*4
                        if memory > 512*1024*1024 or len(frames) >= 1000:
                            raise Problem("解码后超过 512 MiB 或单动作超过 1000 帧，请缩小素材")
                        im.seek(j)
                        image = clean(im)
                        transparent(image)
                        if name == "idle" and not frames:
                            icon_source = image
                        fps = clip.get("fps",animation["defaultFPS"])
                        seconds = 1/fps
                        if "fps" not in clip and im.n_frames > 1 and im.info.get("duration",0)>0:
                            seconds = im.info["duration"]/1000
                        rel = f"frames/{name}/{len(frames):03d}.png"
                        frames.append({"file":rel, "seconds":seconds})
                        if stage:
                            (stage / rel).parent.mkdir(parents=True,exist_ok=True)
                            image.save(stage / rel)
            if animation["mode"] != "static" or name == "idle":
                clips[name] = frames[:1] if animation["mode"] == "static" else frames
        except (OSError,ValueError,EOFError,SyntaxError) as e:
            issues.append(f"{name} · {clip['directory']} · {e}")
    if issues:
        raise Problem("\n".join(issues))
    icon = asset(root,data["application"]["icon"])
    if icon.exists():
        with Image.open(icon) as im:
            if im.format != "PNG" or im.width != im.height or im.width > 4096:
                raise Problem("图标需要方形 PNG，推荐 1024×1024")
            icon_source = clean(im)
            if icon_source.getbbox() is None:
                raise Problem("图标不可全透明")
    if stage:
        icon_source.save(stage / "icon.png")
    rig = None
    rigpath = local(config.parent, animation["rigConfig"])
    if animation["mode"] == "rig":
        rig = load(rigpath,"rig.schema.json")
        if "walk" not in data["actions"]:
            raise Problem("rig 模式需要 walk 动作定义")
        for layer in rig["layers"]:
            if any(v>limit for v,limit in zip(layer["pivot"],size)):
                raise Problem("骨骼旋转中心超出画布")
            path = asset(root, layer["file"])
            memory += math.prod(size)*4
            if memory > 512*1024*1024:
                raise Problem("分层和动画素材合计超过内存限制，请缩小图片")
            with Image.open(path) as im:
                if im.size != size or im.format != "PNG":
                    raise Problem(f"{path.name} 需要与画布同尺寸的 PNG")
                image = clean(im)
                transparent(image)
                if stage:
                    (stage/layer["file"]).parent.mkdir(parents=True,exist_ok=True)
                    image.save(stage/layer["file"])
    for name, filename in data["audio"]["sounds"].items():
        path = asset(root,filename)
        if not data["audio"]["enabled"]:
            continue
        if path.suffix != ".wav" or not path.is_file():
            raise Problem(f"找不到音效 {filename}，请放入 PCM WAV 或关闭 audio.enabled")
        with wave.open(str(path),"rb") as source:
            if source.getnframes() == 0:
                raise Problem(f"空音频 {name}")
            if stage:
                (stage/filename).parent.mkdir(parents=True,exist_ok=True)
                with wave.open(str(stage/filename),"wb") as out:
                    out.setparams(source.getparams())
                    out.writeframes(source.readframes(source.getnframes()))
    if stage:
        (stage / "pack.json").write_text(json.dumps(dict(config=data,clips=clips,rig=rig),
                                                   ensure_ascii=False,allow_nan=False),encoding="utf-8")
    if missing:
        print("可选素材缺失，已跳过或使用回退动作：" + ", ".join(missing))
    print(f"✓ {data['pet']['name']} · {len(clips)} 个动作 · {sum(map(len,clips.values()))} 帧 · {size[0]}×{size[1]}")
    return data


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("--example",action="store_true")
    args = cli.parse_args()
    config, root = selection(args.example)
    print("检查", config.relative_to(ROOT))
    pack(config,root)


if __name__ == "__main__":
    try:
        main()
    except (OSError,ValueError,EOFError,SyntaxError,wave.Error,Image.DecompressionBombError) as e:
        sys.exit(f"❌ 配置或资源错误\n{e}")
