# ARCHITECTURE.md --- 界间 INTERA

> 本文记录 HARMONY Demo
> 的目标架构、模块边界、关键流程和技术决策。若实际代码与本文不一致，应先核实代码，再更新本文；不要为了符合文档而盲目重写工程。

## 1. 项目概览

  项目         决策
  ------------ ----------------------------
  应用名称     界间
  英文名称     INTERA
  产品副标题   交互之间
  Slogan       让设备之间，产生新的可能。
  Demo 包名    `com.example.intera`
  技术栈       ArkTS + ArkUI
  视觉架构     2D 原生 UI + 轻量 3D
  首轮设备     一台 HarmonyOS 手机
  产品目标     极简原生交互体验 Demo

### 1.1 命名说明

"界间"表达设备、空间和数字世界之间的连接；"INTERA"取自
Interaction，适合作为简短的英文产品标识。

`com.example.intera`
是开发阶段占位包名，不代表已拥有相应域名。正式发布前应替换为开发者或组织实际拥有的反向域名命名空间，并同步检查工程配置、应用链接、签名和发布配置。

应用名称、品牌和包名在正式发布前还应进行商标、应用市场重名和命名空间可用性核查。本文件不构成商标或域名可用性保证。

## 2. 架构目标与非目标

### 2.1 架构目标

1.  使用 HarmonyOS 原生能力作为产品核心。
2.  一台手机可以完成完整的 Mock 展示流程。
3.  真实系统能力与模拟能力严格区分。
4.  UI、业务状态、系统 Kit 和 3D 渲染解耦。
5.  单项系统能力不可用时，不影响其他模块运行。
6.  允许后续增加第二设备和更多跨设备体验。
7.  控制依赖和工程复杂度，适合短周期 Demo 开发。

### 2.2 第一版非目标

-   不开发完整剧情或大型游戏系统。
-   不引入 Unity 作为基础引擎。
-   不建设账号、社交关系或云端用户体系。
-   不实现持续实时的多设备游戏同步。
-   不把本机动画模拟包装成真实隔空传送或真实碰一碰。
-   不为一个光球效果引入重量级 3D 框架。

## 3. 总体架构

``` mermaid
flowchart TB
    subgraph UI["Presentation — ArkUI"]
      Home["Home / Index"]
      Sense["SensePage"]
      Transfer["TransferPage"]
      Connect["ConnectPage"]
      Receive["ReceivePage"]
      Collection["CollectionPage"]
    end

    subgraph APP["Application — State & Use Cases"]
      Store["InteractionStore"]
      UseCases["Interaction Use Cases"]
      Router["Navigation / Link Router"]
    end

    subgraph CAP["Capability — Adapters"]
      Hand["HandSenseService"]
      Air["AirTransferService"]
      Knock["KnockShareService"]
      Detect["CapabilityService"]
      Mock["MockCapabilityService"]
    end

    subgraph INFRA["Infrastructure"]
      Renderer["SceneRenderer / 2D Fallback"]
      Local["Local Persistence"]
      Logger["Logger"]
      Kits["HarmonyOS Kits"]
    end

    UI --> Store
    UI --> Router
    Store --> UseCases
    UseCases --> Hand
    UseCases --> Air
    UseCases --> Knock
    UseCases --> Detect
    UseCases --> Mock
    Hand --> Kits
    Air --> Kits
    Knock --> Kits
    UI --> Renderer
    Store --> Renderer
    UseCases --> Local
    CAP --> Logger
```

### 3.1 数据流原则

-   页面接收用户操作并展示状态。
-   Use Case 协调一次完整业务流程。
-   Store 提供可观察的应用状态。
-   Service 封装系统 Kit 或 Mock 实现。
-   Renderer 只负责视觉呈现，不决定系统能力是否成功。
-   本地持久化只保存必要的收藏和体验记录。

不要让页面直接依赖 Kit 的原始事件类型。Service
应先把平台事件转换成应用内部模型。

## 4. 推荐工程模块

