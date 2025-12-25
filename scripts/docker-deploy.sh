#!/bin/bash

# Docker 部署助手脚本
# 提供常见的部署操作

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 配置
DOCKER_COMPOSE_FILE="docker-compose.prod.yml"
APP_NAME="Polymarket Safe Trader"

# 打印带颜色的消息
print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# 显示帮助信息
show_help() {
    cat << EOF
${BLUE}========================================${NC}
${BLUE}Docker 部署助手脚本${NC}
${BLUE}========================================${NC}

用法: $0 <命令> [选项]

命令:
  start       启动服务
  stop        停止服务
  restart     重启服务
  logs        查看日志
  status      查看服务状态
  build       构建镜像
  rebuild     重新构建镜像（清除缓存）
  clean       停止并删除容器
  shell       进入容器 shell
  config      检查配置
  health      检查健康状态
  help        显示此帮助信息

示例:
  $0 start
  $0 logs app
  $0 restart nginx
  $0 shell app

${YELLOW}注意：${NC}
  - 需要 Docker 和 Docker Compose 已安装
  - 需要 .env.local 文件配置
  - 默认使用 docker-compose.prod.yml

EOF
}

# 检查依赖
check_dependencies() {
    print_info "检查依赖..."

    if ! command -v docker &> /dev/null; then
        print_error "Docker 未安装或不在 PATH 中"
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose 未安装或不在 PATH 中"
        exit 1
    fi

    if [ ! -f "$DOCKER_COMPOSE_FILE" ]; then
        print_error "找不到 $DOCKER_COMPOSE_FILE"
        exit 1
    fi

    if [ ! -f ".env.local" ]; then
        print_warning ".env.local 文件不存在，使用默认配置"
        # 可选：从 .env.example 复制
        # cp .env.example .env.local
    fi

    print_success "依赖检查完成"
}

# 启动服务
start_service() {
    print_info "启动 $APP_NAME..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" up -d

    echo ""
    print_info "等待服务就绪（30 秒）..."
    sleep 30

    print_success "$APP_NAME 已启动"
    echo ""
    status_service
}

# 停止服务
stop_service() {
    print_info "停止 $APP_NAME..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" stop
    print_success "$APP_NAME 已停止"
}

# 重启服务
restart_service() {
    local service=$1
    if [ -z "$service" ]; then
        print_info "重启所有服务..."
        docker-compose -f "$DOCKER_COMPOSE_FILE" restart
        print_success "所有服务已重启"
    else
        print_info "重启服务：$service..."
        docker-compose -f "$DOCKER_COMPOSE_FILE" restart "$service"
        print_success "$service 已重启"
    fi
}

# 查看日志
view_logs() {
    local service=$1
    if [ -z "$service" ]; then
        print_info "显示所有日志（按 Ctrl+C 退出）..."
        docker-compose -f "$DOCKER_COMPOSE_FILE" logs -f
    else
        print_info "显示 $service 日志（按 Ctrl+C 退出）..."
        docker-compose -f "$DOCKER_COMPOSE_FILE" logs -f "$service"
    fi
}

# 查看状态
status_service() {
    print_info "服务状态:"
    echo ""
    docker-compose -f "$DOCKER_COMPOSE_FILE" ps
    echo ""

    # 检查容器健康状态
    local app_health=$(docker-compose -f "$DOCKER_COMPOSE_FILE" ps app | grep -o "healthy\|unhealthy\|starting" || echo "unknown")
    local nginx_health=$(docker-compose -f "$DOCKER_COMPOSE_FILE" ps nginx | grep -o "healthy\|unhealthy\|starting" || echo "unknown")

    echo "健康状态:"
    echo "  应用: $app_health"
    echo "  Nginx: $nginx_health"
}

# 构建镜像
build_image() {
    print_info "构建镜像..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" build
    print_success "镜像构建完成"
}

# 重新构建镜像（清除缓存）
rebuild_image() {
    print_info "重新构建镜像（清除缓存）..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" build --no-cache
    print_success "镜像重建完成"
}

# 清理
clean_service() {
    print_warning "此操作将停止并删除所有容器"
    read -p "确认继续？(y/N) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "删除容器..."
        docker-compose -f "$DOCKER_COMPOSE_FILE" down
        print_success "清理完成"
    else
        print_info "已取消"
    fi
}

# 进入容器 shell
enter_shell() {
    local service=${1:-app}
    print_info "进入 $service 容器（输入 exit 退出）..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" exec "$service" sh
}

# 检查配置
check_config() {
    echo ""
    print_info "Docker Compose 配置检查..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" config > /dev/null
    print_success "配置有效"

    echo ""
    print_info "Nginx 配置检查..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" exec nginx nginx -t 2>/dev/null || print_warning "无法连接到容器，请先启动服务"

    echo ""
    print_info "环境变量:"
    if [ -f ".env.local" ]; then
        grep -v "^#" .env.local | grep -v "^$" | sed 's/=.*/=***/' || true
    else
        print_warning ".env.local 不存在"
    fi
}

# 健康检查
health_check() {
    print_info "执行健康检查..."
    echo ""

    # 检查 HTTP 连接
    print_info "检查 HTTP 连接..."
    if curl -s -o /dev/null -w "%{http_code}" http://localhost > /dev/null 2>&1; then
        print_success "HTTP 连接正常"
    else
        print_warning "HTTP 连接失败，服务可能未启动"
    fi

    # 检查 API 端点
    print_info "检查 API 端点..."
    if curl -s http://localhost/api/polymarket/markets > /dev/null 2>&1; then
        print_success "API 端点正常"
    else
        print_warning "无法访问 API 端点"
    fi

    echo ""
    print_info "容器状态:"
    docker-compose -f "$DOCKER_COMPOSE_FILE" ps
}

# 主程序
main() {
    if [ $# -eq 0 ]; then
        show_help
        exit 0
    fi

    local command=$1
    local args=${@:2}

    case $command in
        start)
            check_dependencies
            start_service
            ;;
        stop)
            stop_service
            ;;
        restart)
            restart_service $args
            ;;
        logs)
            view_logs $args
            ;;
        status)
            status_service
            ;;
        build)
            check_dependencies
            build_image
            ;;
        rebuild)
            check_dependencies
            rebuild_image
            ;;
        clean)
            clean_service
            ;;
        shell)
            enter_shell $args
            ;;
        config)
            config_check
            ;;
        health)
            health_check
            ;;
        help|-h|--help)
            show_help
            ;;
        *)
            print_error "未知命令: $command"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 运行
main "$@"
