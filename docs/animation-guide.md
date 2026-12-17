# 动画与分层

## 选择一种模式

- static 读取待机首帧。默认双击使用抛物线弹跳，待机按 breathingDepth 和 breathingPeriodSeconds 轻微起伏。
- frames 使用时间轴播放。逐动作 fps 优先于 GIF/WebP 内嵌时长，缺省使用 defaultFPS。renderFPS 控制窗口重绘。普通动作切换按 transitionDurationMs 淡入淡出。
- rig 在走路时按实际行进距离驱动独立图层，其他动作继续用素材帧。适合手工拆过图层的四足宠物，采用绕轴旋转，不会从照片推断关节或做足端锁定。

## 试用分层示例

在一份没有私人配置的克隆中，将 examples/default-pet/assets 下的内容合并到 assets。将 examples/default-pet 下的 pet_config.json 与 rig.json 复制到 config。把个人配置的 $schema 改为 ./pet_config.schema.json，animation.mode 改为 rig。运行 `make check` 和 `./build.sh`。右键选择走路。

示例画布为 384 × 416。远侧腿先绘制，接着是尾巴和身体，近侧腿最后绘制。替换图层时，使用等大的透明画布，按 [rig 配置](../config/rig.example.json) 调整各轴心、角度和相位。stride 是走完一个循环的水平距离，单位为逻辑点。不要把示例轴心直接套到尺寸或姿态不同的宠物上。

## 减少滑步

把一次脚掌接触地面的姿态设为首帧，结尾停在下一次接触之前。循环时避免重复首帧。估算一个周期应移动的距离，除以该动作的播放秒数，作为 walkSpeed 的初始值。对照慢放逐帧检查着地脚的水平位移，分别调整画稿和速度。