``` text
entry/src/main/ets/
├── entryability/
│   └── EntryAbility.ets
├── pages/
│   ├── Index.ets
│   ├── SensePage.ets
│   ├── TransferPage.ets
│   ├── ConnectPage.ets
│   ├── ReceivePage.ets
│   └── CollectionPage.ets
├── components/
│   ├── ModuleHeader.ets
│   ├── GlassCard.ets
│   ├── FloatingOrb.ets
│   ├── StatusIndicator.ets
│   └── BottomNavigation.ets
├── application/
│   ├── usecases/
│   │   ├── StartHandSense.ets
│   │   ├── PrepareTransfer.ets
│   │   └── ShareCollectible.ets
│   └── NavigationController.ets
├── services/
│   ├── CapabilityService.ets
│   ├── HandSenseService.ets
│   ├── AirTransferService.ets
│   ├── KnockShareService.ets
│   └── LinkService.ets
├── store/
│   └── InteractionStore.ets
├── models/
│   ├── InteractionState.ets
│   ├── TransferData.ets
│   ├── CollectionItem.ets
│   └── DemoRecord.ets
├── renderer/
│   ├── SceneRenderer.ets
│   ├── OrbController.ets
│   └── ParticleController.ets
├── mock/
│   └── MockCapabilityService.ets
└── utils/
    ├── Logger.ets
    └── PermissionUtil.ets
```

目录可以按当前仓库实际情况调整。小型 Demo
不必为了形式创建空目录或过度抽象。

## 5. 模块职责与依赖规则

  -----------------------------------------------------------------------------------------------
  模块              职责                           可依赖                    禁止
  ----------------- ------------------------------ ------------------------- --------------------
  Pages             页面布局、用户操作、生命周期   Components、Store、Use    直接编排多个系统 Kit
                                                   Cases                     

  Components        可复用 UI 和视觉状态           Models、Renderer 接口     直接调用分享 API

  Store             管理可观察状态                 Models                    直接依赖平台 Kit

  Use Cases         协调业务流程                   Store、Services、Models   操作 UI 组件内部状态

  Services          封装系统能力                   官方 Kits、Models、Logger 控制页面布局

  Mock              提供本地模拟结果               Models、Logger            声称真实能力成功

  Renderer          3D/2D 视觉呈现                 渲染资源、视觉状态        修改业务完成状态

  Utils             通用辅助能力                   SDK 基础能力              承载跨模块业务流程
  -----------------------------------------------------------------------------------------------

## 6. 核心领域模型

以下为应用内部模型建议，需按当前 ArkTS 语法和项目 SDK 实际情况落地。

### 6.1 握姿

``` typescript
export type HandMode =
  | 'NONE'
  | 'LEFT'
  | 'RIGHT'
  | 'BOTH'
  | 'UNKNOWN'
  | 'UNAVAILABLE';

export interface HandSenseState {
  mode: HandMode;
  executionMode: 'REAL' | 'MOCK';
  listening: boolean;
  updatedAt: number;
  message?: string;
}
```

平台事件由 `HandSenseService` 转换为
`HandSenseState`。页面不直接读取平台枚举。

### 6.2 能力状态

``` typescript
export type CapabilityAvailability =
  | 'CHECKING'
  | 'AVAILABLE'
  | 'UNAVAILABLE'
  | 'NOT_AUTHORIZED'
  | 'ERROR';

export interface CapabilityState {
  availability: CapabilityAvailability;
  reason?: string;
  checkedAt?: number;
}
```

每项能力分别检测，不使用一个全局 `isSupported` 代表所有 Kit。

### 6.3 分享与连接

``` typescript
export type ExecutionMode = 'REAL' | 'MOCK';

export type ShareStatus =
  | 'IDLE'
  | 'READY'
  | 'PREPARING'
  | 'SHARING'
  | 'COMPLETED'
  | 'CANCELLED'
  | 'FAILED'
  | 'MOCK_COMPLETED';

export interface ShareContent {
  id: string;
  type: 'ORB' | 'CARD' | 'CRYSTAL' | 'INVITATION';
  title: string;
  description?: string;
  deepLink?: string;
}

export interface ShareResult {
  status: ShareStatus;
  mode: ExecutionMode;
  contentId?: string;
  message?: string;
  completedAt?: number;
}
```

真实分享结果必须来自真实系统流程的可验证回调或接收端验证；不能仅凭动画结束就设置为
`REAL/COMPLETED`。

