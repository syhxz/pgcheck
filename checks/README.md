# PostgreSQL 巡检脚本

## 检查项总览

| 类别 | 检查项 | 说明 | 告警阈值 |
|------|--------|------|---------|
| **01_health** | invalid_indexes | 无效索引 | 存在 = CRITICAL |
| | xid_wraparound_risk | XID 回卷风险 | >70% WARNING, >85% CRITICAL |
| | multixid_wraparound_risk | MultiXID 回卷风险 | >70% WARNING, >85% CRITICAL |
| | critical_settings | 关键参数检查 | fsync=off = CRITICAL |
| | deadlock_detection | 死锁检测 | >0 = WARNING, >100 = CRITICAL |
| **02_connections** | connection_summary | 连接数汇总 | >80% WARNING, >90% CRITICAL |
| | long_transactions | 长事务 | >5min WARNING, >30min CRITICAL |
| | idle_in_transaction | 空闲事务 | >60s WARNING, >5min CRITICAL |
| | blocking_locks | 锁等待 | 存在 = WARNING, >5min = CRITICAL |
| | lock_tree | 递归锁等待树 | 信息类 |
| **03_performance** | cache_hit_ratio | 缓存命中率 | <99% WARNING, <95% CRITICAL |
| | top_sql_by_time | Top SQL | 信息类（需 pg_stat_statements） |
| | temp_files | 临时文件 | >1GB WARNING, >10GB CRITICAL |
| | checkpoint_stats | Checkpoint 统计 | req > timed = WARNING |
| | wait_events | 等待事件分布 | 信息类 |
| **04_maintenance** | table_bloat | 表膨胀 | >30% WARNING, >50% CRITICAL |
| | index_bloat | 索引膨胀 | bytes_per_row > 100 = WARNING |
| | vacuum_needed | 需 VACUUM 的表 | dead_pct > 20% = WARNING |
| | analyze_needed | 需 ANALYZE 的表 | mod > 10% = WARNING |
| | unused_indexes | 未使用索引 | idx_scan=0 且 >1MB |
| | duplicate_indexes | 重复索引 | 存在 = WARNING |
| | integer_pk_risk | 整数PK容量风险 | int4 = WARNING |
| **05_storage** | database_size | 数据库大小 | 信息类 |
| | table_size_top | Top 20 大表 | 信息类 |
| | index_size_top | Top 20 大索引 | 信息类 |
| | sequence_exhaustion | 序列用尽风险 | >50% WARNING, >75% CRITICAL |
| **06_replication** | replication_status | 复制状态 | 非 streaming = CRITICAL |
| | replication_slots | 复制槽状态 | inactive = WARNING |
| | slot_lag | 复制槽延迟 | >10GB WARNING, >50GB CRITICAL |
| | wal_archive | WAL 归档状态 | failed_count > 0 = WARNING |

## 使用方法

```bash
# 一键全量巡检
./pgcheck.sh

# 指定连接参数
./pgcheck.sh --host 10.0.1.5 --port 5432 --user monitor --dbname myapp

# 只检查健康状态
./pgcheck.sh --check 01_health

# 输出 Markdown 报告
./pgcheck.sh --format markdown > report_$(date +%Y%m%d).md
```

## 前置要求

- PostgreSQL 客户端工具 (`psql`)
- 监控用户需要以下权限：
  ```sql
  GRANT pg_monitor TO monitor_user;
  -- 或者单独授权：
  GRANT pg_read_all_stats TO monitor_user;
  GRANT EXECUTE ON FUNCTION pg_stat_file(text) TO monitor_user;
  ```
- 推荐安装 `pg_stat_statements` 扩展

## 自定义告警阈值

修改对应 SQL 文件中的 CASE WHEN 条件即可。例如修改 XID 回卷告警阈值：
```sql
-- 将 70% 改为 60%
WHEN age(datfrozenxid) > 2147483648 * 0.60 THEN 'WARNING'
```

## 添加自定义检查

1. 在对应类别目录下创建新的 `.sql` 文件
2. 文件第一行格式：`-- Check: 检查项名称`
3. SQL 输出至少包含 `status` 列（值为 OK/WARNING/CRITICAL）
4. 重新运行 `pgcheck.sh` 即可自动包含新检查

## 定时执行

```bash
# crontab - 每天早上 8 点执行巡检
0 8 * * * /opt/pg-toolkit/checks/pgcheck.sh --format markdown > /var/log/pg_check/$(date +\%Y\%m\%d).md 2>&1
```
