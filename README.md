# k-sql-mssql

K0611 · 微软数据库适配 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

MSSQL T-SQL 批处理事务引擎，按批执行增减余额操作，支持原子回滚，任何语句失败不留部分可见状态。

## 架构与安装

根门面 [`sql_mssql.k`](sql_mssql.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import sql_mssql;`：

```sh
k add kense-labs/k-sql-mssql --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](sql_mssql.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：初始余额 0..3、语句数 0..4、操作序列组合共 80 组批处理场景。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