### 6.4 收藏记录

``` typescript
export interface DemoRecord {
  id: string;
  type: 'SENSE' | 'TRANSFER' | 'CONNECT';
  mode: 'REAL' | 'MOCK';
  contentId?: string;
  createdAt: number;
  title: string;
}
```

第一版使用本地持久化即可。不要为了记录体验而收集设备唯一标识或个人信息。

## 7. 三大能力的架构边界

### 7.1 智感握姿

目标平台能力：Multimodal Awareness Kit。

内部调用链：

``` text
SensePage
   -> StartHandSense Use Case
   -> HandSenseService
   -> Official HarmonyOS API
   -> Normalize Platform Event
   -> InteractionStore
   -> SensePage + Renderer
```

约束： - 先核验当前 SDK 的 API Reference。 - 核验 API
版本、设备支持、权限、事件参数和生命周期。 -
页面进入/用户主动开始后按官方要求启动监听。 -
页面退出或应用状态变化时按官方要求停止监听。 - 避免重复订阅。 -
对短时间内重复状态进行适当去抖。 - 不支持时显示明确状态并允许 Mock
体验。

### 7.2 隔空传送

目标平台能力：Share Kit；如接收端通过链接打开应用，再核验 App Linking
对应能力。

内部调用链：

``` text
TransferPage
   -> PrepareTransfer Use Case
   -> AirTransferService
   -> Official Share API
   -> System Share Flow
   -> Receiver App Link
   -> LinkService
   -> ReceivePage
```

约束： - 分享内容使用稳定内容 ID。 - 系统分享行为和本机视觉模拟分开。 -
不自行伪造系统隔空手势。 -
不保证系统一定选择某个目标设备，除非官方接口明确提供该能力。 -
接收端校验链接和内容 ID。 - 处理取消、失败、无目标应用和链接无效情况。

### 7.3 碰一碰分享

第一版采用内容分享路线，不实现持续设备连接。

内部调用链：

``` text
ConnectPage
   -> KnockShareService
   -> Official Share Kit Touch Sharing
   -> Share Content
   -> Receiver App Link
   -> ReceivePage
```

重要区分： - Share Kit 碰一碰分享是内容分享流程。 - Service
Collaboration Kit 等设备协作能力面向符合条件的设备间协作场景。 -
不得把两者当作同一 API 或同一验收项目。

如果官方分享回调要求在有限时间内调用后续分享操作，应严格遵守其时间限制。回调中不要先执行动画、网络请求或其他耗时工作。

## 8. 单机 Mock 与真实模式设计

### 8.1 设计原则

每项能力单独记录： - 是否可用。 - 是否已授权。 - 当前执行模式。 -
当前业务状态。 - 最近一次错误或不可用原因。

建议由服务接口隔离真实和模拟实现。Mock 不应在业务代码中散落为大量
`if (demoMode)`。

### 8.2 Mock 流程

**Sense Mock** - 开发者面板触发 LEFT/RIGHT/BOTH/NONE。 - Store
收到标准内部状态。 - 页面和 Renderer 使用与真实事件相同的展示逻辑。 -
记录 mode 为 MOCK。

**Transfer Mock** - 用户选择内容。 - Mock 服务依次发出
PREPARING、SHARING、MOCK_COMPLETED。 - 播放本机传送动画。 -
不声称另一台设备已收到内容。

**Connect Mock** - 用户点击模拟碰一碰。 - 播放两个视觉对象融合动画。 -
生成 MOCK 收藏记录。 - 不声称系统已触发真实碰一碰。

### 8.3 UI 标识

建议使用清晰的状态文案： - `真实能力` - `模拟体验` - `设备不支持` -
`需要授权` - `暂不可用`

不要只用颜色表达真实/模拟状态。

## 9. 页面与导航结构

``` text
Index
 ├── SensePage
 ├── TransferPage
 ├── ConnectPage
 └── CollectionPage

ReceivePage
 └── 由应用链接或分享接收流程进入
```

页面职责：

  页面             主要职责
  ---------------- ------------------------------
  Index            产品介绍、能力入口和状态摘要
  SensePage        握姿体验和状态反馈
  TransferPage     内容选择和分享体验
  ConnectPage      碰一碰分享体验
  ReceivePage      接收内容详情和链接落地
  CollectionPage   展示收藏与体验记录

