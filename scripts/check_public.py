#!/usr/bin/env python3
"""Review the Git index, including staged blobs, not just the working tree."""
from pathlib import Path
import re
import subprocess
import sys
from PIL import Image
from io import BytesIO

ROOT = Path(__file__).resolve().parents[1]

def git(*args):
    return subprocess.check_output(["git", *args],cwd=ROOT)

def main():
    if Path(git("rev-parse","--show-toplevel").decode().strip()).resolve() != ROOT:
        sys.exit("请只把模板目录初始化为仓库")
    rows = git("ls-files","-s","-z").split(b"\0")
    invalid = set()
    token = re.compile(rb"(?:/(?:Users|home)/[^/\s]+/|[A-Za-z]:\\Users\\|sk-[a-zA-Z0-9_-]{24,}|gh[pousr]_\w{25,}|AKIA[A-Z0-9]{16}|-----BEGIN (?:RSA |EC )?PRIVATE KEY-----)")
    count = 0
    proc = subprocess.Popen(["git","cat-file","--batch"],cwd=ROOT,stdin=subprocess.PIPE,stdout=subprocess.PIPE)
    for row in rows:
        if not row:
            continue
        count += 1
        meta, path = row.split(b"\t",1)
        mode, oid, stage = meta.split()
        name = path.decode("utf-8")
        f = Path(name)
        if mode not in (b"100644",b"100755") or stage!=b"0":
            invalid.add(name)
            continue
        if (f.parts[0] in {".build","dist",".venv"} or (f.name.startswith(".env") and name!=".env.example")
            or f.name == ".DS_Store" or any(p.endswith(".app") for p in f.parts)
            or (f.parts[0]=="assets" and name!="assets/README.md" and f.name!=".gitkeep")
            or (f.parts[0]=="config" and not name.endswith((".schema.json",".example.json","README.md")))):
            invalid.add(name)
        proc.stdin.write(oid+b"\n")
        proc.stdin.flush()
        size = int(proc.stdout.readline().split()[2])
        raw = proc.stdout.read(size)
        proc.stdout.read(1)
        if f.suffix == ".png" and name.startswith("examples/default-pet/assets/"):
            with Image.open(BytesIO(raw)) as im:
                if im.getexif() or any(k in im.info for k in ("Author","Comment","Description")):
                    invalid.add(name)
        elif b"\0" in raw or token.search(raw) or (f.name==".gitkeep" and raw):
            invalid.add(name)
    proc.stdin.close()
    proc.wait()
    if not count or invalid:
        sys.exit("请复查暂存文件或先执行 git add\n"+"\n".join(sorted(invalid)))
    print(f"✓ 已检查 Git 索引中的 {count} 个文件。请另行确认示例授权和历史提交。")

if __name__ == "__main__":
    main()
