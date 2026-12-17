# 平台范围和最小移植方案

当前发布目标为 macOS 13+。arm64 与 x86_64 均为 Mac 架构。仓库没有 Windows 或 Linux 窗口实现。三个系统都可按相同规格准备和校验素材。CI 工作流会在推送后分别运行，实际结果请查看 Actions。

在已安装 Python 3.10+ 的独立虚拟环境中运行

```bash
python -m pip install -r requirements.txt
python scripts/check_assets.py --example
python -m unittest discover -s Tests -p "test_*.py"
```

Windows 终端如遇编码问题，可用 `python -X utf8`。个人素材去掉 --example 即可检查。

| 当前依赖 | 建议保留或替换 |
|---|---|
| Swift Foundation 数据模型、时间轴、行为和分层角度 | 保留。将 AppKit 入口与桌面目标隔离，单独编译可复用模块。 |
| PlatformProtocol.swift 中的 PetHost | 保留移动范围查询、移动、动作通知、到达四个接口。 |
| main.swift、NSPanel、NSView、屏幕坐标与透明点击 | 分平台创建宿主。Windows 可用 Win32 分层窗口、非激活样式和命中测试。Linux 可用 GTK，按桌面环境探测置顶与定位。 |
| NSStatusItem、NSMenu、NSSound、显示刷新、UserDefaults | 用平台托盘和音频、定时器及本地偏好实现。无托盘时保留右键退出。 |
| .lproj、Info.plist、iconutil、codesign、xcrun、zsh | 各平台独立入口和打包脚本，共享素材及校验结果。 |

建议先给 Python 的 pack 函数增加独立导出入口，生成相同的 pack.json 和 PNG。再把 Preferences 移到宿主，提取可单测的 Swift 包。Windows 先验证透明、拖动、双击和不抢焦点，再接入多屏、托盘与声音。Linux 在不允许应用自由定位窗口的环境中可退回用户拖放、窗口内漫游。移植完成前不要把 Python 校验通过视为桌宠已经能运行。
