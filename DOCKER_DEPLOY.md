# Docker 部署指南（方案二）

本指南详细说明如何使用 Docker 和 Docker Compose 部署 Polymarket Safe Trader 应用。

## 快速开始

### 前置条件

- Docker 已安装（版本 20.10+）
- Docker Compose 已安装（版本 1.29+）
- OpenSSL（用于生成 SSL 证书）

### 1 分钟快速启动（HTTP 模式）

```bash
# 1. 启动服务
docker-compose -f docker-compose.prod.yml up -d

# 2. 查看日志
docker-compose -f docker-compose.prod.yml logs -f

# 3. 访问应用
# 打开浏览器访问 http://your-ip:80
```

## 详细部署步骤

### 第一步：准备环境

#### 1.1 验证 Docker 安装

```bash
docker --version
docker-compose --version
```

#### 1.2 克隆/准备项目

```bash
# 项目应该已经准备好了，检查关键文件
ls docker-compose.prod.yml
ls Dockerfile
ls nginx/nginx.conf
```

#### 1.3 配置环境变量

编辑 `.env.local` 文件，确保包含以下内容：

```bash
# Polymarket 配置
POLYMARKET_BUILDER_API_KEY=your_api_key
POLYMARKET_BUILDER_SECRET=your_secret
POLYMARKET_BUILDER_PASSPHRASE=your_passphrase
NEXT_PUBLIC_POLYGON_RPC_URL=https://polygon-rpc.com

# 生产环境配置
NODE_ENV=production
```

**重要：** 不要提交包含真实凭证的 `.env.local` 文件。使用 `.env.example` 作为模板。

### 第二步：启动 Docker 服务

#### 2.1 首次启动（构建镜像）

```bash
# 进入项目目录
cd /path/to/polymarket-safe-trader

# 启动服务（会自动构建镜像）
docker-compose -f docker-compose.prod.yml up -d
```

#### 2.2 检查服务状态

```bash
# 查看所有容器
docker-compose -f docker-compose.prod.yml ps

# 应该看到：
# NAME                    STATUS
# polymarket-app-1        Up 2 minutes (healthy)
# polymarket-nginx-1      Up 2 minutes (healthy)
```

#### 2.3 查看日志

```bash
# 查看所有日志
docker-compose -f docker-compose.prod.yml logs -f

# 查看特定服务的日志
docker-compose -f docker-compose.prod.yml logs -f app
docker-compose -f docker-compose.prod.yml logs -f nginx
```

### 第三步：配置 HTTPS（可选）

#### 3.1 生成自签名证书（测试环境）

**Windows：**
```bash
scripts\generate-ssl.bat
```

**Linux/Mac：**
```bash
bash scripts/generate-ssl.sh
```

或手动生成：
```bash
# 创建 ssl 目录
mkdir -p ssl

# 生成自签名证书（365 天有效期）
openssl req -x509 -newkey rsa:4096 -keyout ssl/key.pem -out ssl/cert.pem -days 365 -nodes \
    -subj "/C=CN/ST=Beijing/L=Beijing/O=Organization/CN=localhost"
```

#### 3.2 启用 HTTPS 支持

编辑 `nginx/nginx.conf`：

```bash
# 取消注释 HTTPS 服务器块
# 将第 38-148 行的注释符号 # 删除

# 确保以下行被取消注释：
# - ssl_certificate /etc/nginx/ssl/cert.pem;
# - ssl_certificate_key /etc/nginx/ssl/key.pem;
```

#### 3.3 重启 Nginx 使配置生效

```bash
docker-compose -f docker-compose.prod.yml restart nginx
```

#### 3.4 配置 HTTP 到 HTTPS 重定向

在 `nginx/nginx.conf` 中，取消注释 HTTP 服务器块内的重定向规则：

```nginx
# 取消注释此块
location / {
    return 301 https://$host$request_uri;
}
```

### 第四步：使用 Let's Encrypt 证书（生产环境）

#### 4.1 在本地机器生成证书

```bash
# 安装 Certbot
# Ubuntu/Debian:
sudo apt-get install certbot

# macOS:
brew install certbot

# Windows: 下载 https://certbot.eff.org/instructions
```

#### 4.2 获取证书

```bash
# 使用 standalone 模式（需要停止 Nginx）
docker-compose -f docker-compose.prod.yml down

# 生成证书
sudo certbot certonly --standalone -d your-domain.com

# 证书位置通常在：
# /etc/letsencrypt/live/your-domain.com/
```

#### 4.3 复制证书到项目

```bash
# 创建 ssl 目录
mkdir -p ssl

# 复制证书（根据实际路径修改）
cp /etc/letsencrypt/live/your-domain.com/fullchain.pem ssl/cert.pem
cp /etc/letsencrypt/live/your-domain.com/privkey.pem ssl/key.pem
```

#### 4.4 启用 HTTPS 并重启

按照"第三步"的方式编辑 `nginx/nginx.conf` 并重启。

### 第五步：验证部署

#### 5.1 访问应用

```bash
# HTTP 模式
curl http://localhost

# HTTPS 模式（如果配置了证书）
curl -k https://localhost  # -k 表示忽略证书验证
```

#### 5.2 检查健康状态

```bash
# 查看容器健康状态
docker-compose -f docker-compose.prod.yml ps

# 应该看到 (healthy) 状态
```

#### 5.3 测试 API 端点

```bash
# 测试市场 API
curl http://localhost/api/polymarket/markets

# 测试其他 API
curl http://localhost/api/polymarket/positions
curl http://localhost/api/polymarket/market-by-token
```

## 常见操作

### 查看日志

