# 0. 一键启动（推荐）

`script/start-all.ps1` 会依次启动 PostgreSQL、6 个后端服务，建立 `adb reverse`，再启动 Flutter 前端：

```powershell
powershell -ExecutionPolicy Bypass -File D:\WorkSpace\Flutter\chat\chat-front\script\start-all.ps1
```

可选参数：

| 参数 | 作用 |
| --- | --- |
| `-SkipFrontend` | 只启动数据库和后端，前端自行用 IDE / 命令行启动 |
| `-RebuildBackend` | 强制重新编译后端 jar（默认 jar 已存在时跳过） |
| `-Device emulator-5554` | 指定 Flutter 目标设备 |
| `-BaseUrl http://localhost:3000` | 前端 API 地址，默认 `http://localhost:3000` |

脚本会自动探测 ffmpeg（先 PATH，再 Python `imageio_ffmpeg`）并通过 `VIDEO_FFMPEG_PATH` 传给视频服务；上传的分片 MP4 会被重封装成可拖动进度条的标准 MP4。

下面 1–4 节是手动启动方式，仅在需要单独控制某个服务时使用。

# 1. 启动 PostgreSQL

本机安装的是绿色版 PostgreSQL 17.12，目录 `E:\SDK\PostgreSQL`。数据库 `chat_app` 已创建，表由后端 Flyway 自动创建。

```powershell
E:\SDK\PostgreSQL\bin\pg_ctl.exe -D E:\SDK\PostgreSQL\data -l E:\SDK\PostgreSQL\logs\postgres.log start
```

查看状态 / 停止：

```powershell
E:\SDK\PostgreSQL\bin\pg_ctl.exe -D E:\SDK\PostgreSQL\data status
E:\SDK\PostgreSQL\bin\pg_ctl.exe -D E:\SDK\PostgreSQL\data stop
```

# 2. 启动后端（Java 21 + Spring Boot 微服务，端口仍为 3000）

后端已拆为微服务架构：Spring Cloud Gateway（3000 统一入口）+ 5 个业务服务。前端仍只连 `http://localhost:3000`，无需改动。

```powershell
Set-Location 'D:\WorkSpace\Flutter\chat\chat-backend-java'
mvn clean package -DskipTests
```

启动 6 个服务：打开 6 个 PowerShell 窗口，每个窗口都先执行：

```powershell
Set-Location 'D:\WorkSpace\Flutter\chat\chat-backend-java'
```

再分别启动一个服务（每个命令会占住窗口，不要在同一窗口顺序执行）：

```powershell
E:\env\java\bin\java.exe -jar chat-auth-service\target\chat-auth-service-1.0.0.jar      # 3001 认证 + 内部用户 API
E:\env\java\bin\java.exe -jar chat-user-service\target\chat-user-service-1.0.0.jar     # 3002 用户资料
E:\env\java\bin\java.exe -jar chat-message-service\target\chat-message-service-1.0.0.jar # 3003 消息 + Socket.IO
E:\env\java\bin\java.exe -jar chat-game-service\target\chat-game-service-1.0.0.jar     # 3004 游戏分数
E:\env\java\bin\java.exe -jar chat-video-service\target\chat-video-service-1.0.0.jar   # 3005 视频 Feed/播放/上传
E:\env\java\bin\java.exe -jar chat-gateway\target\chat-gateway-1.0.0.jar               # 3000 统一入口
```

> 注意：不要直接用 PATH 里的 `java`。当前环境的 `PATH` 可能指向另一个 JDK，会出现命令瞬间返回提示符、服务实际没启动的情况。请统一使用 `E:\env\java\bin\java.exe`。正常启动约 12 秒后会输出 Spring Boot 日志和 `Started ...Application`，窗口保持不关闭即表示服务在运行。

开发模式可用 `mvn spring-boot:run -pl chat-auth-service` 等分别启动。

模块结构：`chat-api`（DTO 契约 + `UserFeignClient`）、`chat-common`（异常/JWT 基础设施）、`chat-gateway`、`chat-auth-service`、`chat-user-service`、`chat-message-service`、`chat-game-service`、`chat-video-service`。user/message/game 通过 Feign 调用 auth 服务的 `/internal/users/**`，网关按路径分发，前端 API 路径不变。接口文档见 `http://localhost:3000/swagger-ui.html`。

数据库连接、JWT 密钥、上传目录、Feign 目标地址可通过 `DB_URL`、`DB_USER`、`DB_PASSWORD`、`JWT_SECRET`、`UPLOAD_DIR`、`AUTH_SERVICE_URL` 环境变量覆盖。JWT 密钥各服务必须一致。本机 PostgreSQL 默认用户/密码为 `postgres` / `postgres`，`DB_URL` 默认为 `jdbc:postgresql://localhost:5432/chat_app`，无需额外设置。Flyway 仅在 auth 服务开启，启动时建全部表。

注意：旧的 Node.js 后端如果还占用 3000 端口，网关会因为端口冲突启动失败。先停掉旧进程，或临时改网关端口验证。

后端状态自检（6 个端口都应处于监听，网关静态封面应返回 200）：

```powershell
Get-NetTCPConnection -State Listen |
  Where-Object { $_.LocalPort -ge 3000 -and $_.LocalPort -le 3005 } |
  Select-Object LocalPort, OwningProcess

Invoke-WebRequest http://localhost:3000/videos/covers/cover-1.png
```

在 Android 模拟器内验证网关可达：

```powershell
adb shell nc -z -w 3 10.0.2.2 3000
if ($LASTEXITCODE -eq 0) { Write-Output 'OK' } else { Write-Output 'FAIL' }
```

如果 `3000` 不通，先检查网关进程；如果 `3001–3005` 缺失，说明对应微服务未启动。