导航实现以当前工程已有路由方案为准。若工程已采用
Navigation，不要另建第二套路由系统。

## 10. 3D 渲染架构

### 10.1 目标

-   3D 只用于中央光球、少量粒子和关键空间效果。
-   页面布局、文本、按钮和卡片全部使用 ArkUI。
-   Renderer 接收状态，不决定业务结果。
-   3D 不可用时提供 2D 替代。

### 10.2 渲染接口方向

``` text
SceneRenderer
  - initialize()
  - updateHandMode(mode)
  - playTransfer(content)
  - playConnect()
  - setIdle()
  - dispose()
```

以上为应用内部接口设计，不是官方 ArkGraphics 3D API
签名。真实实现应按当前 SDK 文档核对。

### 10.3 性能原则

-   优先加载单一低复杂度 GLB 模型。
-   控制纹理尺寸、材质数量和粒子数量。
-   页面不可见时暂停不必要动画。
-   避免重复创建场景。
-   资源释放必须与页面/Ability 生命周期匹配。
-   先在目标真机做最小场景验证，再投入制作复杂资产。
-   2D 降级路径必须保持主要交互可用。

## 11. 生命周期、权限和错误处理

### 生命周期

-   系统事件监听必须可追踪、可注销。
-   页面重复进入不能产生重复监听。
-   应用切后台时按官方 API 要求暂停或停止不适合后台运行的能力。
-   3D 场景和动画应在不可见时释放或暂停适当资源。

### 权限

-   在用户理解功能之后、真正需要能力时申请权限。
-   只申请当前功能必需的权限。
-   拒绝权限后提供解释和可继续使用的替代路径。
-   权限声明必须与实际调用的官方 API 对应。

### 错误状态

每个能力至少处理： - SDK/API 不存在或版本不满足。 - 设备不支持。 -
权限未授予。 - 系统服务异常。 - 用户取消。 - 分享目标不可用。 -
分享内容准备失败。 - 深链参数非法。 - 重复事件。 -
页面销毁时仍有异步任务。

错误信息应对用户可理解；详细错误码仅进入开发日志，且不得包含敏感信息。

## 12. 视觉系统

### 12.1 视觉关键词

极简、留白、空间感、柔和玻璃质感、克制科技感。

### 12.2 颜色参考

  Token                    建议值       用途
  ------------------------ ------------ ------------
  `color.background`       `#F7F9FC`    页面背景
  `color.primary`          `#6CCBFA`    主交互
  `color.secondary`        `#A99AF7`    辅助渐变
  `color.accent`           `#3979C8`    重点状态
  `color.text.primary`     深色中性色   标题和正文
  `color.text.secondary`   中性灰       辅助信息

实际颜色应集中定义为主题资源，不要在每个页面重复硬编码。

### 12.3 动效参考

-   待机：缓慢、低幅度漂浮。
-   握姿变化：建议 300--500ms 平滑过渡，按真机体验调整。
-   传送：短暂粒子聚集和轨迹反馈。
-   连接：两个光球靠近、融合。
-   成功：简短状态反馈。
-   错误：稳定、明确，不使用持续闪烁。

## 13. 安全、隐私与数据

-   第一版无需账号和云端服务。
-   分享内容只包含演示所需的非敏感数据。
-   深链参数必须校验，不信任外部输入。
-   不把本地文件路径、内部调试信息或设备标识直接放入分享链接。
-   不在日志中打印个人内容、令牌或敏感标识。
-   仅请求实现当前功能所需权限。
-   如未来加入联网或个人数据处理，应单独评估隐私政策、权限和数据生命周期。

## 14. 验收策略

### 单机 MVP

必须通过： - 页面和导航可用。 - 3D 与 2D 降级可用。 - 握姿 Mock
状态完整。 - 传送 Mock 状态完整。 - 碰一碰 Mock 状态完整。 -
收藏记录可持久化。 - 真实/模拟标识准确。 -
权限拒绝和设备不支持时不崩溃。

### 真实能力