```bash
# 实时查看所有日志
docker-compose -f docker-compose.prod.yml logs -f

# 查看最后 100 行日志
docker-compose -f docker-compose.prod.yml logs --tail=100

# 查看特定服务日志
docker-compose -f docker-compose.prod.yml logs -f app
docker-compose -f docker-compose.prod.yml logs -f nginx
```

### 停止服务

```bash
# 停止所有容器
docker-compose -f docker-compose.prod.yml stop

# 停止并删除容器（数据不会丢失）
docker-compose -f docker-compose.prod.yml down

# 停止并删除容器及所有卷（谨慎！）
docker-compose -f docker-compose.prod.yml down -v
```

### 重启服务

```bash
# 重启所有服务
docker-compose -f docker-compose.prod.yml restart

# 重启特定服务
docker-compose -f docker-compose.prod.yml restart app
docker-compose -f docker-compose.prod.yml restart nginx
```

### 重建镜像

```bash
# 构建新镜像（代码更新后）
docker-compose -f docker-compose.prod.yml build

# 构建并启动
docker-compose -f docker-compose.prod.yml up -d --build
```

### 进入容器

```bash
# 进入应用容器
docker-compose -f docker-compose.prod.yml exec app sh

# 进入 Nginx 容器
docker-compose -f docker-compose.prod.yml exec nginx sh
```

### 查看容器信息

```bash
# 查看容器列表
docker-compose -f docker-compose.prod.yml ps

# 查看容器资源使用
docker stats

# 查看特定容器详细信息
docker inspect polymarket-nginx
```

## 故障排除

### 容器启动失败

```bash
# 查看详细日志
docker-compose -f docker-compose.prod.yml logs app

# 检查是否有端口冲突
sudo lsof -i :80
sudo lsof -i :443

# 杀死占用端口的进程（如果需要）
sudo kill -9 <PID>
```

### 无法访问应用

1. **检查防火墙**
   ```bash
   # Linux 防火墙
   sudo ufw status
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp

   # macOS 检查防火墙
   # 系统偏好设置 > 安全性与隐私 > 防火墙
   ```

2. **检查容器状态**
   ```bash
   docker-compose -f docker-compose.prod.yml ps
   ```

3. **检查 Nginx 配置**
   ```bash
   docker-compose -f docker-compose.prod.yml exec nginx nginx -t
   ```

### 应用返回 502 Bad Gateway

原因：Nginx 无法连接到 Next.js 应用

```bash
# 查看应用日志
docker-compose -f docker-compose.prod.yml logs app

# 检查网络连接
docker-compose -f docker-compose.prod.yml exec nginx ping app

# 重启应用
docker-compose -f docker-compose.prod.yml restart app
```

### SSL/TLS 证书错误

```bash
# 检查证书文件是否存在
ls -la ssl/

# 验证证书格式
openssl x509 -in ssl/cert.pem -text -noout

# 检查证书过期日期
openssl x509 -enddate -noout -in ssl/cert.pem
```

### 内存或 CPU 使用过高

```bash
# 查看容器资源使用
docker stats

# 检查 docker-compose.prod.yml 中的资源限制
# 可以根据需要调整 deploy.resources
```

## 资源限制

当前配置的资源限制（可根据需要调整）：

**应用容器 (app)：**
- CPU 限制：1 核心
- 内存限制：512MB
- CPU 预留：0.5 核心
- 内存预留：256MB

**Nginx 容器 (nginx)：**
- CPU 限制：0.5 核心
- 内存限制：256MB
- CPU 预留：0.25 核心
- 内存预留：128MB

在 `docker-compose.prod.yml` 中修改：

```yaml
deploy:
  resources:
    limits:
      cpus: '1'      # 修改这里
      memory: 512M   # 修改这里
```

## 生产环境最佳实践

1. **环境变量管理**
   - 不要在 `.env.local` 中存储敏感信息
   - 使用容器编排平台的密钥管理（如 Kubernetes Secrets）
   - 定期轮换 API 密钥

2. **日志管理**
   - 配置日志轮转防止磁盘填满
   - 使用集中式日志收集（如 ELK Stack）
   - 监控错误日志中的问题

3. **监控和告警**
   ```bash
   # 监控容器状态
   docker-compose -f docker-compose.prod.yml logs --follow

   # 或使用第三方工具
   # - Prometheus + Grafana
   # - DataDog
   # - New Relic
   ```

4. **备份和恢复**
   ```bash
   # 备份数据（如果有卷）
   docker run --rm -v polymarket_data:/data \
     -v $(pwd)/backup:/backup \
     alpine tar czf /backup/backup.tar.gz -C /data .
   ```

5. **定期更新**
   ```bash
   # 拉取最新的 base 镜像
   docker pull node:18-alpine
   docker pull nginx:1.27-alpine

   # 重新构建
   docker-compose -f docker-compose.prod.yml build --no-cache
   docker-compose -f docker-compose.prod.yml up -d
   ```

## 高可用性部署

对于需要高可用性的生产环境，考虑：

1. **使用 Kubernetes** 代替 Docker Compose
2. **配置多个副本**（pod replicas）
3. **使用负载均衡器**（Nginx Ingress 或云平台 LB）
4. **持久化存储**（如需要）
5. **自动扩展**（根据负载）

参考文档：https://kubernetes.io/docs/concepts/configuration/overview/

## 获取帮助

- Docker 官方文档：https://docs.docker.com/
- Docker Compose 文档：https://docs.docker.com/compose/
- Nginx 文档：https://nginx.org/en/docs/
- Next.js 部署指南：https://nextjs.org/docs/deployment
