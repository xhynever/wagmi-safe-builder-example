# Docker 部署快速参考

## ⚡ 一键启动（HTTP 模式）

```bash
docker-compose -f docker-compose.prod.yml up -d
```

访问：http://localhost 或 http://your-ip

## 📋 常用命令

| 操作 | 命令 |
|------|------|
| **启动** | `docker-compose -f docker-compose.prod.yml up -d` |
| **停止** | `docker-compose -f docker-compose.prod.yml stop` |
| **重启** | `docker-compose -f docker-compose.prod.yml restart` |
| **查看日志** | `docker-compose -f docker-compose.prod.yml logs -f` |
| **查看状态** | `docker-compose -f docker-compose.prod.yml ps` |
| **删除容器** | `docker-compose -f docker-compose.prod.yml down` |
| **重建镜像** | `docker-compose -f docker-compose.prod.yml build --no-cache` |
| **进入容器** | `docker-compose -f docker-compose.prod.yml exec app sh` |

## 🔧 使用助手脚本（推荐）

### Windows
```cmd
scripts\docker-deploy.bat start
scripts\docker-deploy.bat logs
scripts\docker-deploy.bat status
scripts\docker-deploy.bat restart
```

### Linux / Mac
```bash
bash scripts/docker-deploy.sh start
bash scripts/docker-deploy.sh logs
bash scripts/docker-deploy.sh status
bash scripts/docker-deploy.sh restart
```

## 🔐 配置 HTTPS

### 第 1 步：生成自签名证书

**Windows：**
```cmd
scripts\generate-ssl.bat
```

**Linux/Mac：**
```bash
bash scripts/generate-ssl.sh
```

### 第 2 步：启用 HTTPS

编辑 `nginx/nginx.conf`：
- 找到第 38 行开始的注释块
- 删除行首的 `#` 符号取消注释
- 确认路径指向正确的证书文件

### 第 3 步：重启 Nginx

```bash
docker-compose -f docker-compose.prod.yml restart nginx
```

## 📝 配置环境变量

编辑 `.env.local`：

```bash
POLYMARKET_BUILDER_API_KEY=your_key
POLYMARKET_BUILDER_SECRET=your_secret
POLYMARKET_BUILDER_PASSPHRASE=your_passphrase
NEXT_PUBLIC_POLYGON_RPC_URL=https://polygon-rpc.com
NODE_ENV=production
```

## 🔍 故障排除

### 无法启动？
```bash
# 查看详细错误
docker-compose -f docker-compose.prod.yml logs
```

### 访问被拒绝？
```bash
# 检查防火墙
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

### Nginx 502 错误？
```bash
# 检查应用是否正常运行
docker-compose -f docker-compose.prod.yml logs app

# 重启应用
docker-compose -f docker-compose.prod.yml restart app
```

### 证书过期？
```bash
# 检查证书
openssl x509 -enddate -noout -in ssl/cert.pem

# 重新生成
scripts/generate-ssl.bat  # Windows
bash scripts/generate-ssl.sh  # Linux/Mac
```

## 📊 监控

### 查看容器资源使用
```bash
docker stats
```

### 查看应用日志
```bash
docker-compose -f docker-compose.prod.yml logs -f app
```

### 查看 Nginx 日志
```bash
docker-compose -f docker-compose.prod.yml logs -f nginx
```

## 🚀 生产部署检查清单

- [ ] `.env.local` 已配置所有必需的环境变量
- [ ] Docker 和 Docker Compose 已安装
- [ ] 端口 80 和 443 已开放
- [ ] 防火墙已配置
- [ ] SSL 证书已生成（如需要 HTTPS）
- [ ] 服务能正常启动（`docker-compose ps` 显示 healthy）
- [ ] 能访问应用（`curl http://localhost`）
- [ ] API 端点正常（`curl http://localhost/api/polymarket/markets`）

## 📚 更多信息

- **完整文档**：[DOCKER_DEPLOY.md](DOCKER_DEPLOY.md)
- **生产设置**：[PRODUCTION_SETUP.md](PRODUCTION_SETUP.md)
- **快速开始**：[QUICK_START.md](QUICK_START.md)

## 💡 常见问题

**Q: 能在没有 Docker 的情况下运行吗？**
A: 可以，使用 `npm run build && npm run start`

**Q: 如何更新应用代码？**
A:
```bash
git pull
docker-compose -f docker-compose.prod.yml build --no-cache
docker-compose -f docker-compose.prod.yml up -d
```

**Q: 如何备份数据？**
A: 如果使用了卷，可以导出容器数据

**Q: 支持多个副本吗？**
A: Docker Compose 支持简单的扩展，但推荐使用 Kubernetes 实现高可用性

## 🔗 快速链接

- [Docker 官方文档](https://docs.docker.com/)
- [Docker Compose 文档](https://docs.docker.com/compose/)
- [Nginx 文档](https://nginx.org/en/docs/)
- [Next.js 部署指南](https://nextjs.org/docs/deployment)
