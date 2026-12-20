# 有限域契约验证

- 实现提交 `d981b83964d6f9015540463750f9e5b633d2e3f7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为MSSQL T-SQL 批处理事务引擎，按批执行增减余额操作，支持原子回滚，任何语句失败不留部分可见状态。
- [独立判据及枚举](model.k) 生成 45 个观察值，期望为真的有 21 个，为假的有 24 个。
- 输入边界为初始余额 0..3、语句数 0..4、操作序列组合共 80 组批处理场景。
- 契约文件 SHA-256 为 `9daa567982ea5764b26a883205e488ed9e863eee5c917e0fcd75ebf00711feff`。

## 结果

```text
states: 89 generated, 45 distinct, 0 left on queue, depth 2
actions (times enabled): Done=44 Evaluate=44
VERDICT: PASS
states: 91 generated, 46 distinct, 0 left on queue, depth 2
actions (times enabled): Done=45 Evaluate=45
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if count <= 0 || count > 8 {` 改为 `    if count <= 0 || count >= 8 {` 后，第 10 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
