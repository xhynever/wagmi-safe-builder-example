# 快速启动指南

## 开发环境

### 启动开发服务器
```bash
npm run dev
```

访问：
- `http://localhost:3000` - 本机访问
- `http://192.168.2.216:3000` - 局域网访问（已配置）
- 其他 IP：修改 `ALLOWED_DEV_ORIGINS` 环境变量并重启

## 生产环境

### 方案 1: 本地直接运行（简单部署）

```bash
# 构建
npm run build

# 启动（监听所有网卡）
npm run start
```

访问：`http://your-ip:3000`

**注意：** 此方案不建议用于生产，因为：
- 无 SSL/TLS 加密
- 无缓存优化
- 无跨域保护

### 方案 2: Docker 部署（推荐）

#### 不含反向代理
```bash
docker-compose up -d
```

#### 含 Nginx 反向代理（最佳实践）
```bash
docker-compose -f docker-compose.prod.yml up -d
```

需要先配置：
```bash
# 创建 SSL 目录
mkdir -p ssl

# 生成自签名证书（测试用）
openssl req -x509 -newkey rsa:4096 -keyout ssl/key.pem -out ssl/cert.pem -days 365 -nodes

# 或使用 Let's Encrypt（生产环境）
# 使用 Certbot 申请证书，放在 ssl/ 目录
```

然后修改 `nginx/nginx.conf` 中的 SSL 证书路径。

## 环境变量

### 开发环境配置（`.env.local`）
```bash
POLYMARKET_BUILDER_API_KEY=...
POLYMARKET_BUILDER_SECRET=...
POLYMARKET_BUILDER_PASSPHRASE=...
NEXT_PUBLIC_POLYGON_RPC_URL=https://polygon-rpc.com

# 可选：添加允许的开发来源
ALLOWED_DEV_ORIGINS=localhost:3000,127.0.0.1:3000,192.168.2.216:3000
```

### 生产环境配置（Docker `.env.local`）
```bash
POLYMARKET_BUILDER_API_KEY=...
POLYMARKET_BUILDER_SECRET=...
POLYMARKET_BUILDER_PASSPHRASE=...
NEXT_PUBLIC_POLYGON_RPC_URL=https://polygon-rpc.com
NODE_ENV=production
```

## 部署对比

| 方案 | 开发难度 | 生产就绪度 | CORS 处理 |
|------|--------|---------|---------|
| npm run dev | 极易 | ❌ | allowedDevOrigins |
| npm run start | 易 | ⚠️ | 无 |
| Docker | 中 | ✅ | Nginx |
| Docker + Nginx | 中 | ✅ | Nginx |
| CDN (Cloudflare) | 中 | ✅ | CDN 处理 |

## 常见操作

### 查看日志
```bash
# Docker Compose
docker-compose logs -f app

# 带 Nginx
docker-compose -f docker-compose.prod.yml logs -f app
docker-compose -f docker-compose.prod.yml logs -f nginx
```

### 停止服务
```bash
docker-compose down
docker-compose -f docker-compose.prod.yml down
```

### 重建镜像
```bash
docker-compose build
docker-compose -f docker-compose.prod.yml build
```

### 进入容器
```bash
docker-compose exec app sh
docker-compose -f docker-compose.prod.yml exec app sh
```

## 故障排除

### 无法访问应用
1. 检查防火墙是否开放端口
2. 确认容器是否正常运行：`docker ps`
3. 查看日志：`docker-compose logs`

### CORS 错误（开发环境）
1. 确认 IP 已添加到 `ALLOWED_DEV_ORIGINS`
2. 重启开发服务器：`npm run dev`

### CORS 错误（生产环境）
1. 检查 Nginx 配置
2. 重启 Nginx：`docker-compose -f docker-compose.prod.yml restart nginx`

### SSL/TLS 错误
1. 确认证书文件存在于 `ssl/` 目录
2. 检查 `nginx/nginx.conf` 中的证书路径
3. 证书格式必须是 `.pem`

## 进阶配置

详见各配置文件：
- `next.config.ts` - Next.js 配置
- `nginx/nginx.conf` - Nginx 配置
- `docker-compose.yml` - 开发环境 Docker
- `docker-compose.prod.yml` - 生产环境 Docker
- `PRODUCTION_SETUP.md` - 完整的生产指南
