# Code Review: ikun_chat_front-dev

**Date**: 2026-12-07  
**Mode**: Folder Review（当前目录快照，不是分支 diff）  
**Files reviewed**: 109 个手写 Dart 文件：105 个应用文件、4 个测试文件；另检查 Android 配置、CI、依赖声明及资源配置。  
**Review categories**: Architecture, State Management, JSON & HTTP, Concurrency, Layout & Responsiveness, Modern Dart Idioms, Testing, Code Style & Static Analysis, Localization, Security, Package Management, Navigation & Routing

---

## Executive Summary

作为个人练手项目，这个应用已经有比较完整的工程骨架：Provider、Controller/Repository、统一网络结果、Freezed 模型、主题 Token、本地化和签名发布流程都已落地，不需要推倒重来。
目前主要短板不是“架构不够复杂”，而是异步状态、页面生命周期和功能闭环：聊天用户资料更新会触发运行时异常，福利重置会一直显示加载，退出页面后的异步操作仍可能创建资源或修改下一位用户的缓存资料。
另有视频分类竞态、隐藏页面仍运行游戏、任务领取只提示成功等具体问题，说明正常路径之外的行为还缺少验证。
按本项目自己的审查标准，当前快照尚不满足稳定发布要求；建议先修复以下 4 项阻断问题，再补围绕真实缺陷的回归测试，而不是继续扩充功能或增加架构层。

**Overall Grade**: **D**（稳定性评估；工程基础本身接近 B。评级不是对练手项目价值的否定。）

| Category | Grade | Findings |
|----------|-------|----------|
| Architecture & Layered Structure | B | 0 critical, 1 warning, 1 suggestion |
| State Management | D | 2 critical, 6 warnings, 1 suggestion |
| JSON & HTTP Handling | B | 0 critical, 1 warning, 0 suggestions |
| Concurrency & Async | D | 2 critical, 4 warnings, 0 suggestions |
| Layout & Responsiveness | B | 0 critical, 1 warning, 1 suggestion |
| Modern Dart Idioms | A | 0 critical, 0 warnings, 0 suggestions |
| Testing Quality | C | 0 critical, 1 warning, 0 suggestions |
| Code Style, Type Safety & Static Analysis | B | 0 critical, 1 warning, 1 suggestion |
| Localization | B | 0 critical, 1 warning, 0 suggestions |
| Security & Data Handling | B | 0 critical, 0 warnings, 1 suggestion |
| Package & Dependency Management | C | 0 critical, 3 warnings, 0 suggestions |
| Navigation & Routing | B | 0 critical, 0 warnings, 1 suggestion |

共 **4 项阻断问题、19 项警告、6 项建议**。每个问题只计入一个主要类别，交叉引用不重复计数。另列 Android 构建配置待验证项 Q01，不计入已确认问题。

### 范围与证据边界

- 审查采用目标项目自己的 [项目指令](../.github/copilot-instructions.md)、[主规则](../.github/instructions/project-rules.instructions.md)、[编码规范](../.github/flutter_coding_standards_en.md) 和 [审查流程](../.github/instructions/review-code.instructions.md)。不套用 MyStar 的 UIKit、Pigeon、HarmonyOS 或 iOS 门禁。
- 当前目录没有 Git 元数据，无法确认分支、提交范围或问题是否由最近改动引入。
- 已完整阅读手写 Dart 源码；9 个生成 Dart 文件不做人工代码质量审查。兼容导出文件单独识别，不将其误判为重复业务实现。
- 补充检查 7 个 workflow（2 个启用、5 个禁用模板）、13 个 Android 配置/源码/资源文件、两份 ARB、Lottie 资源及依赖声明。
- **只创建本报告，没有修改源码、配置、生成产物或依赖。**
- 本次为静态审查，依照审查流程未运行构建、测试、代码生成或后端请求。没有把源码推断写成实际运行结果。

| 验证项目 | 本次结果 |
|----------|----------|
| `flutter analyze` | 未运行；不能声称通过 |
| `flutter build apk --debug` | 未运行；Android 构建配置存在 Q01 待验证项 |
| `flutter test` | 未运行；只检查现有测试源码 |
| Android 软键盘、通知权限、视频播放 | 未实机验证 |
| 后端接口、幂等语义、权限与奖品发放 | 后端不在审查范围，未验证 |
| 性能 | 仅分析请求频率和生命周期；未测帧率、内存或解析耗时 |

---

## Findings

### Architecture & Layered Structure

#### 🔴 Critical

无独立阻断项。跨用户异步写入问题归入 R04，而不是重复记为架构缺陷。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R20 | [profile_controller.dart](../lib/features/profile/controller/profile_controller.dart) | 第 6 行及认证同步调用 | Profile 引用了 Auth feature 内部的静态 `AuthService` 门面，绕过已在 core 提供的认证边界；与“feature 不引用其他 feature 内部实现”不一致。 | 项目主规则 §3；架构技能的依赖方向约束 |

影响不是“这一条 import 会立即崩溃”，而是 Profile 与认证实现绑定、测试和会话隔离更难。现有 core 认证能力足以作为共享边界，不需要新建一整套领域层。实际数据串写见 R04。

#### 🔵 Suggestion

| # | File | Location | Issue | Recommendation |
|---|------|----------|-------|----------------|
| S01 | [main_screen.dart](../lib/features/shell/page/main_screen.dart) | 第 7 行起的 feature 页面导入 | Shell 负责组装多个 feature 页面，字面上与禁止跨 feature 导入的规则冲突，但这是导航壳层的合理职责。 | 将 Shell 明确定义为应用组合层并记录例外，或在应用层组装页面；不建议为消除 import 而过度抽象。 |

#### ✅ Commendable

大部分页面通过 Provider 创建 Controller，Controller 调用可注入的 Repository；兼容路径只做导出，没有维护两份业务代码。项目规模暂不需要引入 Bloc、Riverpod、服务定位器或强制 Use Case 层。

### State Management

