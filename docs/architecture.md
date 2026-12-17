# 项目结构

| 位置 | 职责 |
|---|---|
| config/ | JSON 示例、Schema 和字段解释 |
| assets/ | 用户素材目录，Git 只收录占位与说明 |
| examples/default-pet/ | 可独立构建的示例和授权 |
| scripts/ | 初始化、切图、校验、打包、图标和公开内容检查 |
| Sources/Core/ | 数据模型、配置读取、动作队列、状态和偏好 |
| Sources/Animation/ | 时间轴、循环、过渡曲线 |
| Sources/Behaviors/ | 性格加权、定时行为、指针互动、漫游 |
| Sources/Rigs/ | 可选的分层摆动算法 |
| Sources/Platform/ | PetHost 接口与 macOS 窗口、绘制、状态栏、音效 |
| Resources/ | Info.plist 模板和中英文菜单 |
| Tests/ | 素材异常用例与真机窗口测试 |

## 构建

build.sh 解析构建选项，由 prepare.py 调用 check_assets.py 的同一个打包函数。加载本地 Schema 后再查动作引用、图片、分层和声音。合格的帧转为 PNG，时长、相对路径、配置和可选分层数据写入 Resources/pack.json。Swift 编译器生成可执行文件，系统工具生成图标并做本地临时签名。验证后 install.py 替换同名的 OpenPet 构建。中间文件和旧构建可能留在 .build，勿共享。

## 运行

AppDelegate 创建 PetWindow、PetView 与 PetEngine。PetView 采样指针，使用单调时间更新引擎。引擎请求 PetHost 提供可移动范围并处理位置、到达和动作事件。时间轴按秒选帧，走路和奔跑用实际距离换算播放进度。普通动作结束按 next 返回，睡眠优先播放唤醒队列。隐藏时停止画面刷新。

添加普通动作只需新配置和画稿。需要特殊运动轨迹时再扩展 PetEngine。平台差异见[移植说明](cross-platform.md)。
