# 🐳 从这里开始：Docker 部署

欢迎！本文档会快速指导你启动 Docker 部署。

## ⚡ 30 秒快速开始

```bash
# 1. 进入项目目录
cd /path/to/polymarket-safe-trader

# 2. 启动服务
docker-compose -f docker-compose.prod.yml up -d

# 3. 访问应用
# 打开浏览器：http://localhost
# 或：http://你的IP:80
```

## ✅ 部署检查

启动后立即检查：

```bash
# 查看容器状态（应该都显示 healthy）
docker-compose -f docker-compose.prod.yml ps

# 测试应用可访问性
curl http://localhost

# 查看实时日志
docker-compose -f docker-compose.prod.yml logs -f
```

## 📚 选择你的路径

### 🚀 我想快速启动
→ **阅读：** [DOCKER_QUICK_REF.md](DOCKER_QUICK_REF.md)（2 分钟）
```bash
docker-compose -f docker-compose.prod.yml up -d
```

### 🔧 我想详细了解
→ **阅读：** [DOCKER_DEPLOY.md](DOCKER_DEPLOY.md)（15 分钟）
- 包含详细步骤
- 故障排除指南
- 生产最佳实践

### 🔐 我想启用 HTTPS
→ **阅读：** [PRODUCTION_SETUP.md](PRODUCTION_SETUP.md)（10 分钟）

**快速步骤：**
```bash
# 1. 生成证书
scripts\generate-ssl.bat  # Windows
bash scripts/generate-ssl.sh  # Linux/Mac

# 2. 编辑 nginx/nginx.conf，取消注释第 38-148 行

# 3. 重启 Nginx
docker-compose -f docker-compose.prod.yml restart nginx
```

### ✨ 我想生产部署
→ **按顺序阅读：**
1. [QUICK_START.md](QUICK_START.md) - 快速开始
2. [DOCKER_DEPLOY.md](DOCKER_DEPLOY.md) - 详细指南
3. [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) - 检查清单

## 🆘 遇到问题？

### 无法启动？
```bash
# 1. 检查错误日志
docker-compose -f docker-compose.prod.yml logs

# 2. 确保环境变量已配置
cat .env.local

# 3. 检查防火墙
sudo ufw allow 80/tcp
```

### 访问被拒绝？
```bash
# 检查容器状态
docker-compose -f docker-compose.prod.yml ps

# 查看 Nginx 日志
docker-compose -f docker-compose.prod.yml logs nginx
```

### 获取更多帮助
→ **查看：** [DOCKER_DEPLOY.md](DOCKER_DEPLOY.md) 的"故障排除"部分

## 📋 配置清单

启动前确保：

- [ ] Docker 已安装：`docker --version`
- [ ] Docker Compose 已安装：`docker-compose --version`
- [ ] `.env.local` 已配置环境变量
- [ ] 端口 80 未被占用：`lsof -i :80`（Linux/Mac）

## 🎯 常用命令

| 需求 | 命令 |
|------|------|
| 启动 | `docker-compose -f docker-compose.prod.yml up -d` |
| 停止 | `docker-compose -f docker-compose.prod.yml stop` |
| 重启 | `docker-compose -f docker-compose.prod.yml restart` |
| 日志 | `docker-compose -f docker-compose.prod.yml logs -f` |
| 状态 | `docker-compose -f docker-compose.prod.yml ps` |
| 删除 | `docker-compose -f docker-compose.prod.yml down` |

**Windows 用户推荐：** 使用助手脚本
```cmd
scripts\docker-deploy.bat start
scripts\docker-deploy.bat logs
scripts\docker-deploy.bat status
```

**Linux/Mac 用户推荐：** 使用助手脚本
```bash
bash scripts/docker-deploy.sh start
bash scripts/docker-deploy.sh logs
bash scripts/docker-deploy.sh status
```

## 📖 完整文档导航

### 快速参考
- **[DOCKER_QUICK_REF.md](DOCKER_QUICK_REF.md)** - 常用命令快速查阅

### 详细指南
- **[DOCKER_DEPLOY.md](DOCKER_DEPLOY.md)** - 完整的部署指南（推荐首先阅读）
- **[PRODUCTION_SETUP.md](PRODUCTION_SETUP.md)** - 生产环境特定配置

### 快速开始
- **[QUICK_START.md](QUICK_START.md)** - 各种部署方式的快速开始

### 参考文档
- **[DOCKER_FILES_MANIFEST.md](DOCKER_FILES_MANIFEST.md)** - 所有文件说明
- **[DOCKER_IMPLEMENTATION_SUMMARY.md](DOCKER_IMPLEMENTATION_SUMMARY.md)** - 实现总结
- **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - 部署检查清单

### 通用文档
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - 部署指南（更新版）

## 🚀 下一步

**第 1 步：** 检查配置
```bash
cat .env.local
```

**第 2 步：** 启动应用
```bash
docker-compose -f docker-compose.prod.yml up -d
```

**第 3 步：** 验证运行
```bash
# 查看状态
docker-compose -f docker-compose.prod.yml ps

# 测试连接
curl http://localhost
```

**第 4 步：** 查看日志
```bash
docker-compose -f docker-compose.prod.yml logs -f
```

## 💡 提示

- 📝 **阅读文档** - 在遇到问题前先阅读相关文档
- 📊 **监控日志** - `logs -f` 是你的最好朋友
- 🔄 **定期重启** - `restart` 往往能解决临时问题
- 📱 **使用脚本** - 使用 `docker-deploy.sh/bat` 避免输入长命令
- 🔒 **生产安全** - 始终在生产环境启用 HTTPS

## ❓ 常见问题

**Q: 能离线运行吗？**
A: 需要互联网来构建镜像（拉取依赖），之后可以离线运行。

**Q: 如何更新代码？**
A: `git pull` → `docker-compose build --no-cache` → `up -d`

**Q: 多少资源会被使用？**
A: app 最多 512MB 内存 + 1 核心 CPU（可调整）

**Q: 支持 HTTPS 吗？**
A: 是的，运行 `scripts/generate-ssl.*` 然后启用 HTTPS 配置

**Q: 可以扩展吗？**
A: Docker Compose 支持简单扩展，推荐使用 Kubernetes 实现高可用

## 🎉 准备好了吗？

现在就启动你的应用吧！

```bash
docker-compose -f docker-compose.prod.yml up -d
```

然后在浏览器中访问：**http://localhost**

---

**遇到问题？** 查看 [DOCKER_DEPLOY.md](DOCKER_DEPLOY.md) 的故障排除部分。

**想了解更多？** 阅读 [DOCKER_DEPLOY.md](DOCKER_DEPLOY.md) 获取完整指南。

**需要脚本帮助？** 查看 [DOCKER_QUICK_REF.md](DOCKER_QUICK_REF.md) 了解所有可用命令。

---

祝你部署愉快！ 🚀
