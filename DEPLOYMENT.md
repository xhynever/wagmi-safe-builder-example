# 生产部署指南

## 修复的问题
已修复 TypeScript 编译错误：`useSafeDeployment` 不应接受参数。

## 生产构建

### 方式 1: 本地直接运行

```bash
# 构建应用
npm run build

# 运行生产服务器（监听 0.0.0.0:3000，可通过 IP 访问）
npm run start
```

### 方式 2: Docker 容器部署（推荐）

#### 前置条件
- 安装 Docker 和 Docker Compose

#### 构建镜像
```bash
docker build -t polymarket-safe-trader .
```

#### 运行容器
```bash
docker run -p 3000:3000 --env-file .env.local polymarket-safe-trader
```

#### 使用 Docker Compose
```bash
docker-compose up -d
```

查看日志：
```bash
docker-compose logs -f
```

停止服务：
```bash
docker-compose down
```

## 生成的文件

构建完成后会生成以下生产优化文件：
- `.next/` - Next.js 优化后的生产构建
- `node_modules/` - 依赖包

## 部署检查清单

- [ ] 确保 `.env.local` 文件包含所有必需的环境变量
- [ ] 验证生产服务器能正确启动
- [ ] 确认通过 IP 地址可以访问应用
- [ ] 测试所有 API 端点
- [ ] 检查数据库和外部 API 连接
- [ ] 配置反向代理（如 Nginx）如果需要
- [ ] 设置 SSL 证书

## 环境变量

需要在 `.env.local` 中配置的变量：
```
POLYMARKET_BUILDER_API_KEY=your_api_key
POLYMARKET_BUILDER_SECRET=your_secret
POLYMARKET_BUILDER_PASSPHRASE=your_passphrase
NEXT_PUBLIC_POLYGON_RPC_URL=https://polygon-rpc.com

# 可选：指定允许的来源（逗号分隔）
ALLOWED_ORIGINS=localhost:3000,127.0.0.1:3000,192.168.2.216:3000
```

## 跨域问题解决

### 开发环境（npm run dev）
当通过不同 IP 地址访问应用时，Next.js 可能会警告跨域问题。解决方案：

1. 配置文件已更新（`next.config.ts`），默认允许以下来源：
   - `localhost:3000`
   - `127.0.0.1:3000`
   - `192.168.2.216:3000`

2. 如果需要添加其他 IP，在 `.env.local` 中设置：
   ```
   ALLOWED_DEV_ORIGINS=localhost:3000,127.0.0.1:3000,your_ip:3000
   ```

3. 重启开发服务器使配置生效

### 生产环境（npm run start / Docker）
**生产环境不需要 `allowedDevOrigins` 配置**。使用反向代理处理：

- **Nginx**（推荐）
- **Apache**
- **Cloudflare CDN**
- **其他 CDN 服务**

详见 `PRODUCTION_SETUP.md` 获取完整配置示例。

#### 快速启动（带 Nginx）
```bash
docker-compose -f docker-compose.prod.yml up -d
```

## 故障排除

如果构建失败：
1. 清除依赖：`rm -rf node_modules package-lock.json`
2. 重新安装：`npm install`
3. 再次构建：`npm run build`

如果在访问应用时遇到问题：
1. 检查防火墙是否阻止了 3000 端口
2. 确保环境变量配置正确（特别是 `ALLOWED_ORIGINS`）
3. 查看应用日志输出
4. 确保重启了服务器以应用新配置
