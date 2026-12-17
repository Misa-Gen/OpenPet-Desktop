#!/usr/bin/env python3
"""Import one row of a regular sprite sheet, without modifying the input."""
import argparse
from pathlib import Path
from PIL import Image
from check_assets import ROOT, local, clean, transparent, Problem

def split(source, folder, width, height, row, count):
    with Image.open(source) as image:
        if min(width,height,count) <= 0 or row < 0 or count>1000 or image.width<width*count or image.height<(row+1)*height:
            raise Problem("请检查帧宽、帧高、行号和帧数，裁切范围超出图集")
        targets = [folder/f"{i:03d}.png" for i in range(count)]
        if any(t.exists() or t.is_symlink() for t in targets):
            raise Problem("输出目录存在同名图片，不会覆盖")
        tiles = []
        for i in range(count):
            tile = clean(image.crop((i*width,row*height,(i+1)*width,(row+1)*height)))
            transparent(tile)
            tiles.append(tile)
        folder.mkdir(parents=True,exist_ok=True)
        for tile,target in zip(tiles,targets):
            with target.open("xb") as fp:
                tile.save(fp,format="PNG")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("sheet")
    parser.add_argument("action")
    for key in ["width","height","count","row"]:
        parser.add_argument("--"+key,type=int,required=True)
    args = parser.parse_args()
    try:
        split(local(ROOT,args.sheet),local(ROOT/"assets",args.action),
              args.width,args.height,args.row,args.count)
        print("✓ 图片已写入 assets 下的动作目录")
    except (ValueError,OSError) as e:
        parser.error(str(e))
