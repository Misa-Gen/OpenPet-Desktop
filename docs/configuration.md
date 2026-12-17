# 调整自己的配置

用向导生成 `config/pet_config.json` 或者复制 [示例](../config/pet_config.example.json)。保存为 UTF-8，不写行内注释。完整字段含义见[配置字典](../config/README.md)，取值限制见 [JSON Schema](../config/pet_config.schema.json)。

## 从常见需求入手

| 需求 | 操作 |
|---|---|
| 改名 | 修改 pet.name 和 application.name。后者决定应用文件名。换宠物时使用独立的 pet.id 和 application.bundleIdentifier。 |
| 在桌面上看起来更小 | 将 window.scale 调为 0.8。frameWidth 和 frameHeight 仍应填素材像素。 |
| 只在需要时动 | 把 automatic 设为 false。菜单里也能切换自动活动和互动。 |
| 更常散步 | 缩短当前性格的 walkIntervalSeconds，例如 [35, 55]。需要 walk 资源或分层。 |
| 睡醒后伸展 | 把 sleep.wakeSequence 改为 ["yawn", "stretch", "walk"]。缺少可选素材的步骤会跳过。 |
| 让它说话 | 启用 dialogue.enabled，在 dialogue.messages 中设置 "happy": ["你好！", "一起玩吗？"]，再从菜单触发 happy。 |
| 加入叫声 | 启用 audio.enabled，按 audio.sounds 中的文件路径添加 PCM WAV。删除没有准备的声音映射。 |
| 说英语 | 将 pet.language 改为 en，自定义英文动作名称、性格名称和台词。 |

菜单选择会保存在本机，优先于相同 ID 的启动默认值。修改文件后要重新运行 `make check` 和 `./build.sh`。

## 配置及素材选择

- `--example` 明确选择仓库内置示例。正常构建优先读取个人配置。没有配置也没有个人素材时才自动用示例。
- 复制 `.env.example` 为 `.env` 可以覆盖目录。系统环境变量优先。路径从项目根开始，用正斜线，不写引号。无需任何 API Key。
- PET_CONFIG_PATH 指向配置，PET_ASSETS_DIR 指向对应素材根，PET_OUTPUT_DIR 指定输出目录，PET_DEBUG=true 打印构建信息。配置中路径仍用 assets/ 开头。rigConfig 相对配置文件所在目录。
- 若改到自定义目录，请先更新 .gitignore。默认私人配置、assets 里的图片和 dist 已被忽略。
