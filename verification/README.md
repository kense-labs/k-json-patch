# 有限域契约验证

- 实现提交 `9be7da2b3eb648bfb305662e03ec83c1ba1e3165`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为实现 JSON Patch 的单次 replace，保留路径外原文字节，支持根节点。尚无 add、remove、move 和批量补丁。
- [独立判据及枚举](model.k) 生成 35 个观察值，期望为真的有 11 个，为假的有 24 个。
- 输入边界为8 个数组位置分别以合法与非法 JSON 替换，并覆盖越界路径。
- 契约文件 SHA-256 为 `4d6e5e2d9b6162014c7b5fe7cdaf2cf8cf2cab2451631e676e7c1af143f6edf0`。

## 结果

```text
states: 69 generated, 35 distinct, 0 left on queue, depth 2
actions (times enabled): Done=34 Evaluate=34
VERDICT: PASS
states: 71 generated, 36 distinct, 0 left on queue, depth 2
actions (times enabled): Done=35 Evaluate=35
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if !valid(value) { return str("invalid replacement at ", path); } return pointer_diagnostic(text, path);` 改为 `    if value.len == 0 { return str("invalid replacement at ", path); } return pointer_diagnostic(text, path);` 后，第 34 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
