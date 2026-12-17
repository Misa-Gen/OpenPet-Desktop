# 素材规格

私人素材只放在本目录。Git 默认忽略图片和音频。需要演示素材时参见 [examples/default-pet](../examples/default-pet)。

## 统一规范

- 默认画布 192 × 208 像素，比例 12∶13。示例使用 384 × 416。可以更换比例，所有帧和图层应匹配配置中的 frameWidth 和 frameHeight。
- 用含透明区域的 PNG 或 WebP。留出耳朵和尾巴摆动的空白，所有接地姿势脚底对齐，默认在自上而下约 90% 处。
- 每个动作使用 000.png、001.png 连续编号，支持 000.webp 等逐帧图。动画 GIF/WebP 使用单个 000.gif 或 000.webp。扩展名小写。动画文件不可和其他帧混放。
- 表中帧数是建议，只有 idle 必填。普通动作允许 1 至 1000 帧。解码后的 RGBA 总量预算 512 MiB。单帧每边最高 4096 像素。
- 下表中的动画目录均采用上述命名和透明画布。默认面朝右，mirrorLeft 启用左向镜像。

| 目录 | 内容 | 建议帧数 |
|---|---|---:|
| idle | 待机、眨眼 | 1–18 |
| walk | 走路循环 | 8–24 |
| run | 跑步循环 | 8–24 |
| jump | 蓄力、腾空和落地姿势 | 8–20 |
| sleep | 趴下闭眼 | 1–12 |
| wake | 醒来 | 4–12 |
| stretch | 伸展 | 6–20 |
| yawn | 哈欠 | 6–16 |
| groom | 清洁 | 8–24 |
| tail | 摇尾巴 | 6–20 |
| roll | 翻滚 | 8–24 |
| interact/happy | 开心 | 4–16 |
| interact/curious | 好奇 | 4–16 |
| interact/wave | 挥爪 | 6–16 |
| interact/petting | 抚摸回应 | 4–16 |
| interact/pounce | 扑跳 | 6–16 |
| interact/look | 朝鼠标看 | 4–12 |
| interact/lift | 竖直拖动 | 1–12 |
| interact/tilt | 歪头 | 4–16 |
| interact/knead | 踩奶 | 6–20 |
| interact/peek | 探头 | 6–16 |
| interact/sad | 委屈 | 4–12 |
| rig | 分层动作，按 rig.json 指定文件名 | 每层 1 张 PNG |
| icon | icon.png，推荐 1024 × 1024 方形 PNG | 1 |
| sounds | 按动作配置，如 happy.wav，PCM WAV | 可选 |

单图建议先放好 000.png 再运行向导。复杂动作需要你准备相应的图片。程序不自动抠图，也不把照片上传到在线服务。