# 3. 启动 ngrok（可选；仅真机跨网络或外部访问时需要，本地开发可跳过）

```powershell
ngrok http --domain=sharpener-hydrated-mammogram.ngrok-free.dev 3000
```

# 4. 启动前端

默认 `APP_BASE_URL` 为 `http://localhost:3000`（见 `lib/core/config/app_config.dart`），桌面/Web 可直接运行：

```powershell
Set-Location 'D:\WorkSpace\Flutter\chat\chat-front'
flutter run
```

Android 模拟器/真机要用 `localhost` 访问宿主机后端时，必须先建立端口转发（`start-all.ps1` 已自动处理，手动启动时执行）：

```powershell
adb reverse tcp:3000 tcp:3000
flutter run -d emulator-5554 --dart-define=APP_BASE_URL=http://localhost:3000
```

不想用 `adb reverse` 时，模拟器可改用 `10.0.2.2`：

```powershell
flutter run -d emulator-5554 --dart-define=APP_BASE_URL=http://10.0.2.2:3000
```

> 重要：Android Studio 的 Run/Debug 按钮不会带 `--dart-define`，App 会使用默认 `http://localhost:3000`；模拟器上若未建立 `adb reverse`，会出现后端已启动但页面一直 loading。可在运行配置的 `Additional arguments` 中加入：
>
> ```text
> -d emulator-5554 --dart-define=APP_BASE_URL=http://10.0.2.2:3000
> ```
>
> 或统一改用命令行 / 第 0 节的一键脚本。切换地址后必须热重启（`R`）或重新启动 App，`dart-define` 是编译期注入，热重载不会生效。

Android 真机请改成电脑在同一局域网的 IP，例如：

```powershell
flutter run --dart-define=APP_BASE_URL=http://192.168.1.10:3000
```

`config.dart` 无需手改，所有地址都通过 `--dart-define=APP_BASE_URL=...` 注入。

# 5. 说明

后端已从 Node.js/Express/MySQL 重构为 Java Spring Boot/PostgreSQL，API 路径、状态码与响应字段保持不变，前端无需修改。原 Node.js 后端 `chat-backend` 仅作对照保留，不再需要启动 MySQL。

UI 已改为深紫品牌色（主色 `#6D28D9`，ForUI 使用 `FThemes.violet`），统一由 `lib/uikit/theme/` 的语义 Token 驱动。新增统一组件 `AppCard`、`AppButton`、`AppStatTile`、`AppBadge`，登录/注册/聊天/个人中心/游戏/福利页均已卡片化。新增模块：成就等级与主题中心、聊天快捷回复、AI 消息速览与会话列表、福利任务闭环、通知与排名徽标。所有 Lottie 动画已本地化到 `assets/lottie/`，不再依赖远程 CDN。主导航现为 4 Tab（聊天/游戏/视频/我的），福利改为“我的页”Bento 卡片入口 + 二级页 `/welfare`。视频 Tab 为类 B 站双列信息流，支持分类切换与二级播放页 `/video-player`。

新增后端接口（前端已接入）：`GET /api/messages/ai-summary`、`GET /api/messages/sessions`、`GET /api/game/stats`、`GET /api/welfare/tasks`、`GET /api/user/notifications`。

详细配置、API 对照表与历史数据迁移步骤见 `D:\WorkSpace\Flutter\chat\chat-backend-java\README.md`，后端仓库地址：https://github.com/Anpanman2001/chat-backend 。

# 6. 打包发布（Android）

应用正式包名：`com.sjh.chatfront`（发布后不可更改）。

CI 自动打包：推送 `v*` tag（PowerShell 可执行 `git tag v1.0.2; if ($LASTEXITCODE -eq 0) { git push origin v1.0.2 }`）触发 `build-android-release` workflow，从 GitHub Secrets 读取 Android 签名密钥，构建正式 APK 并挂载到对应 tag 的 Release 页面，同时上传为 Actions artifact。国内应用市场从 Release 页面下载 APK 后手动上传。

需要的 GitHub Secrets（仓库 Settings → Secrets and variables → Actions）：

| Secret | 说明 |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | `upload-keystore.jks` 的 base64 文本 |
| `ANDROID_KEYSTORE_PASSWORD` | keystore 密码 |
| `ANDROID_KEY_ALIAS` | 密钥别名（`upload`） |
| `ANDROID_KEY_PASSWORD` | 密钥密码 |

签名密钥文件 `upload-keystore.jks` 必须本地妥善备份，丢失后无法为已发布应用提供更新。

# 7. CI 说明

| workflow | 触发 | 用途 |
| --- | --- | --- |
| `lint.yml` | push / PR 到 main、dev + 手动 | 静态分析与 Debug APK 构建门禁 |
| `build_android_release.yml` | `v*` tag + 手动 | 正式签名 APK 打包并发布到 Release |

`lint.yml` 的门禁步骤：

1. `flutter pub get`（失败重试 3 次，应对镜像源偶发 502）。
2. `flutter analyze --no-fatal-infos`：Flutter SDK 弃用类 info 不阻断构建，warning/error 仍会失败。
3. `flutter build apk --debug --android-skip-build-dependency-validation`：CI 上的 Flutter stable 版本较新，跳过 AGP 版本校验以兼容项目现有 Gradle 配置（失败同样重试 3 次）。
4. 构建前临时把 `android/gradle.properties` 的 JVM 堆调到 `-Xmx4G`、Metaspace `1G`，避免 runner 上 Gradle 内存溢出；该调整只在 CI runner 生效，不写入仓库文件。

本地提交前请执行同样的门禁：`flutter analyze` 与 `flutter build apk --debug`，两者都通过后再提 PR。

# 8. TODO

rules tests
