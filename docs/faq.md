# 常见问题与二次创作

## 怎么抠透明背景？

用支持图层的图片编辑器选中宠物，添加图层蒙版并修整毛发边缘。隐藏底层，在棋盘格上检查边缘，再导出带 Alpha 通道的 PNG。JPEG 无法保留透明区域。将首帧保存为 `assets/idle/000.png`。逐帧素材应保持相同画布尺寸，并让脚底与身体参考点对齐。运行 `make check` 校验。

## Mac 提示无法验证开发者或应用怎么办？

发布包使用临时签名，尚未通过 Apple 公证。先确认 ZIP 来自本仓库的 Release。首次尝试打开后，如果 macOS 仅提示无法验证开发者或公证状态，可在「系统设置 → 隐私与安全性」查看是否有「仍要打开」。仅在确认来源可信后为这一个应用放行。如果系统提示应用已损坏或检测到恶意软件，请停止运行。正常使用无需授予辅助功能、屏幕录制或完全磁盘访问权限。[Apple 官方说明](https://support.apple.com/en-us/102445)

## 怎样打包独立 App 或 exe？

在 macOS 项目根目录运行以下命令。第一行打包示例，第二行按本地配置构建自己的桌宠。

```sh
ARCH=universal ./build.sh --example
ARCH=universal ./build.sh
```

成品在 `dist/`。打包时可用 `ditto -c -k --norsrc --keepParent dist/OpenPet.app OpenPet.zip`，个人版请替换为实际文件名。目前 AppKit 版无 Windows exe 构建命令。需要先实现 Windows 宿主，再用该宿主的工具链打包。[跨平台说明](cross-platform.md)

## 致谢与二次创作

感谢 OpenPet Desktop 的代码、文档、测试和示例画稿贡献者。推荐用 MIT 发布工具代码，允许修改和再分发。分发本项目代码或其实质部分时，请随附原有版权声明和 [MIT 许可](../LICENSE)。新项目可从 [带占位符的 MIT 模板](../LICENSE.template) 开始，填写年份和权利人。示例「杏仁」的图片使用 [CC0](../examples/default-pet/LICENSE)。自制素材请使用你拥有权利或已获授权的作品，并遵守其署名与再分发条款。发布修改版时建议注明上游项目和改动，避免让读者误以为是官方版本。
