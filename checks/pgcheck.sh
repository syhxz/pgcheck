#!/bin/bash
# ============================================================
# PostgreSQL 每日巡检脚本
# 用途：一键执行所有巡检 SQL，生成健康报告
# 兼容：PostgreSQL 14-17
# ============================================================

set -euo pipefail

# 默认参数（优先使用环境变量）
PG_HOST="${PGHOST:-127.0.0.1}"
PG_PORT="${PGPORT:-5432}"
PG_USER="${PGUSER:-postgres}"
PG_DB="${PGDATABASE:-postgres}"
FORMAT="table"
CHECK_CATEGORY=""
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SQL_DIR="${SCRIPT_DIR}/sql"

# 颜色定义
RED="\033[0;31m"
YELLOW="\033[0;33m"
GREEN="\033[0;32m"
NC="\033[0m"

# 计数器
TOTAL_CHECKS=0
WARNING_COUNT=0
CRITICAL_COUNT=0

# 帮助信息
usage() {
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  --host HOST       数据库主机 (默认: \$PGHOST 或 127.0.0.1)"
    echo "  --port PORT       数据库端口 (默认: \$PGPORT 或 5432)"
    echo "  --user USER       数据库用户 (默认: \$PGUSER 或 postgres)"
    echo "  --dbname DB       数据库名称 (默认: \$PGDATABASE 或 postgres)"
    echo "  --format FMT      输出格式: table|markdown|json (默认: table)"
    echo "  --check CATEGORY  只执行指定类别 (如: 01_health, 02_connections)"
    echo "  --help            显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0"
    echo "  $0 --host 10.0.1.5 --dbname myapp --format markdown"
    echo "  $0 --check 01_health"
    exit 0
}

# 参数解析
while [[ $# -gt 0 ]]; do
    case "$1" in
        --host)    PG_HOST="$2"; shift 2;;
        --port)    PG_PORT="$2"; shift 2;;
        --user)    PG_USER="$2"; shift 2;;
        --dbname)  PG_DB="$2"; shift 2;;
        --format)  FORMAT="$2"; shift 2;;
        --check)   CHECK_CATEGORY="$2"; shift 2;;
        --help)    usage;;
        *)         echo "未知参数: $1"; usage;;
    esac
done

# psql 连接参数
PSQL_OPTS="-h ${PG_HOST} -p ${PG_PORT} -U ${PG_USER} -d ${PG_DB} -X --no-psqlrc"

# 检查 psql 连接
check_connection() {
    if ! psql ${PSQL_OPTS} -c "SELECT 1" > /dev/null 2>&1; then
        echo -e "${RED}[ERROR] 无法连接到 PostgreSQL: ${PG_HOST}:${PG_PORT}/${PG_DB}${NC}"
        exit 1
    fi
}

# 获取 PG 版本
get_pg_version() {
    psql ${PSQL_OPTS} -t -A -c "SHOW server_version_num" 2>/dev/null | tr -d ' '
}

# 打印分隔线
print_separator() {
    if [[ "$FORMAT" == "markdown" ]]; then
        echo ""
        echo "---"
        echo ""
    else
        echo "================================================================"
    fi
}

# 打印标题
print_title() {
    local title="$1"
    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))
    if [[ "$FORMAT" == "markdown" ]]; then
        echo "### ${title}"
        echo ""
    else
        echo -e "\n${GREEN}[CHECK ${TOTAL_CHECKS}] ${title}${NC}"
        print_separator
    fi
}

# 执行 SQL 文件
run_sql_file() {
    local sql_file="$1"
    local check_name
    check_name=$(head -1 "$sql_file" | sed 's/^-- Check: //')
    
    print_title "$check_name"
    
    local output
    if [[ "$FORMAT" == "markdown" ]]; then
        output=$(psql ${PSQL_OPTS} --html -f "$sql_file" 2>/dev/null || echo "执行失败")
        echo "\`\`\`"
        psql ${PSQL_OPTS} -f "$sql_file" 2>/dev/null || echo "执行失败"
        echo "\`\`\`"
    else
        output=$(psql ${PSQL_OPTS} -f "$sql_file" 2>/dev/null || echo "执行失败")
        echo "$output"
    fi
    
    # 统计告警
    if grep -qi "CRITICAL" <<< "$output"; then
        CRITICAL_COUNT=$((CRITICAL_COUNT + 1))
    fi
    if grep -qi "WARNING" <<< "$output"; then
        WARNING_COUNT=$((WARNING_COUNT + 1))
    fi
    
    echo ""
}

