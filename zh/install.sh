#!/data/data/com.termux/files/usr/bin/bash

termux-wake-lock

set -euo pipefail

RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
NC='\033[0m'

info()    { printf "${BLUE}ℹ️  %s${NC}\n" "$*"; }
success() { printf "${GREEN}✓  %s${NC}\n" "$*"; }
warning() { printf "${YELLOW}⚠  %s${NC}\n" "$*"; }
error()   { printf "${RED}✗  %s${NC}\n" "$*" >&2; }

#  主流程

clear
cat << 'EOF'
╔══════════════════════════════════════════════╗
║        Memos + Memogram 一键部署脚本         ║
║           适用于 Termux (arm64)              ║
╚══════════════════════════════════════════════╝

EOF

info "开始安装..."

WORK_DIR="usememos"

if [[ -d "$WORK_DIR" ]]; then
    warning "已存在目录 $WORK_DIR"
    read -p "是否删除并重新安装？(y/N) " -n 1 choice
    echo
    if [[ "$choice" =~ ^[Yy]$ ]]; then
        rm -rf "$WORK_DIR"
    else
        error "已取消，退出。"
        exit 1
    fi
fi

mkdir -p "$WORK_DIR"
cd "$WORK_DIR" || { error "无法进入 $WORK_DIR"; exit 1; }

info "更新并安装基础工具..."
pkg update -y && pkg upgrade -y
pkg install -y proot which resolv-conf wget tar

success "工具安装完成"

info "下载 memos (v0.24.0 linux arm64)..."
wget -q --show-progress "https://github.com/usememos/memos/releases/download/v0.24.0/memos_v0.24.0_linux_arm64.tar.gz"

info "解压..."
tar zxf memos_v0.24.0_linux_arm64.tar.gz
mv memos memos 2>/dev/null || true   # 确保最终文件名为 memos
rm -f memos_v0.24.0_linux_arm64.tar.gz

info "下载 memogram (v0.2.0 linux arm64)..."
wget -q --show-progress "https://github.com/usememos/telegram-integration/releases/download/v0.2.0/memogram_v0.2.0_linux_arm64.tar.gz"

info "解压..."
tar zxf memogram_v0.2.0_linux_arm64.tar.gz
mv memogram memogram 2>/dev/null || true   # 确保最终文件名为 memogram
rm -f memogram_v0.2.0_linux_arm64.tar.gz

success "程序下载与解压完成"

OUTPUT_FILE=".env"

echo
info "请输入配置（直接回车使用默认值）："
echo

read -r -p "Telegram Bot Token : " BOT_TOKEN
[[ -z "$BOT_TOKEN" ]] && { error "Bot Token 不能为空"; exit 1; }

read -r -p "Memos 地址 [默认 localhost:8081] : " SERVER_ADDR
SERVER_ADDR=${SERVER_ADDR:-localhost:8081}

read -r -p "允许的 Telegram 用户名 (逗号分隔) : " ALLOWED_USERNAMES
ALLOWED_USERNAMES=${ALLOWED_USERNAMES:-""}

cat > "$OUTPUT_FILE" << EOF
SERVER_ADDR=${SERVER_ADDR}
BOT_TOKEN=${BOT_TOKEN}
BOT_PROXY_ADDR=https://api.telegram.org
ALLOWED_USERNAMES=${ALLOWED_USERNAMES}
EOF

success "已生成 ${OUTPUT_FILE}"

wget -q --show-progress "https://raw.githubusercontent.com/ac227/memos-in-termux/refs/heads/main/zh/run.sh"

chmod +x run.sh

echo
success "安装完成！"
echo
cat << EOF
下一步如何运行：

  cd ${WORK_DIR}
  ./run.sh

  访问地址： http://${SERVER_ADDR}

祝使用愉快！
EOF
