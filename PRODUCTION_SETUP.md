# 生产环境设置指南

## 跨域问题处理

### 开发环境 (npm run dev)
- `allowedDevOrigins` 配置生效
- 允许来自配置的 IP/域名访问
- 通过 `ALLOWED_DEV_ORIGINS` 环境变量配置

### 生产环境 (npm run start / Docker)
生产环境**不需要** `allowedDevOrigins` 配置，使用以下方案之一：

## 方案一：使用 Nginx 反向代理（推荐）

这是最佳实践，提供以下好处：
- 处理 CORS 问题
- SSL/TLS 终止
- 负载均衡
- 缓存优化

### Nginx 配置示例

创建 `nginx.conf`：
```nginx
upstream nextjs {
    server app:3000;
}

server {
    listen 80;
    server_name your-domain.com *.your-domain.com;

    # 重定向到 HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your-domain.com *.your-domain.com;

    # SSL 证书配置
    ssl_certificate /etc/nginx/ssl/cert.pem;
    ssl_certificate_key /etc/nginx/ssl/key.pem;

    # 允许的来源（CORS）
    add_header Access-Control-Allow-Origin "https://your-domain.com" always;
    add_header Access-Control-Allow-Credentials "true" always;
    add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always;
    add_header Access-Control-Allow-Headers "Content-Type, Authorization" always;

    # 处理 OPTIONS 请求
    if ($request_method = 'OPTIONS') {
        return 204;
    }

    location / {
        proxy_pass http://nextjs;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Next.js 静态资源缓存
    location /_next/static {
        proxy_pass http://nextjs;
        proxy_cache_bypass off;
        expires 365d;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
}
```

### Docker Compose 配置（使用 Nginx）

```yaml
version: '3.8'

services:
  app:
    build: .
    expose:
      - "3000"
    environment:
      - NODE_ENV=production
      - NEXT_PUBLIC_POLYGON_RPC_URL=${NEXT_PUBLIC_POLYGON_RPC_URL}
    env_file:
      - .env.local
    restart: unless-stopped
    networks:
      - app-network

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
    depends_on:
      - app
    restart: unless-stopped
    networks:
      - app-network

networks:
  app-network:
    driver: bridge
```

## 方案二：使用 Apache 反向代理

```apache
<VirtualHost *:443>
    ServerName your-domain.com

    SSLEngine on
    SSLCertificateFile /etc/ssl/certs/cert.pem
    SSLCertificateKeyFile /etc/ssl/private/key.pem

    # 启用代理模块
    ProxyPreserveHost On
    ProxyPass / http://localhost:3000/
    ProxyPassReverse / http://localhost:3000/

    # CORS 头
    Header set Access-Control-Allow-Origin "https://your-domain.com"
    Header set Access-Control-Allow-Credentials "true"
    Header set Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS"
    Header set Access-Control-Allow-Headers "Content-Type, Authorization"

    # 处理 OPTIONS 请求
    RewriteEngine On
    RewriteCond %{REQUEST_METHOD} OPTIONS
    RewriteRule ^(.*)$ $1 [L]
</VirtualHost>
```

## 方案三：使用云平台 CDN（如 Cloudflare）

1. 将域名 DNS 指向 Cloudflare
2. 配置 Cloudflare Workers 或页面规则处理 CORS
3. Cloudflare 自动处理 SSL/TLS
4. 设置速率限制和 DDoS 防护

## 方案四：直接暴露应用（不推荐）

仅在开发或内网使用：
```bash
npm run build
npm run start -- -H 0.0.0.0
```

**缺点：**
- 无 SSL/TLS
- 无跨域保护
- 无缓存优化
- 直接暴露应用

## SSL/TLS 证书获取

### 免费证书（Let's Encrypt）

使用 Certbot：
```bash
# 使用 Nginx 插件
sudo certbot certonly --nginx -d your-domain.com

# 使用 standalone 插件
sudo certbot certonly --standalone -d your-domain.com
```

### 自签名证书（测试用）

```bash
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes
```

## 生产环境检查清单

- [ ] 使用反向代理（Nginx 或 Apache）
- [ ] 配置 SSL/TLS 证书
- [ ] 设置正确的 CORS 头
- [ ] 配置合适的 Cache-Control
- [ ] 启用 Gzip 压缩
- [ ] 设置速率限制
- [ ] 配置错误日志
- [ ] 设置健康检查
- [ ] 配置自动重启
- [ ] 监控应用性能
- [ ] 设置备份和恢复策略

## 常见问题

**Q: 生产环境是否需要 `allowedDevOrigins`？**
A: 不需要。生产环境应该使用反向代理处理所有跨域问题。

**Q: 如何在生产环境中支持多个域名？**
A: 在反向代理中配置多个 `server_name` 或使用正则表达式。

**Q: 如何处理 CORS 预检请求？**
A: 反向代理会自动处理 OPTIONS 请求，返回 204 No Content。

**Q: 需要修改 Next.js 代码来处理 CORS 吗？**
A: 不需要。使用反向代理处理 CORS 是最佳实践。
