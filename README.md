# HARMONY · 交互之间

HARMONY 是一个用 ArkTS 和 ArkUI 开发的 HarmonyOS 原生交互 Demo。用一台手机就能体验握姿变化如何带动光球、光球如何传送，以及两颗光球如何融合成收藏卡。

**当前为 P0 单机模拟版。** 三项体验均标记为 `MOCK`。应用尚未监听真实握姿，也不会向其他设备发送内容。首页的“设备能力未检测”表示尚未执行检测。

## 快速运行

1. 用 DevEco Studio 打开包含 [build-profile.json5](./build-profile.json5) 的项目根目录，等待工程同步和依赖安装完成。
2. 连接已开启并授权调试的 HarmonyOS 手机。工程最低兼容 HarmonyOS 6.1.1（API 24）。
3. 在本地为 `com.nonsensestudio.intera` 配置开发签名。请勿提交私钥、签名密码或含凭据的配置。
4. 选择 `entry` 模块和目标设备，运行应用。启动后应看到“交互之间”和三个体验入口。

首页和桌面入口使用 **HARMONY**，AppScope 中的应用名称保留为 **INTERA**。

## 单机演示

| 入口 | 操作 | 预期效果 |
| --- | --- | --- |
| 智感握姿 | 依次点选左手、右手、双手、未握持和未知 | 光球与光晕左右移动，双手时放大，未握持时复位，未知时淡化 |
| 隔空传送 | 选择冰蓝光球或淡紫光球，点击“模拟传送” | 光球蓄力后带着光迹上移，完成后保存所选光球 |
| 碰一碰分享 | 点击“模拟碰一碰” | 两颗光球靠近并融合，生成双星收藏卡 |
| 我的收藏 | 从首页进入，查看刚才的两次体验 | 列表显示收藏名称、来源、时间和 `MOCK` 标识 |

传送或碰一碰进行中，可以点击“取消模拟”。取消后应没有新增收藏。再次完成模拟并看到保存成功提示后，重启应用，检查记录是否仍在。握姿切换不会生成收藏。

## 构建与测试

项目采用 Stage 模型，目标 SDK 为 HarmonyOS 26.0.1（API 26）。本地已使用 DevEco Studio 26.0.1.450、HarmonyOS SDK 26.0.1.130、Hvigor 6.26.22 和 OHPM 26.0.1.220 构建。

在已配置 DevEco Studio 命令行环境的终端中，进入项目根目录执行以下命令。若 IDE 已完成依赖同步，可跳过第一条。

```sh
ohpm install
hvigorw --mode module -p module=entry@default -p product=default assembleHap --no-daemon
hvigorw --mode module -p module=entry@default -p product=default test --no-daemon
```

未配置签名时，构建产物位于 `entry/build/default/outputs/default/entry-default-unsigned.hap`。真机安装前需要完成开发签名。

[模拟流程单元测试](./entry/src/test/MockShare.test.ets)覆盖取消后重新开始、重复触发、收藏来源和模拟标识。界面渲染、前后台切换和重启后的收藏保留仍需真机验证。

## 代码导航

| 目录 | 职责 |
| --- | --- |
| [pages](./entry/src/main/ets/pages/) | 首页与导航、握姿、分享和收藏。传送与碰一碰共用 `SharePage` |
| [components](./entry/src/main/ets/components/) | 主题、沉浸材质、环境光和 2D 光球 |
| [models](./entry/src/main/ets/models/) | 握姿、收藏品与体验记录的数据结构 |
| [mock](./entry/src/main/ets/mock/) | 管理模拟分享的准备、执行、取消与完成 |
| [services](./entry/src/main/ets/services/) | 使用 ArkData Preferences 读写本机收藏 |

首页在支持沉浸材质的 API 26 及以上设备上使用系统材质，其他情况下使用半透明背景与按压反馈。两种显示路径均需在对应设备上验收。

## 后续开发

真实握姿监听、系统分享和 App Linking 接收流程尚未接入。真实隔空传送和碰一碰分享需要两台兼容设备验证发送与接收。

开发前请阅读 [项目规范](./AGENTS.md)。模块边界见 [架构说明](./docs/ARCHITECTURE.md)，实施进度与验收清单见 [任务记录](./docs/TASKS.md)。