#### 🔴 Critical

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R01 | [chat_controller.dart](../lib/features/chat/controller/chat_controller.dart) | 第 37、43、59 行 | `_currentUser` 声明为 `late final`，构造时赋值后，在每次认证通知中再次赋值。第二次赋值会触发 `LateInitializationError`。 | Dart `final` 单次赋值语义；编码规范 §5.4；运行时错误技能 |
| R02 | [welfare_controller.dart](../lib/features/welfare/controller/welfare_controller.dart) | `reset()`，第 152 行起 | 重置成功后发布新 `WelfareState`，没有覆盖其默认的 `loading: true`，也没有再安排加载。 | 状态管理应完整表达完成状态；Controller/State 约定 |

**R01 触发与影响：**

1. 登录进入主页，ChatController 构造并初始化当前用户。
2. 修改昵称、上传/删除头像，或退出登录。
3. Profile 经 AuthService 调用 AuthController，后者 `notifyListeners()`。
4. ChatController 的认证监听再次写入 `late final` 字段，产生运行时异常，当前聊天用户资料不能正常更新。

ChangeNotifier 通常会把监听器异常交给 Flutter 错误报告，**不等同于必然终止整个进程**；但这是确定的异常路径，不是风格问题。回归测试应构造控制器后触发一次认证资料更新。

**R02 触发与影响：**

福利页面的重置按钮位于 [welfare_screen.dart](../lib/features/welfare/page/welfare_screen.dart) 第 244 行起。执行后，视图在第 234 行根据 `loading` 只显示 spinner，而 [welfare_state.dart](../lib/features/welfare/model/welfare_state.dart) 第 4 行的默认值为 `true`。页面要重新进入才能恢复。重置完成必须发布可展示的非加载状态。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R07 | [chat_controller.dart](../lib/features/chat/controller/chat_controller.dart)、[chat_state.dart](../lib/features/chat/model/chat_state.dart)、[chat_screen.dart](../lib/features/chat/page/chat_screen.dart) | Controller 第 174、226 行；State 第 48 行；View 第 86 行起 | AI 摘要成功一次后，下一次失败仍保留旧摘要，页面等待结束后仍可能打开旧结果；`copyWith(aiSummary: null)` 也不能清空，因为内部使用 `?? this.aiSummary`。 | 明确区分请求成功、失败与旧数据；可空状态更新语义 |
| R09 | [video_feed_controller.dart](../lib/features/video/controller/video_feed_controller.dart)、[video_feed_screen.dart](../lib/features/video/page/video_feed_screen.dart) | Controller 第 23、37 行起；View 第 148 行起 | 分类加载没有请求代次检查；旧请求可覆盖新分类结果。分类切换失败且已有列表时，错误 UI 又被隐藏，导致选中分类与列表内容不一致。 | 并发状态一致性；失败应可观察、可重试 |
| R12 | [welfare_screen.dart](../lib/features/welfare/page/welfare_screen.dart)、[welfare_controller.dart](../lib/features/welfare/controller/welfare_controller.dart) | View 第 645、682 行附近；Controller 第 67 行起 | 任务“领取”按钮只显示 snackbar，没有领取请求或任务状态更新；展示数据又丢失了任务 ID/领取状态。 | 完整业务闭环；不得用成功形提示替代实际操作 |
| R13 | [welfare_controller.dart](../lib/features/welfare/controller/welfare_controller.dart) | 第 117、136、171、208 行附近 | 今日是否已刮奖只在加载/结算时计算；页面跨午夜保持挂载后，不会重新计算新一天的机会。 | 时间相关状态应在日期变化或恢复时刷新 |
| R15 | [profile_controller.dart](../lib/features/profile/controller/profile_controller.dart) | 第 93、104、126 行起 | 初始化并行加载本地分数和服务端统计，两条异步路径都写 `bestScore`，最后完成者覆盖前者。 | 状态写入应具有明确权威来源和合并策略 |
| R16 | [profile_screen.dart](../lib/features/profile/page/profile_screen.dart)、[profile_controller.dart](../lib/features/profile/controller/profile_controller.dart) | View 第 269 行起；Controller 第 93、133 行起 | 刷新只重新加载 profile，不刷新统计或通知；IndexedStack 保留实例，返回“我的”也不会重新初始化。 | 刷新应覆盖用户看到的数据；恢复失败应有入口 |

**可复现情境：**

- R07：成功读取摘要后断网，再点击 AI 摘要。旧摘要未被清除；失败提示和旧结果可能同时出现。清空方法本身未见调用，不把它单独列为第二项问题。
- R09：连续选择“热门”“生活”，让热门请求晚于生活完成；生活 chip 被选中，但热门列表覆盖页面。另一个场景是推荐成功后切到游戏，接口失败却继续显示推荐内容且不提示。
- R12：点击任意任务的领取，包括已经领取的任务，都会得到“积分稍后到账”类确认，但没有对应操作。后端是否具备领取接口未验证；目前前端功能未闭环是已确认事实。
- R13：当天完成刮奖后保持福利路由到次日，仍被 `hasScratchedToday` 阻止。建议验证日期切换或恢复刷新，不必长期维持一个午夜 Timer。
- R15：本地最高分与服务端分数不同，调整二者完成顺序，个人页分数/等级可能不同。应先明确本地 fallback、服务端权威还是取最大值，不替业务擅自决定。
- R16：完成新游戏或初次统计加载失败后返回“我的”并刷新，成绩、排名、未读数可能仍是旧值或默认值。

#### 🔵 Suggestion

| # | File | Location | Issue | Recommendation |
|---|------|----------|-------|----------------|
| S06 | [video_feed_screen.dart](../lib/features/video/page/video_feed_screen.dart) | 第 57 行起的搜索输入框 | 搜索框可输入，但没有 change/submit 或过滤路径。 | 如果只是 UI 练习，应明确禁用或标注未实现；若作为可用功能展示，则补真正的搜索。 |

#### ✅ Commendable

状态类的字段普遍使用 `final`，Controller 通过新快照更新 UI；福利结算和游戏提交已有防重入思路。这些做法应保留，缺口主要在状态转换完整性而非状态管理库选择。

### JSON & HTTP Handling

#### 🔴 Critical

