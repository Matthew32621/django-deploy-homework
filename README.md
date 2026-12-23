# Django 开发部署实训作业

一个基于 Django 4.2 的简单 Web 应用，访问 `8000` 端口时返回固定文本：

```text
Python 开发部署实训作业
```

项目包含 Django 工程、Dockerfile、自动化部署脚本 `deploy.sh` 以及本说明文档。

## 1. 环境要求

| 组件 | 要求 | 本项目建议 |
| --- | --- | --- |
| 操作系统 | Linux | Ubuntu 22.04 / Debian 12 等 |
| Python | 3.10 及以上 | 3.11 |
| Django | 4.x | 4.2 LTS |
| Git | 任意较新版本 | 2.x |
| Docker | 任意较新版本 | 24.x 及以上 |

> Django 4.2 官方支持 Python 3.8–3.12，因此推荐使用 Python 3.11。

## 2. 项目结构

```text
django-deploy-homework/
├── app/                     # 业务应用
│   ├── migrations/
│   ├── __init__.py
│   ├── admin.py
│   ├── apps.py
│   ├── models.py
│   ├── tests.py
│   ├── urls.py              # 应用路由
│   └── views.py             # index 视图，返回指定文本
├── mysite/                  # 项目配置
│   ├── __init__.py
│   ├── asgi.py
│   ├── settings.py
│   ├── urls.py              # 根路由
│   └── wsgi.py
├── Dockerfile               # 容器化构建文件
├── deploy.sh                # 自动化部署脚本
├── requirements.txt         # Python 依赖
├── manage.py
├── .gitignore
├── .dockerignore
└── README.md
```

## 3. 本地运行

### 3.1 创建虚拟环境并安装依赖

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 3.2 初始化并启动开发服务器

```bash
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

### 3.3 验证

```bash
curl http://127.0.0.1:8000/
# Python 开发部署实训作业
```

如需运行自动化测试：

```bash
python manage.py test
```

## 4. 使用 Git 管理代码并上传到 GitHub

首次初始化并提交：

```bash
git init
git add .
git commit -m "feat: Django 实训作业初始版本"
git branch -M main
```

在 GitHub 网页端新建一个空仓库（不要勾选初始化 README），然后关联远程仓库并推送：

```bash
git remote add origin https://github.com/<你的用户名>/django-deploy-homework.git
git push -u origin main
```

> 首次推送通常需要 GitHub 用户名与 Personal Access Token，或使用 SSH 地址 `git@github.com:<你的用户名>/django-deploy-homework.git`。
> 如果本仓库已经初始化并提交，只需执行 `git remote add origin ...` 与 `git push -u origin main` 两步。

`.gitignore` 已排除虚拟环境、`db.sqlite3`、`.env`、`staticfiles/` 等不应进入仓库的文件。

## 5. 容器化部署

### 5.1 构建镜像

```bash
docker build -t django-demo:latest .
```

### 5.2 运行容器

```bash
docker run -d \
  --name django-demo \
  --restart unless-stopped \
  -p 8000:8000 \
  -e DJANGO_SECRET_KEY="请替换为随机生成的密钥" \
  django-demo:latest
```

如果不传 `DJANGO_SECRET_KEY`，项目会使用仅适合本地演示的默认值。

### 5.3 验证部署

```bash
docker ps                         # 状态应为 Up
docker logs -f django-demo        # 不应出现 Traceback / 报错
curl http://127.0.0.1:8000/       # 应返回：Python 开发部署实训作业
```

浏览器访问 `http://<服务器IP>:8000/` 同样应看到指定文本。

## 6. 自动化部署脚本

`deploy.sh` 将“拉取代码、构建镜像、重启容器”三步串成一次部署：

```bash
chmod +x deploy.sh
./deploy.sh
```

执行逻辑：

1. `git fetch origin main` + `git reset --hard origin/main`：同步 GitHub 上的最新代码；
2. `docker build -t django-demo:latest .`：构建新镜像；
3. 停止并删除旧容器，再以相同名称启动新容器，实现滚动式重启。

可通过环境变量覆盖默认配置：

```bash
export DJANGO_SECRET_KEY="your-secret-key"
export PORT=8000
export BRANCH=main
./deploy.sh
```

> 脚本通过 `git fetch` / `git reset` 更新代码，因此要求服务器上的项目已经关联 GitHub 远程仓库，且当前分支能访问 `origin/main`。
> 若服务器上没有 Docker 权限，请将执行用户加入 `docker` 组，或使用 `sudo ./deploy.sh`。

## 7. 常见问题排查

| 现象 | 排查命令 / 关注点 | 预期结果或处理方式 |
| --- | --- | --- |
| 容器未运行 | `docker ps -a`、`docker logs django-demo` | 查看退出原因与报错日志 |
| 启动报错 | `docker logs -f django-demo` | 无 Traceback；检查依赖、路径与密钥配置 |
| 响应内容不正确 | `curl http://127.0.0.1:8000/` | 返回 `Python 开发部署实训作业` |
| 宿主机或外部访问不通 | 检查 `gunicorn --bind` 地址 | 必须绑定 `0.0.0.0:8000`，不能只绑定 `127.0.0.1` |
| 页面样式丢失（如扩展静态文件） | 检查 `STATIC_ROOT` 与 `collectstatic` | 容器构建时已执行 `collectstatic --noinput` |
| 8000 端口被占用 | `ss -lntp \| grep 8000` | 停止占用进程，或修改 `PORT` 后重新运行 |
| 拉取代码失败 | `git remote -v`、`git status` | 确认远程仓库与分支配置正确 |

## 8. 作业要求对照

| 步骤 | 作业要求 | 本项目对应产出 |
| --- | --- | --- |
| 一 | 创建 Django 项目，访问 8000 端口返回指定文本 | `app/views.py`、`app/urls.py`、`mysite/`、`manage.py` |
| 二 | 使用 Git 管理代码并上传 GitHub | 已初始化 Git 仓库并提交，按第 4 节推送至 GitHub |
| 三 | 使用 Docker 部署 Django 项目 | `Dockerfile`、`requirements.txt`、`.dockerignore` |
| 四 | 使用 sh 脚本实现拉取代码、构建镜像、重启容器 | `deploy.sh` |
| 五 | 编写项目说明文档（选做） | 本 `README.md` |

## 9. 说明

- 示例视图直接返回 `HttpResponse`，不依赖模板与数据库，便于聚焦“开发 → Git → 容器化 → 自动化部署”的完整链路。
- `DEBUG` 默认关闭，使用 `gunicorn` 启动，更接近生产部署方式。
- 实际生产环境中应将 `ALLOWED_HOSTS` 设置为真实域名/IP，并通过安全的方式注入 `DJANGO_SECRET_KEY`。
