# 配置字典

复制 `pet_config.example.json` 为 `pet_config.json` 后修改。JSON 中不写注释。编辑器可通过文件顶部的 `$schema` 读取每个字段的说明。检查脚本固定读取仓库内的 Schema，不会从网络加载用户指定的 Schema。

除 `$schema`、每个动作的 `fps` 和 `durationSecondsOverride` 外，模板中列出的各节字段请保留。动作和性格可按 ID 增减。相对权重无需相加为 100，概率必须为 0 到 1。时间范围使用包含两端的数组。带星号的路径表示任意动作或性格 ID。

| 字段 | 含义 |
|---|---|
| `$schema` | 编辑器加载的本地字段说明文件。 |
| `schemaVersion` | 配置格式版本。当前固定 1。 |
| `pet` | 身份和界面语言 |
| `pet.id` | 宠物唯一标识，独立保存偏好。用小写英文、数字、下划线或连字符。 |
| `pet.name` | 显示名称。application.name 同时用于生成 app 文件名。 |
| `pet.species` | 物种标签，仅展示，不会强制使用特定骨骼。 |
| `pet.breed` | 品种标签，可以留空。 |
| `pet.description` | 可选介绍，显示在菜单栏提示中。 |
| `pet.language` | 界面语言，zh-Hans 或 en。 |
| `application` | 应用打包信息 |
| `application.name` | 显示名称。application.name 同时用于生成 app 文件名。 |
| `application.version` | 三段式应用版本号 |
| `application.bundleIdentifier` | 独立应用标识，建议使用自有域名倒序。 |
| `application.icon` | 方形 PNG 相对路径，缺省用待机帧。 |
| `window` | 窗口设置，尺寸使用 macOS 逻辑点。 |
| `window.width` | 基础宽度，点。 |
| `window.height` | 基础高度，点。 |
| `window.scale` | 窗口和画布的整体缩放倍数。 |
| `window.alwaysOnTop` | 保持在普通窗口之上。 |
| `window.transparent` | 使用透明背景。 |
| `window.avoidKeyboardFocus` | 阻止窗口成为键盘输入目标。 |
| `window.rememberPosition` | 记住最后一次停留位置。 |
| `animation` | 画布与时序 |
| `animation.mode` | static 只用首帧，frames 逐帧，rig 使用四足分层步态。 |
| `animation.renderFPS` | 每秒目标绘制次数。 |
| `animation.defaultFPS` | 没有逐帧时长时的默认播放帧率。 |
| `animation.transitionDurationMs` | 切换动作的淡入淡出时间，毫秒。 |
| `animation.frameWidth` | 单帧像素宽度。 |
| `animation.frameHeight` | 单帧像素高度。 |
| `animation.anchor` | 缩放和呼吸时保持静止的锚点。 |
| `animation.anchor.x` | 从左到右 0 至 1。 |
| `animation.anchor.y` | 从上到下 0 至 1，通常取脚底。 |
| `animation.breathingDepth` | 呼吸时高度增加的最大比例。 |
| `animation.jumpHeight` | 跳跃高度，逻辑点，受窗口顶部空间限制。 |
| `animation.jumpSeconds` | 没有专属跳跃帧和时长覆盖时的弹跳秒数。 |
| `animation.rigConfig` | 相对配置目录的分层文件路径，只在 rig 模式读取。 |
| `automatic` | 首次启动自动活动开关。 |
| `personality` | 性格及行为调度 |
| `personality.active` | 默认性格 ID。 |
| `personality.profiles` | 可扩展性格字典，至少一个。 |
| `personality.profiles.*.title` | 菜单显示文字。 |
| `personality.profiles.*.autonomous` | 允许自主行为、靠近时观察及追扑。关闭后仍可手动点选。 |
| `personality.profiles.*.actionIntervalSeconds` | 随机动作的最短和最长间隔，秒。 |
| `personality.profiles.*.walkIntervalSeconds` | 自主散步间隔范围，秒。 |
| `personality.profiles.*.sleepAfterSeconds` | 清醒多久后去睡觉，秒，0 禁用自主睡觉。 |
| `personality.profiles.*.pounceCooldownSeconds` | 两次追扑间隔，秒，0 关闭追扑。 |
| `personality.profiles.*.actionWeights` | 动作 ID 到相对权重。0 不参与随机选择。 |
| `movement` | 移动范围与速度 |
| `movement.enabled` | 是否启用本节功能。 |
| `movement.walkSpeed` | 步行速度，点/秒。 |
| `movement.runSpeed` | 奔跑速度，点/秒。 |
| `movement.dragRunThreshold` | 拖动超过此速度改用奔跑，点/秒。 |
| `movement.maxWalkDistance` | 单次水平位移上限，点。 |
| `movement.pauseProbability` | 途中暂停概率。 |
| `movement.pauseSeconds` | 停步秒数。 |
| `movement.avoidScreenEdges` | 为可见屏幕边界预留间距。 |
| `movement.edgeInset` | 边缘间距，点。 |
| `movement.rememberFavoriteSpot` | 记住选中的睡觉位置。 |
| `movement.bedPositions` | 候选睡眠点，按屏幕可用宽度归一化。 |
| `sleep` | 睡眠动作与醒来顺序 |
| `sleep.enabled` | 是否启用本节功能。 |
| `sleep.durationSeconds` | 休息时长范围，秒。 |
| `sleep.breathingPeriodSeconds` | 每次呼吸周期秒数。 |
| `sleep.wakeSequence` | 醒来动作 ID 顺序，跳过缺图动作。 |
| `interaction` | 鼠标互动 |
| `interaction.enabled` | 是否启用本节功能。 |
| `interaction.doubleClick` | 双击动作 ID。 |
| `interaction.drag` | 快速拖动动作 ID。 |
| `interaction.hover` | 悬停动作 ID。 |
| `interaction.hoverDelaySeconds` | 悬停触发延迟，秒。 |
| `interaction.followCursor` | 是否朝向鼠标。 |
| `interaction.cursorRange` | 追视范围，点。 |
| `interaction.pounceProbability` | 每次鼠标进入追视范围时扑过去的概率。 |
| `interaction.interactionCooldownSeconds` | 悬停互动冷却秒数。 |
| `audio` | 本地音效 |
| `audio.enabled` | 是否启用本节功能。 |
| `audio.volume` | 音量，0 至 1。 |
| `audio.sounds` | 按动作 ID 指向 WAV 文件。 |
| `dialogue` | 互动台词 |
| `dialogue.enabled` | 是否启用本节功能。 |
| `dialogue.messages` | 每个动作可随机选择的一组短句。 |
| `actions` | 动作 ID 字典，idle 必填。 |
| `actions.*.title` | 菜单显示文字。 |
| `actions.*.directory` | 相对于素材根的目录，以 assets/ 开头。 |
| `actions.*.required` | 缺少此素材时是否报错。 |
| `actions.*.loop` | 在动作持续期间循环。 |
| `actions.*.mirrorLeft` | 向左时水平翻转。 |
| `actions.*.next` | 一次动作完成后的目标 ID，idle 结束动作。 |
| `actions.*.fps` | 单独指定帧率，优先于原文件时长。 |
| `actions.*.durationSecondsOverride` | 可选的单次播放总时长，秒。 |

