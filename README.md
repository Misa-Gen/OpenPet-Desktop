<p align="center"><img src="examples/default-pet/assets/interact/wave/007.png" width="150" alt="橘白小猫杏仁挥爪"></p>

# OpenPet Desktop

[English](README.en.md) · [快速开始](docs/getting-started.md) · [素材规格](assets/README.md) · [配置字典](config/README.md) · [发布到 GitHub](docs/github.md)

用一张透明图片做自己的 Mac 桌宠。双击让它跳一下，拖动改变位置，右键选择动作，菜单栏控制自动活动与五种性格。程序用 Swift 和 AppKit 编写，默认离线运行。

| 待机 | 散步 | 午睡 | 摸摸 |
|:---:|:---:|:---:|:---:|
| ![待机](examples/default-pet/assets/idle/000.png) | ![走路](examples/default-pet/assets/walk/003.png) | ![睡觉](examples/default-pet/assets/sleep/000.png) | ![互动](examples/default-pet/assets/interact/petting/006.png) |

## 一分钟体验

需要 macOS 13 或更新系统、支持 Swift 5.9 或更新版本的 Xcode 命令行工具，以及 Python 3.10+。在克隆后的项目根目录运行

```bash
./build.sh --example
open dist/OpenPet.app
```

首次构建会在本地创建 `.venv`，从 Python 包索引安装 Pillow 和 jsonschema。也可以先运行 `make setup`。首个示例是橘白猫杏仁，代码生成的原始画稿位于 [scripts/draw_example.swift](scripts/draw_example.swift)。

## 换成自己的宠物

1. 将抠好背景的图片放入 `assets/idle/000.png`。所有动作共用相同画布。
2. 运行 `.venv/bin/python scripts/init_pet.py`，输入名字、物种和性格。只有一张图选 1，有连续帧选 2。向导会读取首帧尺寸。
3. 运行 `.venv/bin/python scripts/check_assets.py` 查看校验结果。
4. 运行 `./build.sh`。双击 `dist/` 下生成的应用。更新素材时请先退出旧实例，再重新构建。

个人配置在 `config/pet_config.json`。也可以手动复制 [示例配置](config/pet_config.example.json) 并修改。当前配置只在构建时读取，应用运行不再依赖项目目录。

## 支持范围

- 单图有呼吸和双击弹跳。散步、睡觉、洗脸等需要相应素材。缺少可选动作时会自动跳过。
- 支持连续 PNG、WebP、单文件 GIF 和动画 WebP。可导入规则图集。分层模式支持独立四足摆动，需手工标定图层。
- 漫游会保留新位置，睡醒动作可以串联。自动活动和鼠标互动可分别关闭。声音和台词默认关闭。
- 当前 GUI 支持 macOS。可用 `ARCH=universal ./build.sh` 构建 Intel 与 Apple Silicon 双架构应用。[移植说明](docs/cross-platform.md) 列出了 Windows 和 Linux 的后续工作。

## 开发与分享

`make check` 校验素材。登录 Mac 桌面后运行 `make test` 测试。提交前使用 `make audit` 检查 Git 索引。请只分享干净的仓库或 Git 导出的源码包，个人目录和生成的 App 可能包含私人数据。

[架构](docs/architecture.md) · [动画](docs/animation-guide.md) · [常见问题](docs/troubleshooting.md) · [隐私](PRIVACY.md) · [贡献](CONTRIBUTING.md)

代码采用 [MIT](LICENSE)。示例图片采用 [CC0](examples/default-pet/LICENSE)。用户自行添加的素材保留其原有权利。

[安装 FAQ、打包与二次创作](docs/faq.md)
