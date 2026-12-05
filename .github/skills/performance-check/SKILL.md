---
name: performance-check
description: chatfront 性能与安全检查技能。改动涉及列表/动画/绘制、页面构建、网络/缓存或敏感数据，或用户要求性能/安全体检时使用。检测内存泄漏、卡顿、过度重建、启动耗时与数据安全。
---

# chatfront 性能与安全检查

## 性能

- 检查 `ChangeNotifier` 作用域和 `Consumer` / `Selector` 粒度，避免整页无关重建。
- 检查 `build` 中的大对象分配、同步 IO、JSON 解析和副作用。
- 列表使用惰性构建（`ListView.builder` 等）；`CustomPainter` 的 `shouldRepaint` 必须准确。
- 视频、动画、`Timer`、`Stream`、Observer、Listener 和各类 Controller 必须在 `dispose` 中释放。
- 防止重复网络请求和重复埋点；缓存 JSON 解析避免阻塞首帧。
- 启动路径只执行必要初始化，避免在 `main` 串行等待非首屏能力。

## 安全

- token 不得写入日志或明文输出；日志不得包含凭证、验证码或完整个人数据。
- Release 不得绕过 TLS 证书校验或保留调试代理配置。
- 路由参数和动态 JSON 在边界处做类型与空值校验。
- 页面回调检查生命周期（`mounted`）、重复调用和导航栈状态。

## 输出

按致命、警告、建议列出文件与行号，并说明可测量影响。完成前执行：

```bash
flutter analyze
flutter build apk --debug
```