# 执行一个目录下的所有 SQL
run_category() {
    local category_dir="$1"
    local category_name
    category_name=$(basename "$category_dir")
    
    if [[ "$FORMAT" == "markdown" ]]; then
        echo "## ${category_name}"
        echo ""
    else
        echo ""
        echo -e "${YELLOW}======== ${category_name} ========${NC}"
    fi
    
    for sql_file in "${category_dir}"/*.sql; do
        if [[ -f "$sql_file" ]]; then
            run_sql_file "$sql_file"
        fi
    done
}

# 打印报告头
print_header() {
    local pg_version
    pg_version=$(get_pg_version)
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    if [[ "$FORMAT" == "markdown" ]]; then
        echo "# PostgreSQL 每日巡检报告"
        echo ""
        echo "| 项目 | 值 |"
        echo "|------|-----|"
        echo "| 时间 | ${timestamp} |"
        echo "| 主机 | ${PG_HOST}:${PG_PORT} |"
        echo "| 数据库 | ${PG_DB} |"
        echo "| PG 版本 | ${pg_version} |"
        echo ""
    else
        echo "╔══════════════════════════════════════════╗"
        echo "║    PostgreSQL 每日巡检报告               ║"
        echo "╠══════════════════════════════════════════╣"
        echo "║  时间: ${timestamp}"
        echo "║  主机: ${PG_HOST}:${PG_PORT}"
        echo "║  数据库: ${PG_DB}"
        echo "║  PG 版本: ${pg_version}"
        echo "╚══════════════════════════════════════════╝"
    fi
}

# 打印汇总
print_summary() {
    echo ""
    if [[ "$FORMAT" == "markdown" ]]; then
        echo "## 巡检汇总"
        echo ""
        echo "| 指标 | 值 |"
        echo "|------|-----|"
        echo "| 总检查项 | ${TOTAL_CHECKS} |"
        echo "| CRITICAL | ${CRITICAL_COUNT} |"
        echo "| WARNING | ${WARNING_COUNT} |"
        echo "| OK | $((TOTAL_CHECKS - WARNING_COUNT - CRITICAL_COUNT)) |"
    else
        echo "╔══════════════════════════════════════════╗"
        echo "║              巡检汇总                    ║"
        echo "╠══════════════════════════════════════════╣"
        echo -e "║  总检查项: ${TOTAL_CHECKS}"
        if [[ $CRITICAL_COUNT -gt 0 ]]; then
            echo -e "║  ${RED}CRITICAL: ${CRITICAL_COUNT}${NC}"
        else
            echo "║  CRITICAL: 0"
        fi
        if [[ $WARNING_COUNT -gt 0 ]]; then
            echo -e "║  ${YELLOW}WARNING:  ${WARNING_COUNT}${NC}"
        else
            echo "║  WARNING:  0"
        fi
        echo -e "║  ${GREEN}OK:       $((TOTAL_CHECKS - WARNING_COUNT - CRITICAL_COUNT))${NC}"
        echo "╚══════════════════════════════════════════╝"
    fi
}

# ============ 主流程 ============

check_connection
print_header

if [[ -n "$CHECK_CATEGORY" ]]; then
    # 只执行指定类别
    if [[ -d "${SQL_DIR}/${CHECK_CATEGORY}" ]]; then
        run_category "${SQL_DIR}/${CHECK_CATEGORY}"
    else
        echo -e "${RED}[ERROR] 类别不存在: ${CHECK_CATEGORY}${NC}"
        echo "可用类别: $(ls -1 "${SQL_DIR}" | tr '\n' ' ')"
        exit 1
    fi
else
    # 按目录顺序执行所有类别
    for category_dir in "${SQL_DIR}"/*/; do
        if [[ -d "$category_dir" ]]; then
            run_category "$category_dir"
        fi
    done
fi

print_summary