无已验证的独立阻断项。后端不在范围内，不声称已经发生重复消息或重复奖励。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R05 | [api_client.dart](../lib/core/network/api_client.dart) | `_request()` 第 81、109 行；`_shouldRetry()` 第 126 行 | GET、POST、PUT 和上传共享重试循环，超时、连接错误和 5xx 都可能重试，没有按操作幂等性区分。 | 网络重试必须保持数据完整性，写操作结果不明时不能当作未执行 |

默认 `maxRetries = 3`，一次调用最多尝试 4 次。若服务端已执行写入但响应丢失，客户端会再次发送：

- [message_repository.dart](../lib/features/chat/service/message_repository.dart) 第 31 行起的消息 POST；
- [game_repository.dart](../lib/features/game/service/game_repository.dart) 第 30 行起的分数 POST；
- 登录、注册及文件上传也走同一策略。

**证据边界：** 未检查后端是否有去重、唯一约束或幂等键，因此“重复写入”是条件性风险，不是已观察事实。客户端应区分安全重试和业务写入，并与后端约定幂等语义；上传重试还要考虑 FormData/流是否可重新读取。福利刮奖记录是本地存储，不把它误列为重复 HTTP 发奖。

#### 🔵 Suggestion

无独立建议项。

#### ✅ Commendable

ApiClient 统一超时、鉴权、状态码和结果类型；HTTP 与 Socket 消息共用 DTO/UI 转换。Freezed 模型比散落的动态 Map 更容易维护。不建议只为了“现代语法”把所有既有显式转换改成模式匹配。

### Concurrency & Async

#### 🔴 Critical

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R03 | [chat_controller.dart](../lib/features/chat/controller/chat_controller.dart) | `initialize()` 第 91 行；`dispose()` 第 408 行附近 | `_loadMessages()` 后未检查 `_disposed`，即使已经销毁，初始化仍会创建 Socket 和周期 Timer。此前 dispose 已执行，新增资源不会再被释放。 | 生命周期释放必须覆盖异步初始化；审查技能的资源泄漏阻断规则 |
| R04 | [profile_controller.dart](../lib/features/profile/controller/profile_controller.dart) | 第 153、174、195 行附近 | 昵称/头像操作在检查 `_disposed` 前就同步全局认证资料；图片选择完成后也可能继续启动上传。旧页面的请求结果可写入后续会话。 | 生命周期与会话身份检查；数据完整性；异步回调不得污染已切换用户 |

**R03 回归情境：** 用可控制的消息请求，启动初始化后先销毁控制器，再完成请求。`_loadMessages()` 的成功路径虽然提前返回，外层 `initialize()` 仍执行 `_connectSocket()` 和 `_startPolling()`。重写 `notifyListeners()` 只避免通知错误，不能阻止资源创建或后台请求。

**R04 回归情境：** A 用户开始昵称修改或头像上传，操作未完成时退出并登录 B 用户；A 的响应晚到，静态 AuthService 指向当前全局认证实例，可能覆盖 B 的缓存昵称/头像。只在写完后检查 `_disposed` 太晚，且仅检查页面存活也不能替代会话代次校验。应在全局状态写入前拒绝旧生命周期/旧会话结果。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R06 | [chat_controller.dart](../lib/features/chat/controller/chat_controller.dart) | 第 94、296、303、329 行附近 | Socket 连通时仍每 2 秒轮询；请求没有 in-flight 限制；轮询异常被空 catch 吞掉。 | 性能技能的重复请求检查；错误必须可诊断 |
| R08 | [login_controller.dart](../lib/features/auth/controller/login_controller.dart)、[register_controller.dart](../lib/features/auth/controller/register_controller.dart) | 第 26 行、第 23 行起 | 登录/注册方法本身没有 loading 防重入，按钮禁用并未覆盖键盘提交路径。 | Controller 并发防重；一次用户动作对应一次认证操作 |
| R10 | [video_player_screen.dart](../lib/features/video/page/video_player_screen.dart) | 第 52、63、74 行附近 | 待初始化的播放器仅保存在局部变量，成功才赋给 `_controller`；初始化失败分支没有销毁局部 controller，页面 dispose 也只能处理成员字段。 | 初始化失败和退出路径均需清理已创建的播放器资源 |
| R11 | [game_controller.dart](../lib/features/game/controller/game_controller.dart)、[game_screen.dart](../lib/features/game/page/game_screen.dart)、[main_screen.dart](../lib/features/shell/page/main_screen.dart) | Controller 第 84、237 行；View 第 46 行；Shell 第 68 行起 | IndexedStack 切 Tab 不销毁游戏，Timer/音频继续运行；仍 mounted 的 GameView 可以在别的 Tab 上弹出游戏结束对话框。 | 页面可见性与挂载状态不是同一件事；后台副作用应受当前页面状态约束 |

**影响与验证方向：**

- R06：单实例每分钟约 30 次、每小时约 1,800 次轮询请求，尚未计重试。这是由 2 秒周期推算，**不是性能实测**。响应慢于周期时会并发叠加；应明确 Socket 与 fallback 的切换条件，并保证同一时刻只有必要的轮询请求。错误可限频记录，不应无限重复 toast，也不应完全静默。
- R08：[login_screen.dart](../lib/features/auth/page/login_screen.dart) 第 232 行和 [register_screen.dart](../lib/features/auth/page/register_screen.dart) 第 190 行的 `onSubmit` 不受按钮禁用控制。连续按键盘完成可启动重叠请求；UI 的 loading 不能替代命令入口的防重。
- R10：使用无效地址或不可达视频，验证初始化失败后仍释放待初始化实例，不只验证成功播放后的 dispose。
- R11：开始游戏后切到聊天/视频，等待游戏时间结束。需要定义隐藏 Tab 时暂停还是允许继续；无论选哪种，都不应未经当前 Tab 判断把对话框盖到别的页面。

#### 🔵 Suggestion

无独立建议项。

#### ✅ Commendable

大多数 Controller 有 `_disposed` 检查；页面普遍释放文本、动画和滚动控制器；游戏常规 dispose 会取消 Timer。应补齐异步创建前后和页面隐藏后的边界，而非删除这些已有保护。

### Layout & Responsiveness

#### 🔴 Critical

