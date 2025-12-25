# Docker 部署文件清单

此文档列出为 Docker 部署添加的所有文件和目录结构。

## 📂 文件结构

```
project-root/
├── Dockerfile                      # Docker 镜像构建文件
├── .dockerignore                   # Docker 构建时忽略的文件
├── docker-compose.yml              # 开发环境 Docker Compose
├── docker-compose.prod.yml         # 生产环境 Docker Compose ⭐
├── next.config.ts                  # Next.js 配置（已更新以支持开发环境跨域）
│
├── nginx/                          # Nginx 反向代理配置
│   ├── nginx.conf                  # Nginx 服务器配置 ⭐
│   └── html/                       # Let's Encrypt 验证文件目录
│       └── .gitkeep                # 目录占位符
│
├── scripts/                        # 辅助脚本
│   ├── generate-ssl.sh             # 生成 SSL 证书（Linux/Mac）
│   ├── generate-ssl.bat            # 生成 SSL 证书（Windows）
│   ├── docker-deploy.sh            # 部署助手脚本（Linux/Mac）
│   └── docker-deploy.bat           # 部署助手脚本（Windows）
│
├── ssl/                            # SSL 证书目录（初始时为空）
│   ├── cert.pem                    # 证书文件（执行脚本后生成）
│   └── key.pem                     # 私钥文件（执行脚本后生成）
│
├── .env.example                    # 环境变量模板
├── .env.local                      # 环境变量配置（不要提交）
│
├── DOCKER_DEPLOY.md                # Docker 部署完整指南 ⭐
├── DOCKER_QUICK_REF.md             # Docker 快速参考
├── DOCKER_FILES_MANIFEST.md        # 本文件
│
├── DEPLOYMENT.md                   # 部署指南（已更新）
├── PRODUCTION_SETUP.md             # 生产环境设置指南（已更新）
├── QUICK_START.md                  # 快速启动指南（已更新）
└── README.md                       # 项目 README
```

## 📝 关键文件说明

### 核心 Docker 文件

#### 1. **Dockerfile** ⭐
- **位置：** 项目根目录
- **用途：** 定义 Next.js 应用镜像构建流程
- **特点：**
  - 多阶段构建（减小镜像大小）
  - 使用 `node:18-alpine` 基础镜像
  - 包含依赖安装、应用构建、生产优化
- **修改时机：** 当需要改变应用构建流程时

#### 2. **docker-compose.prod.yml** ⭐
- **位置：** 项目根目录
- **用途：** 生产环境容器编排配置
- **包含服务：**
  - `app`：Next.js 应用容器
  - `nginx`：Nginx 反向代理容器
- **特点：**
  - 配置了健康检查
  - 设置了资源限制
  - 自定义网络隔离
  - 自动重启策略
- **使用命令：** `docker-compose -f docker-compose.prod.yml up -d`

#### 3. **nginx/nginx.conf** ⭐
- **位置：** `nginx/` 目录
- **用途：** Nginx 反向代理和 HTTP 服务配置
- **功能：**
  - HTTP 请求转发到 Next.js 应用
  - 静态资源缓存优化
  - CORS 预检请求处理（已注释，可选启用）
  - SSL/TLS 支持（已注释，可选启用）
- **启用 HTTPS：** 取消注释第 38-148 行

### 环境和证书

#### 4. **.env.local**
- **位置：** 项目根目录
- **用途：** 本地环境变量配置
- **内容：**
  ```
  POLYMARKET_BUILDER_API_KEY=...
  POLYMARKET_BUILDER_SECRET=...
  POLYMARKET_BUILDER_PASSPHRASE=...
  NEXT_PUBLIC_POLYGON_RPC_URL=...
  NODE_ENV=production
  ```
- **⚠️ 重要：** 不要提交到 Git，添加到 `.gitignore`

#### 5. **.env.example**
- **位置：** 项目根目录
- **用途：** 环境变量模板和文档
- **使用方法：** `cp .env.example .env.local`

#### 6. **ssl/ 目录**
- **位置：** 项目根目录
- **用途：** 存储 SSL/TLS 证书
- **内容：**
  - `cert.pem`：证书文件
  - `key.pem`：私钥文件
- **生成方法：**
  - Windows：`scripts\generate-ssl.bat`
  - Linux/Mac：`bash scripts/generate-ssl.sh`
- **⚠️ 重要：** 不要提交到 Git，添加到 `.gitignore`

### 辅助脚本

#### 7. **scripts/generate-ssl.sh** 和 **scripts/generate-ssl.bat**
- **用途：** 生成自签名 SSL 证书
- **特点：**
  - 自动创建 ssl 目录
  - 交互式确认
  - 显示证书详细信息
  - 包含有用的提示
- **使用场景：** 开发环境和测试环境

#### 8. **scripts/docker-deploy.sh** 和 **scripts/docker-deploy.bat**
- **用途：** Docker 部署助手脚本
- **支持的命令：**
  - `start`：启动服务
  - `stop`：停止服务
  - `restart`：重启服务
  - `logs`：查看日志
  - `status`：查看状态
  - `build`：构建镜像
  - `rebuild`：重新构建（清除缓存）
  - `clean`：清理容器
  - `shell`：进入容器 shell
  - `config`：检查配置
  - `health`：健康检查
