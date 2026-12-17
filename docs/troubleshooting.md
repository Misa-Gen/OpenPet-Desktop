# 常见问题

| 现象 | 建议 |
|---|---|
| 找不到 swiftc | 在 Mac 运行 `xcode-select --install`，安装后用 `xcrun swiftc --version` 确认版本。 |
| 找不到 Pillow 或 jsonschema | 用 `python3 --version` 检查 Python 版本，在项目根运行 `make setup`。 |
| 文件无执行权限 | 从源码压缩包解压后可用 `zsh build.sh --example`。 |
| 提示缺少 idle | 放入 assets/idle/000.png。确认扩展名没有重复，文件名使用小写。 |
| 图片不透明或全透明 | 请导出带 Alpha 的 PNG，保留可见主体和透明背景。纯色背景不会自动去除。 |
| 尺寸不符 | 检查所有帧的实际像素宽高，匹配 animation.frameWidth 和 frameHeight。 |
| 菜单没有某动作 | 检查模式、对应目录、开关及动作定义。示例缺少 jump 专属帧时仍能弹跳。 |
| 修改配置没有生效 | 退出旧应用，去掉 --example，重新构建。确认打开的是新文件。菜单偏好会单独保存。 |
| GUI 测试失败 | 在已登录的 Mac 图形桌面运行，测试期间不要切换前台应用。 |
| 不确定能否分发 | 本地签名仅供自用。优先分享源码。面向其他电脑发布应用需另行考虑开发者签名、公证和素材许可。 |

提交问题时请使用默认示例复现，移除绝对路径、用户名和个人影像。