没有经过设备渲染确认的独立布局阻断项。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R17 | [main_screen.dart](../lib/features/shell/page/main_screen.dart)、[AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml) | Shell 第 59 行起；Manifest 第 19 行 | 外层 Scaffold 使用 `resizeToAvoidBottomInset: false`，Activity 使用 `adjustNothing`，项目的聊天页面/输入组件又没有显式键盘 inset 补偿。 | 输入布局应适应可用窗口空间，键盘避让必须有明确负责层 |

静态配置支持“软键盘可能覆盖底部输入区”的判断；**需要 Android 设备确认最终效果**，第三方聊天组件内部行为未做运行验证。建议验证聚焦输入框后能否完整看到输入、发送和附件按钮，并让一个明确的层负责键盘避让，不要同时叠加多份 padding。

#### 🔵 Suggestion

| # | File | Location | Issue | Recommendation |
|---|------|----------|-------|----------------|
| S02 | [login_screen.dart](../lib/features/auth/page/login_screen.dart)、[register_screen.dart](../lib/features/auth/page/register_screen.dart) | 登录第 166 行附近；注册第 120 行附近 | 表单只有横向 padding，没有最大内容宽度；宽窗口下会横向拉伸。 | 若继续支持桌面/平板，限制表单最大宽度；Android 手机练习阶段可后置。 |

#### ✅ Commendable

表单有滚动容器，聊天行使用 Expanded，视频列表采用惰性构建；主题配色和组件复用已有基础。未测大字体、横屏、分屏，不声称这些场景已通过。

### Modern Dart Idioms

#### 🔴 Critical / 🟡 Warning / 🔵 Suggestion

无独立发现。`ApiResult` 使用 sealed 类型和 switch，模型使用 Freezed，上传结果使用 record，已经使用适合当前规模的现代 Dart 能力。

#### ✅ Commendable

优先维持清晰的业务语义。相比把每个 `if` 改成模式匹配，先修正可空状态清除、异步顺序和请求代次更有收益。

### Testing Quality

#### 🔴 Critical

不将缺少测试单独判为阻断，因为目标项目明确把测试设为建议项；具体已存在的运行时问题仍阻断。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R18 | [test/](../test/)，尤其 [widget_test.dart](../test/widget_test.dart) | 4 个测试文件；widget_test 第 5 行 | 当前仅有 10 个 `test()`，没有 `testWidgets()`。主要覆盖配置、缓存读取和模型转换，尚未覆盖核心状态流、页面交互及本报告异常路径。 | 测试技能；行为变更应有聚焦回归验证 |

测试不是“完全没有”：认证缓存恢复、数字 ID、消息转换和时间戳已经有覆盖。但：

- 名为 `widget_test.dart` 的文件实际上只检查配置常量，不验证 Widget；
- `message_repository_test.dart` 主要验证转换/排序，没有实际请求失败、重试或 Controller 生命周期测试；
- `auth_controller_test.dart` 使用共享 `ApiClient.instance`，后续扩展鉴权测试时容易互相改写回调和 token，应使用独立依赖并清理实例；
- 时间戳测试标题称 7 位小数，fixture 实际为 6 位；不把这条标题不准确单列为质量问题，但不能据此宣称 7 位输入已覆盖。

**优先补的测试，不追求覆盖率数字：**

1. 构造 ChatController 后认证资料变化，不出现重复 final 赋值异常。
2. 初始化请求未完成时销毁 ChatController，晚到响应不创建 Socket/Timer。
3. 福利 reset 后 `loading == false`，页面仍可操作。
4. Profile A 会话请求晚到，不能改写 B 会话。
5. 视频分类请求逆序完成，只有最新分类可以更新列表。
6. 登录/注册键盘连续提交，Repository 只调用一次。
7. AI 摘要成功后再失败，不展示旧结果冒充本次成功。

#### 🔵 Suggestion

无额外计数项；以上测试直接对应已列缺陷。

#### ✅ Commendable

已有可注入 ApiClient/Repository 的接口，适合使用简单 Fake 和可控制 Future。无需为了这些测试立即增加重型 mock 工具或覆盖率门禁。

### Code Style, Type Safety & Static Analysis

#### 🔴 Critical

`late final` 缺陷已计入 R01，不重复计数。静态分析未运行，不能给出真实诊断数量。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R19 | [chat_controller.dart](../lib/features/chat/controller/chat_controller.dart)、[login_controller.dart](../lib/features/auth/controller/login_controller.dart)、[register_controller.dart](../lib/features/auth/controller/register_controller.dart)、[profile_controller.dart](../lib/features/profile/controller/profile_controller.dart) | Chat 第 159、257、293、380 行附近；Profile 第 109、122、141、163、184、198、215 行附近 | 业务层仍直接 `debugPrint`，没有使用已有 AppLogger；ApiClient 的通用 catch 又直接将异常字符串拼入用户提示。 | 项目主规则 §6；统一且可诊断的错误输出 |

不声称这些日志已经泄露凭证；这里只确认日志入口与项目规则不一致，且技术异常和用户提示未充分分离。修复方向是保留可诊断信息、使用统一日志并做必要脱敏，而不是简单删掉所有日志。

#### 🔵 Suggestion

| # | File | Location | Issue | Recommendation |
|---|------|----------|-------|----------------|
| S03 | [analysis_options.yaml](../analysis_options.yaml) | analyzer/linter 配置 | 已有 flutter_lints 和若干显式规则，但未启用 strict casts/inference/raw-types。 | 可以逐步加强规则；先试运行并理解现有诊断，不为了“一次全绿”添加大范围 ignore 或顺手重构全库。 |

#### ✅ Commendable

命名和 feature 目录组织总体清楚，显式返回类型、final 模型和独立组件已有较好采用。没有把 import 排序、文件长度、全部 bang 操作符机械地当成运行时缺陷。

### Localization

#### 🔴 Critical

无已确认阻断项。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R14 | [welfare_tip_bubble.dart](../lib/features/welfare/widget/welfare_tip_bubble.dart)、[welfare_prize_dialog.dart](../lib/features/welfare/widget/welfare_prize_dialog.dart) | 第 38 行、第 107 行附近 | 文案直接使用 `7 - streak`；连续第 8 天后可能显示“再 −1 天”等负数提示。 | 展示值必须符合业务状态；本地化占位符不能替代状态校验 |

