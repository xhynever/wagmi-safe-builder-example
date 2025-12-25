#!/bin/bash

# SSL 证书生成脚本
# 用于生成自签名证书（开发/测试环境）
# 生产环境应使用 Let's Encrypt 或其他 CA 颁发的证书

set -e

SSL_DIR="ssl"
CERT_FILE="$SSL_DIR/cert.pem"
KEY_FILE="$SSL_DIR/key.pem"
DAYS=365

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}===== SSL 证书生成工具 =====${NC}"
echo ""

# 创建 ssl 目录
if [ ! -d "$SSL_DIR" ]; then
    echo "创建 $SSL_DIR 目录..."
    mkdir -p "$SSL_DIR"
fi

# 检查是否已存在证书
if [ -f "$CERT_FILE" ] && [ -f "$KEY_FILE" ]; then
    echo -e "${YELLOW}警告：已存在证书文件${NC}"
    echo "路径："
    echo "  证书：$CERT_FILE"
    echo "  密钥：$KEY_FILE"
    echo ""
    read -p "是否要重新生成？(y/N) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "已取消"
        exit 0
    fi
    echo "删除旧证书..."
    rm -f "$CERT_FILE" "$KEY_FILE"
fi

echo -e "${GREEN}生成自签名 SSL 证书...${NC}"
echo "证书有效期：$DAYS 天"
echo ""

# 生成自签名证书
openssl req -x509 \
    -newkey rsa:4096 \
    -keyout "$KEY_FILE" \
    -out "$CERT_FILE" \
    -days "$DAYS" \
    -nodes \
    -subj "/C=CN/ST=Beijing/L=Beijing/O=Organization/CN=localhost"

echo ""
echo -e "${GREEN}✓ 证书生成完成！${NC}"
echo ""
echo "证书信息："
echo "  证书文件：$CERT_FILE"
echo "  密钥文件：$KEY_FILE"
echo "  有效期：$DAYS 天"
echo ""

# 显示证书信息
echo -e "${YELLOW}证书详情：${NC}"
openssl x509 -in "$CERT_FILE" -text -noout | grep -E "Subject:|Issuer:|Not Before|Not After"

echo ""
echo -e "${GREEN}提示：${NC}"
echo "1. 这是自签名证书，仅用于开发/测试环境"
echo "2. 生产环境应使用 Let's Encrypt 或其他权威 CA 的证书"
echo "3. 使用此证书会在浏览器中显示"不安全"警告，这是正常的"
echo ""
echo -e "${YELLOW}生产环境获取证书：${NC}"
echo "使用 Certbot 获取 Let's Encrypt 证书："
echo "  sudo certbot certonly --standalone -d your-domain.com"
echo "然后将证书文件复制到 ssl/ 目录"
echo ""