## 使用规则

- 所有 ID 用小写英文开头，后续可用小写英文、数字、下划线和连字符。切换宠物请同时更换 `pet.id` 和 `application.bundleIdentifier`。默认配置提供 natural、lazy、lively、cuddly、focus 五种性格。
- 首次运行以配置为准。经菜单设置的性格、开关、位置和睡眠点由本机偏好保存。更换 ID 可开启独立偏好。
- `actions.idle` 必须存在。缺图时移除可选动作，jump 可用物理弹跳，rig 模式的 walk 可使用图层。next 不允许形成闭环。不同动作可以复用同一资源目录。
- 列表中的动作必须先在 actions 中声明。sleep、walk、run、pounce 使用行为控制器的时间。其他动作默认播放一次，设置 durationSecondsOverride 可延长，loop 控制时段内是否重复。idle 始终保持到被打断。
- 位置以逻辑点计算，画布、关节轴心使用像素。窗口给起跳预留最高 20% 高度。程序会等比缩放素材。避免用裁切后的每帧包围盒作为画布。
- `audio.sounds` 与 `dialogue.messages` 的键为动作 ID。打开声音后必须提供对应的 PCM WAV。台词为单行短句。品种是描述字段，不影响骨骼。
- `animation.rigConfig` 相对配置文件目录。每个 layer 的 file 指向透明 PNG，pivot 是从左上开始的像素坐标，degrees 是旋转幅度，phase 是归一化周期偏移。stride 为每周期移动的逻辑点数。图层按从后到前排列。

更多示例见[配置教程](../docs/configuration.md)。
