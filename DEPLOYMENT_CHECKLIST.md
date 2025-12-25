# Docker 部署完整检查清单

## 📋 部署前检查

### 环境准备

- [ ] Docker 已安装：`docker --version` ✅
- [ ] Docker Compose 已安装：`docker-compose --version` ✅
- [ ] OpenSSL 已安装（用于生成 SSL 证书）
- [ ] 项目代码已从 Git 拉取
- [ ] 项目目录结构完整

### 文件检查

#### 必需文件
- [ ] `Dockerfile` - Docker 镜像构建文件
- [ ] `docker-compose.prod.yml` - 生产环境编排文件
- [ ] `nginx/nginx.conf` - Nginx 配置
- [ ] `.env.local` - 环境变量配置文件
- [ ] `.dockerignore` - Docker 忽略文件

#### 脚本文件
- [ ] `scripts/docker-deploy.sh` 或 `.bat` - 部署脚本
- [ ] `scripts/generate-ssl.sh` 或 `.bat` - SSL 生成脚本

#### 文档文件
- [ ] `DOCKER_DEPLOY.md` - 完整部署指南
- [ ] `DOCKER_QUICK_REF.md` - 快速参考
- [ ] `QUICK_START.md` - 快速开始
- [ ] `DEPLOYMENT.md` - 部署说明
- [ ] `PRODUCTION_SETUP.md` - 生产设置

### 环境变量检查

编辑 `.env.local`，确保以下变量已配置：

```bash
✅ POLYMARKET_BUILDER_API_KEY=your_key
✅ POLYMARKET_BUILDER_SECRET=your_secret
✅ POLYMARKET_BUILDER_PASSPHRASE=your_passphrase
✅ NEXT_PUBLIC_POLYGON_RPC_URL=https://polygon-rpc.com
✅ NODE_ENV=production
```

**检查方法：**
```bash
cat .env.local | grep -E "BUILDER|POLYGON|NODE_ENV"
```

### 防火墙/端口检查

- [ ] 端口 80（HTTP）已开放
- [ ] 端口 443（HTTPS，如需要）已开放
- [ ] 没有其他服务占用这些端口

**检查方法（Linux）：**
```bash
sudo lsof -i :80
sudo lsof -i :443
```

**检查方法（Windows）：**
```cmd
netstat -ano | findstr :80
netstat -ano | findstr :443
```

## 🚀 部署执行

### 第 1 步：构建镜像（可选，first run 会自动构建）

```bash
cd /path/to/polymarket-safe-trader

# 构建镜像
docker-compose -f docker-compose.prod.yml build
```

**预期结果：** 镜像构建成功，无错误

### 第 2 步：启动服务

```bash
# 启动所有服务
docker-compose -f docker-compose.prod.yml up -d
```

**预期结果：**
```
[+] Running 2/2
 ✓ Container polymarket-nginx       Started
 ✓ Container polymarket-app         Started
```

### 第 3 步：验证服务状态

```bash
# 查看容器状态
docker-compose -f docker-compose.prod.yml ps
```

**预期结果：**
```
NAME                    IMAGE                                COMMAND             STATUS
polymarket-app-1        polymarket-safe-trader:latest        "npm start"         Up 30s (healthy)
polymarket-nginx-1      nginx:1.27-alpine                    "nginx -g ..."      Up 25s (healthy)
```

- [ ] 两个容器都是 `Up` 状态
- [ ] 两个容器都显示 `healthy` 状态
- [ ] 没有 `Exited` 状态的容器

### 第 4 步：测试应用访问

```bash
# HTTP 连接测试
curl http://localhost
```

**预期结果：** 返回 HTML 内容（200 OK）

```bash
# API 端点测试
curl http://localhost/api/polymarket/markets
```

**预期结果：** 返回有效的 JSON 数据

### 第 5 步：查看日志验证

```bash
# 查看应用日志
docker-compose -f docker-compose.prod.yml logs app

# 查看 Nginx 日志
docker-compose -f docker-compose.prod.yml logs nginx
```

**预期结果：** 无错误信息，正常运行日志

## 🔐 HTTPS 配置（可选但推荐）

### 第 1 步：生成 SSL 证书

**Windows：**
```cmd
scripts\generate-ssl.bat
```

**Linux/Mac：**
```bash
bash scripts/generate-ssl.sh
```

- [ ] 证书文件生成成功：`ssl/cert.pem`
- [ ] 密钥文件生成成功：`ssl/key.pem`

### 第 2 步：启用 HTTPS

编辑 `nginx/nginx.conf`：

1. 找到第 38 行的注释块开始
2. 取消注释 HTTPS 服务器配置（删除行首的 `#`）
3. 确保证书路径正确：
   ```nginx
   ssl_certificate /etc/nginx/ssl/cert.pem;
   ssl_certificate_key /etc/nginx/ssl/key.pem;
   ```

