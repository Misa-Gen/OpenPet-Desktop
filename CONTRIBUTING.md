# 参与开发

请用默认示例复现问题。说明 macOS、芯片、Swift、Python 版本和预期行为。不要附私人素材或带有用户名的日志。

1. 在独立分支修改。配置字段同步修改示例、Schema、Swift 数据模型和配置字典。
2. 先运行 `make setup`。执行 `make check`，再在已登录的 Mac 上执行 `make test`。其他平台见[移植说明](docs/cross-platform.md)。
3. 将要提交的文件加入暂存区，执行 `make audit` 和 `git diff --cached --check`。
4. 提交时说明变动及验证环境。示例画稿需有清晰、兼容的授权与来源。

代码使用 MIT，默认示例素材使用 CC0。