- **优势：** 避免记住长的 docker-compose 命令

### 文档文件

#### 9. **DOCKER_DEPLOY.md** ⭐
- **位置：** 项目根目录
- **内容：** Docker 部署的完整指南
- **包括：**
  - 快速开始
  - 详细步骤
  - HTTPS 配置
  - Let's Encrypt 集成
  - 常见操作
  - 故障排除
  - 生产最佳实践

#### 10. **DOCKER_QUICK_REF.md** ⭐
- **位置：** 项目根目录
- **内容：** 快速参考卡片
- **目的：** 快速查阅常用命令

#### 11. **DOCKER_FILES_MANIFEST.md**
- **位置：** 项目根目录
- **内容：** 本文件
- **用途：** 说明所有 Docker 相关文件

### 其他文件

#### 12. **.dockerignore**
- **位置：** 项目根目录
- **用途：** 指定构建镜像时忽略的文件
- **优势：** 减小镜像大小，加快构建速度

#### 13. **next.config.ts**
- **位置：** 项目根目录
- **修改：** 添加了开发环境跨域配置
- **新增配置：** `experimental.allowedDevOrigins`

## 🔄 文件修改历史

### 新增文件
- ✅ `docker-compose.prod.yml`
- ✅ `nginx/nginx.conf`
- ✅ `nginx/html/.gitkeep`
- ✅ `scripts/generate-ssl.sh`
- ✅ `scripts/generate-ssl.bat`
- ✅ `scripts/docker-deploy.sh`
- ✅ `scripts/docker-deploy.bat`
- ✅ `DOCKER_DEPLOY.md`
- ✅ `DOCKER_QUICK_REF.md`
- ✅ `DOCKER_FILES_MANIFEST.md`
- ✅ `.env.example`

### 修改文件
- ✅ `Dockerfile`（已优化）
- ✅ `docker-compose.yml`（开发用）
- ✅ `.dockerignore`（已完善）
- ✅ `next.config.ts`（添加跨域配置）
- ✅ `DEPLOYMENT.md`（更新了 CORS 说明）
- ✅ `PRODUCTION_SETUP.md`（新增）
- ✅ `QUICK_START.md`（更新了 Docker 部分）

## 📊 关键特性

| 功能 | 文件 | 状态 |
|------|------|------|
| Docker 容器化 | `Dockerfile` | ✅ |
| 容器编排 | `docker-compose.prod.yml` | ✅ |
| Nginx 反向代理 | `nginx/nginx.conf` | ✅ |
| HTTPS 支持 | `ssl/` + 脚本 | ✅ |
| SSL 生成脚本 | `scripts/generate-ssl.*` | ✅ |
| 部署助手 | `scripts/docker-deploy.*` | ✅ |
| 环境配置 | `.env.local` + `.env.example` | ✅ |
| 完整文档 | `DOCKER_DEPLOY.md` | ✅ |
| 快速参考 | `DOCKER_QUICK_REF.md` | ✅ |
| 健康检查 | `docker-compose.prod.yml` | ✅ |
| 资源限制 | `docker-compose.prod.yml` | ✅ |

## 🚀 部署快速检查

启动前检查清单：

- [ ] `docker-compose.prod.yml` 存在
- [ ] `nginx/nginx.conf` 存在
- [ ] `.env.local` 已配置所有变量
- [ ] Docker 已安装：`docker --version`
- [ ] Docker Compose 已安装：`docker-compose --version`

## 📚 相关文档

阅读顺序建议：

1. **[QUICK_START.md](QUICK_START.md)** - 快速开始
2. **[DOCKER_QUICK_REF.md](DOCKER_QUICK_REF.md)** - 常用命令
3. **[DOCKER_DEPLOY.md](DOCKER_DEPLOY.md)** - 完整部署指南
4. **[PRODUCTION_SETUP.md](PRODUCTION_SETUP.md)** - 生产环境设置
5. **[DEPLOYMENT.md](DEPLOYMENT.md)** - 通用部署指南

## 🔗 快速命令

```bash
# 查看所有 Docker 相关文件
find . -name "Dockerfile*" -o -name "docker-compose*" -o -name "*ssl*" -o -name "*deploy*"

# 启动服务
docker-compose -f docker-compose.prod.yml up -d

# 查看日志
docker-compose -f docker-compose.prod.yml logs -f

# 停止服务
docker-compose -f docker-compose.prod.yml down
```

## 💡 建议

1. **优先使用脚本** - `scripts/docker-deploy.*` 提供了更好的用户体验
2. **定期备份** - 特别是生产环境数据
3. **监控日志** - 使用 `logs -f` 实时监控
4. **定期更新** - 定期更新基础镜像和依赖
5. **安全考虑** - 不要在代码中硬编码敏感信息，使用环境变量

---

**最后更新：** 2025-12-25
**维护者：** Cloud Code