必须在支持的真实设备和场景下验证： - 智感握姿真实事件。 -
隔空传送/分享的真实发送和接收。 - 碰一碰分享真实触发和接收。 - App
Linking 冷启动、热启动和非法链接处理。

模拟器或本机动画通过，不代表真实跨设备能力通过。

## 15. 技术决策记录（ADR）

### ADR-001：采用 ArkTS + ArkUI 原生开发

**状态：** 已选定

**原因：** - 项目核心是 HarmonyOS 系统能力展示。 - 原生开发便于接入系统
Kit。 - 普通 UI 使用 ArkUI 足够，不需要游戏引擎承担页面层。

### ADR-002：采用 2D UI + 轻量 3D

**状态：** 已选定

**原因：** - 保留空间交互的视觉冲击力。 -
控制性能、开发成本和依赖数量。 - 3D 效果失败时可降级为 2D。

### ADR-003：先实现单机 Mock MVP

**状态：** 已选定

**原因：** - 当前只有一台演示手机。 -
真实跨设备能力需要第二台兼容设备验收。 -
可以先完成产品体验和交互逻辑，同时保持真实能力边界透明。

### ADR-004：第一版碰一碰只实现内容分享

**状态：** 已选定

**原因：** - 当前 Demo 目标是展示快速内容分享。 -
持续设备协作会显著增加架构、权限和测试复杂度。 -
后续确有需求再评估设备协作 Kit。

### ADR-005：包名使用开发占位值

**状态：** 临时

**值：** `com.example.intera`

**后续动作：** - 正式发布前替换为自有反向域名。 -
检查工程、签名、链接和市场配置的一致性。

## 16. 官方资料与 API 核验要求

官方开发者文档和当前 SDK API Reference 是系统能力实现的权威来源：

-   HarmonyOS
    开发入口：https://developer.huawei.com/consumer/cn/develop/
-   HarmonyOS
    应用开发指南：https://developer.huawei.com/consumer/cn/doc/harmonyos-Guides/application-dev-guide/
-   HarmonyOS API
    参考：https://developer.huawei.com/consumer/cn/doc/HarmonyOS-references/development-intro-api/

每次接入系统 API 前必须记录： 1. Kit 与 API 的官方名称。 2. 当前 SDK/API
版本及最低支持版本。 3. 目标设备支持情况。 4. 所需权限及授权方式。 5.
方法签名、事件参数和错误码。 6. 生命周期要求和调用时限。 7.
是否支持模拟器，以及真机验收条件。

若文档无法确认某项信息，应在代码和任务记录中标记"待核验"，不得推测补全。

## 17. 文档维护规则

-   `AGENTS.md`：AI 助手的工作规则、项目约束和开发流程。
-   `TASKS.md`：待办、进度、验收和技术债务。
-   `ARCHITECTURE.md`：实际架构、模块边界、数据流和技术决策。

完成架构变更时更新本文件；完成任务时更新
`TASKS.md`；如果开发规则发生变化，再更新 `AGENTS.md`。

文档必须反映实际代码。不要将计划中的功能描述为已经实现。

## 18. P0 实际实现（2026-12-15）

当前 Stage 工程包名为 `com.nonsensestudio.intera`，AppScope 名称为 INTERA，首页和入口标签按根规范使用 HARMONY。项目概览中的占位包名未应用。

- Index 维护一个 NavPathStack。SensePage 管理页面内模拟握姿，隔空传送和碰一碰复用 SharePage，CollectionPage 展示本机记录。接收内容只有导航空态，尚无外部链接入口。
- FloatingOrb 使用 ArkUI 渐变和属性动画。首页隐藏和应用退后台时移除漂浮光球。没有 3D 依赖。
- MockShare 发出 PREPARING、SHARING、MOCK_COMPLETED，取消时清理定时器。完成结果只生成 MOCK。CollectionService 使用 ArkData Preferences 串行写入并刷新，本机保存收藏内容、来源、时间、模式。握姿切换不产生收藏。
- SDK 26 声明核对结果为 NavPathStack.pushPathByName 和 preferences.getPreferences(context, options) 从 API 10 可用，Preferences.get、put、flush 从 API 9 可用。工程最低 API 24，无新增权限。存储异常由页面提示重试。设备运行效果待验收。