这不是翻译缺失，而是传给文案的数值没有处理完成周期。应明确第七天后是已达成、周期重置还是下一轮；仅取零虽然能隐藏负数，却不能自动解决奖励语义。

#### 🔵 Suggestion

无独立建议项。

#### ✅ Commendable

两份 ARB 有 **175 个一致的消息 key**，占位符声明和类型匹配，未发现重复 key。全局 delegates 与 supportedLocales 已配置。当前 locale 固定中文是产品选择，不擅自判为 bug；未验证生成代码是否与源完全同步。

### Security & Data Handling

#### 🔴 Critical / 🟡 Warning

没有额外计数项。跨会话资料污染已计入 R04。此次并非后端或专项漏洞审计，不声称系统没有安全问题。

#### 🔵 Suggestion

| # | File | Location | Issue | Recommendation |
|---|------|----------|-------|----------------|
| S04 | [auth_controller.dart](../lib/core/state/auth_controller.dart) | 第 64 行起的认证持久化 | token 当前保存在 SharedPreferences，项目规则也明确承认这一现状。 | 如果计划实际发布或接入真实账号，迁移到适合目标平台的安全存储，并设计 token 有效期、退出清理和迁移策略；练手阶段不是强行套用别项目规则的理由。 |

#### ✅ Commendable

默认 API 地址为 HTTPS，Authorization 在 ApiClient 集中注入；签名材料通过 secrets/properties 提供且敏感文件被忽略。没有将读取到的配置或凭证复制到本报告。

**平台关联待验证：** [notification_service.dart](../lib/core/notification/notification_service.dart) 第 9 行起只初始化 Android 设置，且在 `runApp` 前等待。若要宣称 iOS/桌面/Web 可运行，需要分别验证通知插件初始化/降级路径；当前项目以 Android 为主，不将未承诺平台强行列为发布阻断。

### Package & Dependency Management

#### 🔴 Critical

无已通过编译结果确认的构建阻断项；Q01 单独待验证。

#### 🟡 Warning

| # | File | Location | Issue | Guideline Violated |
|---|------|----------|-------|--------------------|
| R21 | [build_android_release.yml](../.github/workflows/build_android_release.yml) | 第 4、55、64 行附近 | 允许手动 dispatch，但文件名和发布步骤默认 ref 是 tag；带 `/` 的分支名还可能进入目标文件路径。 | 发布流程输入必须满足文件名与 Release tag 契约 |
| R22 | [build.gradle.kts](../android/app/build.gradle.kts) | 第 54 行起 | release 在缺少签名配置时回退到 debug signing，构建名为 release 的 APK 未必拥有正式签名身份。 | 发布签名应明确失败，不应静默降级 |
| R23 | [lint.yml](../.github/workflows/lint.yml)、[build_android_release.yml](../.github/workflows/build_android_release.yml) | lint 第 3、26 行；release 第 47 行起 | 活跃 CI 没有 PR 验证触发，也没有运行项目文档要求的 debug APK 门禁；analysis 还放宽 info 失败策略。 | 项目主规则 §8；验证政策与实际 CI 一致 |

- R21：在普通分支手动执行 release workflow，不等同于推送 `v*` tag。应明确要求 tag 输入，或将普通分支构建与发布 Release 分开。文件名应独立处理非法路径字符。
- R22：已启用的 release workflow 会检查签名 secrets，因此不说正常 CI 必然使用 debug key；风险主要是 CI 之外的 release 构建与静默 fallback。
- R23：release APK 构建有价值，但不能写成已执行 `flutter build apk --debug`。若希望修改项目门禁，应同步文档，而不是让两套规则长期不一致。

#### 🔵 Suggestion

无额外计数项。不基于“有更新版本”直接要求升级全部依赖，也没有做远程包可用性或漏洞查询。

#### ✅ Commendable

依赖版本约束普遍使用 caret，存在 lockfile；发布工作流已有签名材料处理。资源检查确认运行时引用的 assets 存在且被声明覆盖，11 个 Lottie JSON 可解析且没有外部图片依赖。启动图 PNG 是生成输入，不误判为未登记的运行时资源。

**Q01 — ⚠️ Verify：Android Kotlin 插件应用状态**

关联 [app/build.gradle.kts](../android/app/build.gradle.kts) 第 4 行起和第 63 行附近、[gradle.properties](../android/gradle.properties) 第 5 行、[settings.gradle.kts](../android/settings.gradle.kts) 第 26 行。
静态检查发现：应用脚本使用 `kotlin` 配置，但未显式应用 Kotlin Android 插件；设置脚本的 `apply false` 不等于应用到 app，且 built-in Kotlin 被关闭。
若没有 Flutter/约定插件替 app 应用 Kotlin，该配置会在 Android Gradle 配置阶段失败。**尚未取得当前 SDK 插件实现和编译输出，故列为疑似构建阻断，不计入确认问题。**
后续应首先用项目规定的 debug APK 构建验证这一点，不在审查阶段擅自修改 Gradle。

**Android 通知权限 — 已确认配置缺口，平台结果待验证**

[AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml) 第 5 行声明了 `POST_NOTIFICATIONS`，但 [GameMainActivity.java](../android/app/src/main/java/com/sjh/chatfront/GameMainActivity.java) 第 15 行起只注册音频能力；Dart 通知初始化也未请求权限。
若实际 targetSdk 为 API 33+，Android 13+ 全新安装且未授予权限时，创建通知 channel 本身不会授权，聊天通知不能按普通授权路径展示。
targetSdk 委托 `flutter.targetSdkVersion`，本次未解析出实际数值；应在目标设备验证权限申请、拒绝与设置恢复流程。本项保留条件，不作为已实测“通知完全不能用”的结论，也不额外计入 19 项警告。

### Navigation & Routing

#### 🔴 Critical / 🟡 Warning

没有在已读内部调用链中确认必然触发的独立导航缺陷。隐藏游戏弹窗已计入 R11。

#### 🔵 Suggestion

