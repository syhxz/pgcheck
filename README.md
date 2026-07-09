# PostgreSQL DBA Toolkit

> PostgreSQL 数据库开发运维规范 + 每日巡检工具包，支持 Kiro / Claude Code / Amazon Quick 等 AI 智能体。

## 快速开始

```bash
# 1. 克隆项目
git clone <repo_url>
cd postgresql-dba-toolkit

# 2. 配置连接（或使用环境变量 PGHOST/PGPORT/PGUSER/PGDATABASE）
export PGHOST=127.0.0.1
export PGPORT=5432
export PGUSER=postgres
export PGDATABASE=mydb

# 3. 执行巡检
chmod +x checks/pgcheck.sh
./checks/pgcheck.sh
```

## 项目结构

```
postgresql-dba-toolkit/
├── README.md                    # 本文件
├── skills/
│   └── postgresql_best_practices.md   # PG 规范与最佳实践 (Skill 格式)
├── checks/
│   ├── README.md                # 巡检脚本详细说明
│   ├── pgcheck.sh        # 一键巡检主脚本
│   └── sql/
│       ├── 01_health/           # 可用性 & 健康（5 项）
│       ├── 02_connections/      # 连接 & 锁（5 项）
│       ├── 03_performance/      # 性能（5 项）
│       ├── 04_maintenance/      # 维护（7 项）
│       ├── 05_storage/          # 存储容量（4 项）
│       └── 06_replication/      # 复制 & 归档（4 项）
└── .kiro/
    └── rules/
        └── postgresql.md        # Kiro 规则引用
```

## 功能特性

### 巡检脚本（30 项检查）
- **可用性**：无效索引、XID/MultiXID 回卷风险、关键参数、死锁
- **连接**：连接使用率、长事务、空闲事务、锁等待/锁树
- **性能**：缓存命中率、Top SQL、临时文件、Checkpoint、等待事件
- **维护**：表/索引膨胀、VACUUM/ANALYZE 需求、未用索引、重复索引、整数PK风险
- **存储**：数据库/表/索引大小 Top 20、序列用尽风险
- **复制**：复制状态、复制槽、WAL 延迟、归档状态

### 规范文档（Skill 格式）
完整的 PostgreSQL 14-17 规范，覆盖：
- 开发规范（命名、表设计、索引、SQL、事务）
- 运维规范（参数配置、VACUUM、备份、监控、升级）
- 架构规范（高可用、读写分离、连接池、逻辑复制）
- 最佳实践（调优、DDL 安全、膨胀、迁移、分区）
- 安全规范（认证、加密、审计、RLS、注入防护）

## 集成方式

### Kiro
将项目放入工作区，`.kiro/rules/postgresql.md` 会自动被 Kiro 加载作为规则参考。

### Claude Code
在项目根目录创建 `CLAUDE.md`，引用规范：
```markdown
## PostgreSQL 规范
本项目的数据库开发运维规范见 `skills/postgresql_best_practices.md`，所有数据库相关决策请遵循该规范。
```

### Amazon Quick Agent
已创建 `PostgreSQL DBA` agent，参考文件为 `skills/postgresql_best_practices.md`。
从 agent 选择器中选择 "PostgreSQL DBA" 即可使用。

### 通用 AI 助手
将 `skills/postgresql_best_practices.md` 作为系统提示或知识库文件加载即可。

## 自定义

### 修改告警阈值
编辑对应 SQL 文件中的 `CASE WHEN` 条件。所有阈值都在 SQL 文件顶部注释中说明。

### 添加新检查项
1. 在 `checks/sql/{category}/` 目录下创建 `.sql` 文件
2. 第一行格式：`-- Check: 检查项名称`
3. SQL 输出包含 `status` 列（OK/WARNING/CRITICAL）

### 定时巡检
```bash
# crontab: 每天 8:00 生成 Markdown 报告
0 8 * * * /path/to/checks/pgcheck.sh --format markdown > /var/log/pg_daily_$(date +\%Y\%m\%d).md
```

## 兼容性

- PostgreSQL 14, 15, 16, 17
- 部分检查需要 `pg_stat_statements` 扩展
- 监控用户需要 `pg_monitor` 角色

## License

MIT
