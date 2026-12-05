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

# 2. 启动后端（Java 21 + Spring Boot，端口仍为 3000）

```powershell
cd D:\WorkSpace\Flutter\chat\chat-backend-java
mvn clean package
java -jar chat-server\target\chat-server-1.0.0.jar
```

开发模式可直接运行：

```powershell
mvn spring-boot:run -pl chat-server
```

数据库连接、JWT 密钥、上传目录可通过 `DB_URL`、`DB_USER`、`DB_PASSWORD`、`JWT_SECRET`、`UPLOAD_DIR` 环境变量覆盖。本机 PostgreSQL 默认用户/密码为 `postgres` / `postgres`，`DB_URL` 默认为 `jdbc:postgresql://localhost:5432/chat_app`，无需额外设置。

注意：旧的 Node.js 后端如果还占用 3000 端口，Java 后端会因为端口冲突启动失败。先停掉旧进程，或临时用 `SERVER_PORT=3001` 启动验证。

# 3. 启动 ngrok（固定域名，不会变）

```powershell
ngrok http --domain=sharpener-hydrated-mammogram.ngrok-free.dev 3000
```

# 4. 启动前端（config.dart 不用改，直接 run）

```powershell
cd D:\WorkSpace\Flutter\chat\chat-front
flutter run
```

# 5. 说明

后端已从 Node.js/Express/MySQL 重构为 Java Spring Boot/PostgreSQL，API 路径、状态码与响应字段保持不变，前端无需修改。原 Node.js 后端 `chat-backend` 仅作对照保留，不再需要启动 MySQL。

详细配置、API 对照表与历史数据迁移步骤见 `D:\WorkSpace\Flutter\chat\chat-backend-java\README.md`，后端仓库地址：https://github.com/Anpanman2001/chat-backend 。

# 6. TODO

rules tests