| # | File | Location | Issue | Recommendation |
|---|------|----------|-------|----------------|
| S05 | [main.dart](../lib/main.dart) | 第 54、61、67 行 | 路由参数直接 `as` 转换；当前已读内部调用方提供相应参数，但错误入口或后续 deep link 会直接抛类型错误。 | 在路由边界校验参数并给出明确错误/拒绝语义；不要返回空 userId 伪装成功，也不要据此声称当前所有导航都会崩溃。 |

#### ✅ Commendable

路由名集中在 AppRoutes，登录过期使用全局导航，普通 Widget 使用上下文导航。未使用的 `videoFeed` 常量不等于当前已有一条被用户访问的坏路由，不单独制造缺陷。

---

## File-by-File Summary

下表列出全部 109 个已读手写 Dart 文件。Issues 表示该文件关联的唯一 R/S 编号数量；一个跨文件问题可能出现在多行，**不能把本表行数相加当作问题总数**。“未发现独立问题”不代表经过运行测试。层分类采用本项目 feature + core + uikit 的实际结构。

### 应用、core 与兼容层（25）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [main.dart](../lib/main.dart) | App | 入口/DI/路由 | 1（S05） | 🔵 |
| [config.dart](../lib/config.dart) | Compatibility | 配置导出 | 0 | 未发现独立问题 |
| [app_config.dart](../lib/core/config/app_config.dart) | Infrastructure | 配置 | 0 | 未发现独立问题 |
| [app_l10n.dart](../lib/core/localization/app_l10n.dart) | Infrastructure | 本地化桥接 | 0 | 未发现独立问题 |
| [api_client.dart](../lib/core/network/api_client.dart) | Infrastructure | HTTP | 2（R05/R19） | 🟡 |
| [api_result.dart](../lib/core/network/api_result.dart) | Infrastructure | 结果类型 | 0 | 未发现独立问题 |
| [auth_state.dart](../lib/core/network/auth_state.dart) | Infrastructure | 鉴权载体 | 0 | 未发现独立问题 |
| [unauthorized_exception.dart](../lib/core/network/unauthorized_exception.dart) | Infrastructure | 异常 | 0 | 未发现独立问题 |
| [notification_service.dart](../lib/core/notification/notification_service.dart) | Infrastructure | 通知 | 0；平台待验证项 | ⚠️ |
| [app_routes.dart](../lib/core/router/app_routes.dart) | Infrastructure | 路由定义 | 0 | 未发现独立问题 |
| [auth_controller.dart](../lib/core/state/auth_controller.dart) | Infrastructure | 认证状态 | 1（S04）；R01/R04 触发链 | 🔵 |
| [auth_result.dart](../lib/core/state/auth_result.dart) | Infrastructure | 认证结果 | 0 | 未发现独立问题 |
| [preferences_store.dart](../lib/core/storage/preferences_store.dart) | Infrastructure | 存储 | 0 | 未发现独立问题 |
| [app_logger.dart](../lib/core/utils/app_logger.dart) | Infrastructure | 日志 | 0 | 未发现独立问题 |
| [debouncer.dart](../lib/core/utils/debouncer.dart) | Infrastructure | 防抖 | 0 | 未发现独立问题 |
| [screens/chat_screen.dart](../lib/screens/chat_screen.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [screens/game_screen.dart](../lib/screens/game_screen.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [screens/login_screen.dart](../lib/screens/login_screen.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [screens/main_screen.dart](../lib/screens/main_screen.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [screens/profile_screen.dart](../lib/screens/profile_screen.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [screens/register_screen.dart](../lib/screens/register_screen.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [screens/welfare_screen.dart](../lib/screens/welfare_screen.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [services/auth_service.dart](../lib/services/auth_service.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [services/game_audio.dart](../lib/services/game_audio.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |
| [services/notification_service.dart](../lib/services/notification_service.dart) | Compatibility | 导出 | 0 | 未发现独立问题 |

### Auth 与 Chat（16）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [login_controller.dart](../lib/features/auth/controller/login_controller.dart) | UI Logic | Controller | 2（R08/R19） | 🟡 |
| [register_controller.dart](../lib/features/auth/controller/register_controller.dart) | UI Logic | Controller | 2（R08/R19） | 🟡 |
| [login_state.dart](../lib/features/auth/model/login_state.dart) | UI Logic | State | 0 | 未发现独立问题 |
| [register_state.dart](../lib/features/auth/model/register_state.dart) | UI Logic | State | 0 | 未发现独立问题 |
| [login_screen.dart](../lib/features/auth/page/login_screen.dart) | UI | Page | 2（R08/S02） | 🟡 |
| [register_screen.dart](../lib/features/auth/page/register_screen.dart) | UI | Page | 2（R08/S02） | 🟡 |
| [auth_repository.dart](../lib/features/auth/service/auth_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [auth_service.dart](../lib/features/auth/service/auth_service.dart) | Data | 兼容门面 | 0；R04/R20 调用链 | — |
| [chat_controller.dart](../lib/features/chat/controller/chat_controller.dart) | UI Logic | Controller | 5（R01/R03/R06/R07/R19） | 🔴 |
| [chat_insight.dart](../lib/features/chat/model/chat_insight.dart) | Data | Model | 0 | 未发现独立问题 |
| [chat_state.dart](../lib/features/chat/model/chat_state.dart) | UI Logic | State | 1（R07） | 🟡 |
| [chat_screen.dart](../lib/features/chat/page/chat_screen.dart) | UI | Page | 2（R07/R17） | 🟡 |
| [chat_insight_repository.dart](../lib/features/chat/service/chat_insight_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [chat_repository.dart](../lib/features/chat/service/chat_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [message_repository.dart](../lib/features/chat/service/message_repository.dart) | Data | Repository | 0；R05 写入场景 | — |
| [chat_composer.dart](../lib/features/chat/widget/chat_composer.dart) | UI | Widget | 1（R17） | 🟡 |

### Game（12）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [game_controller.dart](../lib/features/game/controller/game_controller.dart) | UI Logic | Controller | 1（R11） | 🟡 |
| [leaderboard_controller.dart](../lib/features/game/controller/leaderboard_controller.dart) | UI Logic | Controller | 0 | 未发现独立问题 |
| [game_state.dart](../lib/features/game/model/game_state.dart) | UI Logic | State | 0 | 未发现独立问题 |
| [leaderboard_state.dart](../lib/features/game/model/leaderboard_state.dart) | UI Logic | State | 0 | 未发现独立问题 |
| [game_screen.dart](../lib/features/game/page/game_screen.dart) | UI | Page | 1（R11） | 🟡 |
| [game_audio.dart](../lib/features/game/service/game_audio.dart) | Infrastructure | 音频封装 | 0 | 未发现独立问题 |
| [game_repository.dart](../lib/features/game/service/game_repository.dart) | Data | Repository | 0；R05 写入场景 | — |
| [leaderboard_repository.dart](../lib/features/game/service/leaderboard_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [game_cell.dart](../lib/features/game/widget/game_cell.dart) | UI | Widget | 0 | 未发现独立问题 |
| [game_header.dart](../lib/features/game/widget/game_header.dart) | UI | Widget | 0 | 未发现独立问题 |
| [leaderboard_dialog.dart](../lib/features/game/widget/leaderboard_dialog.dart) | UI | Widget | 0 | 未发现独立问题 |
| [leaderboard_row.dart](../lib/features/game/widget/leaderboard_row.dart) | UI | Widget | 0 | 未发现独立问题 |

### Profile 与 Shell（14）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [profile_controller.dart](../lib/features/profile/controller/profile_controller.dart) | UI Logic | Controller | 5（R04/R15/R16/R19/R20） | 🔴 |
| [app_notification.dart](../lib/features/profile/model/app_notification.dart) | Data | Model | 0 | 未发现独立问题 |
| [profile_state.dart](../lib/features/profile/model/profile_state.dart) | UI Logic | State | 0 | 未发现独立问题 |
| [profile_stats.dart](../lib/features/profile/model/profile_stats.dart) | Data | Model | 0 | 未发现独立问题 |
| [profile_screen.dart](../lib/features/profile/page/profile_screen.dart) | UI | Page | 2（R04/R16） | 🔴 |
| [notification_repository.dart](../lib/features/profile/service/notification_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [profile_repository.dart](../lib/features/profile/service/profile_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [profile_stats_repository.dart](../lib/features/profile/service/profile_stats_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [profile_header.dart](../lib/features/profile/widget/profile_header.dart) | UI | Widget | 0 | 未发现独立问题 |
| [profile_row.dart](../lib/features/profile/widget/profile_row.dart) | UI | Widget | 0 | 未发现独立问题 |
| [shell_controller.dart](../lib/features/shell/controller/shell_controller.dart) | UI Logic | Controller | 0 | 未发现独立问题 |
| [shell_state.dart](../lib/features/shell/model/shell_state.dart) | UI Logic | State | 0 | 未发现独立问题 |
| [main_screen.dart](../lib/features/shell/page/main_screen.dart) | App Composition | Page | 3（R11/R17/S01） | 🟡 |
| [shell_navigation.dart](../lib/features/shell/widget/shell_navigation.dart) | UI | Widget | 0 | 未发现独立问题 |

### Video（7）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [video_feed_controller.dart](../lib/features/video/controller/video_feed_controller.dart) | UI Logic | Controller | 1（R09） | 🟡 |
| [video_feed_state.dart](../lib/features/video/model/video_feed_state.dart) | UI Logic | State | 0 | 未发现独立问题 |
| [video_item.dart](../lib/features/video/model/video_item.dart) | Data | Model | 0 | 未发现独立问题 |
| [video_feed_screen.dart](../lib/features/video/page/video_feed_screen.dart) | UI | Page | 2（R09/S06） | 🟡 |
| [video_player_screen.dart](../lib/features/video/page/video_player_screen.dart) | UI | Page | 1（R10） | 🟡 |
| [video_repository.dart](../lib/features/video/service/video_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [video_card.dart](../lib/features/video/widget/video_card.dart) | UI | Widget | 0 | 未发现独立问题 |

### Welfare（12）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [welfare_controller.dart](../lib/features/welfare/controller/welfare_controller.dart) | UI Logic | Controller | 3（R02/R12/R13） | 🔴 |
| [welfare_state.dart](../lib/features/welfare/model/welfare_state.dart) | UI Logic | State | 1（R02） | 🔴 |
| [welfare_task.dart](../lib/features/welfare/model/welfare_task.dart) | Data | Model | 0 | 未发现独立问题 |
| [welfare_screen.dart](../lib/features/welfare/page/welfare_screen.dart) | UI | Page | 2（R02/R12） | 🔴 |
| [welfare_repository.dart](../lib/features/welfare/service/welfare_repository.dart) | Data | Repository | 0 | 未发现独立问题 |
| [welfare_task_repository.dart](../lib/features/welfare/service/welfare_task_repository.dart) | Data | Repository | 0；R12 功能缺口 | — |
| [welfare_coin.dart](../lib/features/welfare/widget/welfare_coin.dart) | UI | Widget | 0 | 未发现独立问题 |
| [welfare_prize_dialog.dart](../lib/features/welfare/widget/welfare_prize_dialog.dart) | UI | Widget | 1（R14） | 🟡 |
| [welfare_prize_preview.dart](../lib/features/welfare/widget/welfare_prize_preview.dart) | UI | Widget | 0 | 未发现独立问题 |
| [welfare_records_dialog.dart](../lib/features/welfare/widget/welfare_records_dialog.dart) | UI | Widget | 0 | 未发现独立问题 |
| [welfare_tip_bubble.dart](../lib/features/welfare/widget/welfare_tip_bubble.dart) | UI | Widget | 1（R14） | 🟡 |
| [welfare_widgets.dart](../lib/features/welfare/widget/welfare_widgets.dart) | UI | 导出集合 | 0 | 未发现独立问题 |

### UIKit、模型与工具（19）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [app_color_set.dart](../lib/uikit/theme/app_color_set.dart) | Design System | Token | 0 | 未发现独立问题 |
| [app_colors.dart](../lib/uikit/theme/app_colors.dart) | Design System | 颜色映射 | 0 | 未发现独立问题 |
| [app_font_set.dart](../lib/uikit/theme/app_font_set.dart) | Design System | 字体 Token | 0 | 未发现独立问题 |
| [app_palette.dart](../lib/uikit/theme/app_palette.dart) | Design System | 调色板 | 0 | 未发现独立问题 |
| [app_shape_set.dart](../lib/uikit/theme/app_shape_set.dart) | Design System | 形状 Token | 0 | 未发现独立问题 |
| [app_spacing.dart](../lib/uikit/theme/app_spacing.dart) | Design System | 间距 | 0 | 未发现独立问题 |
| [app_theme.dart](../lib/uikit/theme/app_theme.dart) | Design System | 主题接口 | 0 | 未发现独立问题 |
| [app_theme_controller.dart](../lib/uikit/theme/app_theme_controller.dart) | Design System | Controller | 0 | 未发现独立问题 |
| [app_theme_scope.dart](../lib/uikit/theme/app_theme_scope.dart) | Design System | Scope/访问器 | 0 | 未发现独立问题 |
| [app_typography.dart](../lib/uikit/theme/app_typography.dart) | Design System | 排版 | 0 | 未发现独立问题 |
| [app_badge.dart](../lib/uikit/widgets/app_badge.dart) | Design System | Widget | 0 | 未发现独立问题 |
| [app_button.dart](../lib/uikit/widgets/app_button.dart) | Design System | Widget | 0 | 未发现独立问题 |
| [app_card.dart](../lib/uikit/widgets/app_card.dart) | Design System | Widget | 0 | 未发现独立问题 |
| [app_stat_tile.dart](../lib/uikit/widgets/app_stat_tile.dart) | Design System | Widget | 0 | 未发现独立问题 |
| [error_state.dart](../lib/uikit/widgets/error_state.dart) | Design System | Widget | 0 | 未发现独立问题 |
| [chat_message.dart](../lib/models/chat_message.dart) | Data | DTO 源 | 0 | 未发现独立问题 |
| [game_score.dart](../lib/models/game_score.dart) | Data | Model 源 | 0 | 未发现独立问题 |
| [user_model.dart](../lib/models/user_model.dart) | Data | Model 源 | 0 | 未发现独立问题 |
| [lottie_helper.dart](../lib/utils/lottie_helper.dart) | UI Utility | 动画封装 | 0 | 未发现独立问题 |

### Test（4）

| File | Layer | Type | Issues | Top Severity |
|------|-------|------|--------|--------------|
| [auth_controller_test.dart](../test/auth_controller_test.dart) | Test | 认证缓存测试 | 1（R18） | 🟡 |
| [message_repository_test.dart](../test/message_repository_test.dart) | Test | 消息转换测试 | 1（R18） | 🟡 |
| [model_serialization_test.dart](../test/model_serialization_test.dart) | Test | 模型测试 | 1（R18） | 🟡 |
| [widget_test.dart](../test/widget_test.dart) | Test | 配置测试 | 1（R18） | 🟡 |

附加配置发现：Android Manifest 关联 R17/通知待验证项；app Gradle 关联 R22/Q01；两个活跃 workflow 关联 R21/R23；analysis_options 关联 S03。禁用 workflow 不作为当前执行路径计入问题。

---

## Overall Assessment

### Key Strengths

- **有可维护的基础结构。** Provider、Repository、统一 ApiResult、Freezed 及兼容导出让修复可以局部完成，不必重写项目。
- **设计系统和资源落地较完整。** 主题 Token、通用组件、中英文 ARB、本地 Lottie 与资源声明均已形成闭环。
- **已有异步和清理意识。** 常规 dispose、部分防重、失败状态不是空白，问题集中在晚到响应、页面可见性和边界转换。
- **具备发布流程雏形。** 正式包名、签名 secrets 和 tag Release 都已规划；下一步是让失败明确且验证政策一致。

### Key Risks

- **稳定性边界缺失：** late final 重赋值、销毁后创建资源、跨会话晚到响应，是最先要修的三类问题。
- **界面与业务事实不一致：** 福利 reset spinner、任务“假成功”、旧摘要、错误分类内容容易让使用者误判操作结果。
- **异步顺序影响展示：** 视频分类、个人分数、通知刷新和隐藏游戏没有明确的协调策略。
- **验证没有覆盖主流程：** 当前测试只能证明少量模型/配置行为，不能证明聊天、登录、福利和视频可稳定使用。

### Verdict

**不建议推倒重来，也不建议现在继续堆功能。** 这个练手项目最有价值的下一阶段，是把“正常情况下能跑”提升为“失败、返回、切页和切账号时也正确”。按以下顺序推进即可：

| 顺序 | 范围 | 验收标准 |
|------|------|----------|
| 1 | R01、R02、R03、R04 | 认证资料更新不抛异常；福利 reset 可继续操作；销毁后没有新资源；A 会话晚到结果不改 B 资料 |
| 2 | Q01、R17、通知权限待验证项 | 实际 Android debug 构建通过；键盘不挡输入操作；Android 13+ 权限授予/拒绝行为明确 |
| 3 | R05、R06、R08、R09、R10、R11 | 写重试有业务语义；轮询不无界叠加；认证防重；分类只接纳最新结果；播放器失败释放；隐藏游戏不抢弹窗 |
| 4 | R07、R12、R13、R14、R15、R16 | 不展示旧摘要冒充成功；领取是真操作或明确不可用；日期和成绩数据可刷新；周期文案无负值 |
| 5 | R18、R19、R20、R21、R22、R23 | 关键缺陷有测试；日志/依赖边界合规；PR/发布验证与文档一致；错误签名和错误 ref 明确失败 |
| 6 | S01–S06 | 按是否实际发布、支持宽屏、启用搜索等目标选择性处理，不把可选项变成无谓重构 |

后续实施时，应执行并记录本项目自己的 `flutter analyze`、`flutter build apk --debug`，以及针对修复的聚焦测试。本报告不代替这些验证，也不代替后端审查。

**Blocking issues**: **4**  
**Non-blocking issues**: **19**  
**Suggestions**: **6**  
**Unverified items**: Android Kotlin 插件实际应用、通知权限在有效 targetSdk 下的行为、设备布局与非 Android 启动路径、后端契约/幂等与实际发奖。
