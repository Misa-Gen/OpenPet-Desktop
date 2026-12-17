# 把图片做成动作

[素材表](../assets/README.md)列出了全部预设动作的目录、命名、比例、透明要求和建议帧数。先用待机首帧做基准，再准备其他动作。保持脚底高度和身体中心稳定，避免每张图单独裁边。

## 从图集导入

将规则网格图集放在本地 `assets/source.png`。例如每格宽 192、高 208，第二行前八格为步行帧，可运行

```bash
.venv/bin/python scripts/split_sheet.py assets/source.png walk --width 192 --height 208 --row 1 --count 8
make check
```

行号从 0 开始，每行从最左边拆分。目标为 assets/walk/000.png 到 007.png。脚本不修改原图，遇到同名图片会停止。带边距、间隙或不规则布局的图集需要先整理。

## 添加自定义动作

在配置的 actions 中复制一个普通动作定义，把键改为 sniff，指定 directory 为 assets/interact/sniff，设定 title、fps、loop、mirrorLeft 和 next。next 设为 idle 即可回到待机。放好连续帧后，选择 frames 模式并重新构建。要让它偶尔主动发生，在相应性格的 actionWeights 中给 sniff 一个正权重。

校验通过代表文件结构和图像符合配置。步态、动作衔接、透明边缘和图像授权仍需要人工检查。
