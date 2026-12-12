# 有限域契约验证

- 实现提交 `3789958c4f3f4937979fb48fa4fecf7ab9c43802`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为小端 ELF64 可重定位对象。按名称查区段和其静态符号表条目的文件位置。对 NOBITS 只检查起点，不将逻辑大小作为文件字节数。仅验证范围和查询所需结构，允许重叠，不执行对象，不校验重定位或调试信息语义。未支持扩展编号、大端与 ELF32。端到端内嵌 Clang 生成的最小和调试对象，覆盖每个截断前缀。
- [独立判据及枚举](model.k) 生成 180 个观察值，期望为真的有 36 个，为假的有 144 个。
- 输入边界为在 408 字节编译器产物中，将 .text 文件偏移改为 401–410，大小 0–8，并独立设置最高位。以离文件末尾剩余 7 字节为基准检查合法性、符号条目位置与失败时旧结果保留。
- 契约文件 SHA-256 为 `c2004be6a71ce05173e342b91d0fea5c923dd394d454bc55e6886dc006354d84`。

## 结果

```text
states: 359 generated, 180 distinct, 0 left on queue, depth 2
actions (times enabled): Done=179 Evaluate=179
VERDICT: PASS
states: 361 generated, 181 distinct, 0 left on queue, depth 2
actions (times enabled): Done=180 Evaluate=180
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `size <= total - off` 改为 `size <= total - off + 1` 后，第 16 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