- [ ] HTTPS 服务器块已取消注释
- [ ] 证书路径正确
- [ ] HTTP 到 HTTPS 重定向已启用

### 第 3 步：重启 Nginx

```bash
docker-compose -f docker-compose.prod.yml restart nginx
```

**预期结果：** Nginx 容器成功重启

### 第 4 步：测试 HTTPS

```bash
# 测试 HTTPS 连接（忽略证书警告）
curl -k https://localhost
```

**预期结果：** 返回 HTML 内容

## ✅ 部署完成检查

### 功能验证

- [ ] 应用首页可访问：`http://localhost`
- [ ] API 端点可访问：`http://localhost/api/polymarket/markets`
- [ ] 其他 API 端点可访问：
  - [ ] `/api/polymarket/positions`
  - [ ] `/api/polymarket/market-by-token`
  - [ ] `/api/polymarket/sign`
- [ ] 静态资源加载正常（CSS、JS）
- [ ] 没有 404 或 500 错误

### 性能检查

```bash
# 监控容器资源使用
docker stats

# 应该看到：
# - app：内存使用 < 512MB，CPU < 1 核心
# - nginx：内存使用 < 256MB，CPU < 0.5 核心
```

- [ ] 内存使用在限制范围内
- [ ] CPU 使用正常
- [ ] 没有内存泄漏

### 日志检查

```bash
# 检查错误日志
docker-compose -f docker-compose.prod.yml logs app | grep -i error
docker-compose -f docker-compose.prod.yml logs nginx | grep -i error
```

- [ ] 没有严重错误
- [ ] 警告消息可接受
- [ ] 没有异常崩溃

## 📊 生产环境部署清单

### 安全性

- [ ] `.env.local` 已添加到 `.gitignore`
- [ ] 敏感信息不在代码中硬编码
- [ ] 使用强密码和密钥
- [ ] HTTPS 已启用（生产环境必需）
- [ ] SSL 证书有效且来自信任的 CA

### 监控和日志

- [ ] 配置日志轮转防止磁盘填满
- [ ] 设置监控告警系统
- [ ] 定期检查应用日志
- [ ] 配置日志收集和分析（可选）

### 备份和恢复

- [ ] 备份计划已制定
- [ ] 备份脚本已准备
- [ ] 恢复流程已测试
- [ ] 配置文件已备份

### 性能优化

- [ ] 静态资源缓存已配置
- [ ] Gzip 压缩已启用
- [ ] 图片优化已完成
- [ ] API 响应时间在可接受范围内

## 🔧 故障排除速查表

| 症状 | 检查方法 | 解决方案 |
|------|--------|--------|
| 容器无法启动 | `docker logs <container>` | 检查环境变量和权限 |
| 无法访问应用 | `curl http://localhost` | 检查防火墙和端口 |
| Nginx 502 错误 | `docker exec nginx ping app` | 重启应用容器 |
| 高内存使用 | `docker stats` | 调整资源限制 |
| 慢响应 | 查看日志中的响应时间 | 优化数据库查询或增加资源 |

## 📞 获取帮助

部署遇到问题？按顺序查阅：

1. **DOCKER_QUICK_REF.md** - 常见问题
2. **DOCKER_DEPLOY.md** - 详细故障排除指南
3. **日志输出** - `docker-compose logs -f`
4. Docker 官方文档
5. 项目 Issue 或讨论

## 🎯 部署验证总检查

在正式上线前，运行以下完整验证：

```bash
#!/bin/bash
# 一键验证脚本

echo "Docker Compose 配置检查..."
docker-compose -f docker-compose.prod.yml config > /dev/null && echo "✓ 配置有效" || echo "✗ 配置错误"

echo "容器状态检查..."
docker-compose -f docker-compose.prod.yml ps

echo "HTTP 连接测试..."
curl -s -o /dev/null -w "HTTP 状态码: %{http_code}\n" http://localhost

echo "API 可用性测试..."
curl -s http://localhost/api/polymarket/markets | head -c 100
echo "..."

echo "容器日志最后 10 行..."
docker-compose -f docker-compose.prod.yml logs --tail=10
```

## ✨ 最终检查

在关闭此清单之前：

- [ ] 所有检查项已完成
- [ ] 所有预期结果已验证
- [ ] 没有待解决的问题
- [ ] 文档已阅读理解
- [ ] 备份和恢复计划已制定
- [ ] 监控系统已配置
- [ ] 团队成员已培训（如需要）

---

## 📝 签字确认

**部署者：** ________________________
**部署日期：** ______ 年 ______ 月 ______ 日
**验证者：** ________________________
**验证日期：** ______ 年 ______ 月 ______ 日

---

**祝贺！** 🎉
您的应用已成功部署到 Docker 环境中。

**后续维护提示：**
- 定期查看日志
- 定期更新依赖
- 定期备份数据
- 定期验证备份恢复
- 定期评估性能

---

**生成日期：** 2025-12-25
**文档版本：** 1.0
