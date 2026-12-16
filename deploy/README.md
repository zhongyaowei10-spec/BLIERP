# jshERP 本地开发

用 IDEA 打开包含 `.run`、`deploy`、`jshERP-boot`、`jshERP-web` 的项目根目录。开发模式下只有 MySQL 和 Redis 运行在 Docker 中，前后端使用本机进程。

## 日常启动

1. 启动 Docker Desktop。在 PowerShell 中运行以下命令。首次配置、更新数据库端口或更换本机时使用启动脚本，它会根据已有的 `.env` 生成供 IDEA 使用的 `.idea-db.properties`。两份文件都不要提交。

```powershell
Set-Location -LiteralPath 'D:\git project\jshERP\deploy'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\start.ps1
```

已生成上述文件后，在 `deploy` 目录运行 `docker compose up -d --wait` 即可。使用 `docker compose ps` 检查，两个服务应均显示 healthy。

2. 在 IDEA 顶部下拉框选择 **jshERP-Dev**，单击运行或调试。这个配置由 `.run/jshERP-Dev.run.xml` 提供。它加载 `dockerdev` 和本机连接参数。直接点 Java 文件旁边的绿色箭头可能会使用另一份运行配置。日志显示 `Started ErpApplication` 后，访问 [API 文档](http://127.0.0.1:9999/jshERP-boot/doc.html)。应用默认只监听回环地址，控制台打印的局域网 IP 可能无法使用。

3. 打开一个本机 PowerShell 或 IDEA 终端，运行前端。依赖只需要安装一次。换机或依赖缺失时先在 `jshERP-web` 目录执行 `npm.cmd install --legacy-peer-deps --no-audit --no-fund`。

```powershell
Set-Location -LiteralPath 'D:\git project\jshERP\jshERP-web'
npm.cmd run dev
```

访问 [http://127.0.0.1:3000/](http://127.0.0.1:3000/)，首次使用演示账号 `jsh`、密码 `123456` 和页面验证码。开发服务器会代理 `/jshERP-boot` 到本机 9999。页面包含原项目的外部统计脚本，仅用于本机演示。

## 数据和端口

| 服务 | 本机地址 | 配置 |
| --- | --- | --- |
| MySQL 8 | 127.0.0.1:23306 | 库 jsh_erp，用户 jsherp，密码见 deploy/.env 中 DB_PASSWORD |
| Redis 7 | 127.0.0.1:26379 | DB 0，密码见 deploy/.env 中 REDIS_PASSWORD |
| IDEA 后端 | 127.0.0.1:9999 | JDK 8，模块 jshERP-boot，入口 com.jsh.erp.ErpApplication |
| Vue 前端 | 127.0.0.1:3000 | 使用本机 Node，支持热更新 |

数据库和 Redis 沿用项目 `jsherp-lab` 的命名卷。上传、导出和日志位于 `jshERP-boot/local-data/` 下。旧版容器的附件仍存放在 Docker 上传卷中，并未自动复制到本机。不要重跑带删表语句的初始化脚本，不要删除数据卷。已有 MySQL 数据卷的账号密码不会随 `.env` 自动更新。

## 验证、停止和备份

在 `deploy` 下分别按需执行以下命令。验证脚本检查 Vue 入口脚本、代理、平台名称和验证码。备份脚本只导出 MySQL，附件需另存。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verify.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\backup.ps1
```

停止时，在运行前端的终端按 Ctrl+C，在 IDEA 点击停止，再在 `deploy` 中执行 `docker compose stop`。如果浏览器提示端口占用，先检查本机是否已启动过同一个程序。

## 可选的全容器模式

`compose.override.yaml` 为本地开发默认配置，显式指定 `-f compose.yaml` 会跳过它。只有要切换到全容器模式时才停止本机前后端，在 `deploy` 中执行 `docker compose down` 和 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\start.ps1 -Full`，访问 http://127.0.0.1:18080/。切回开发模式前执行 `docker compose -f compose.yaml down` 并按上文重新启动。切换模式时保留 `.env`，不要加 `-v`。

