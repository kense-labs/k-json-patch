# 有限域契约验证

- 实现提交 `a974b38bef3b50c0f00e4c584f4d13178612c906`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为实现 JSON Patch 的单次 replace，保留路径外原文字节，支持根节点。尚无 add、remove、move 和批量补丁。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 8 个，为假的有 24 个。
- 输入边界为8 个数组位置分别以合法与非法 JSON 替换，并覆盖越界路径。
- 契约文件 SHA-256 为 `a16b75969862beadf9baeea7b83f40ae3181d8f301f71eafb7c52d9f24fd8c3e`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if !valid(value) { return str("invalid replacement at ", path); } return pointer_diagnostic(text, path);` 改为 `    if value.len == 0 { return str("invalid replacement at ", path); } return pointer_diagnostic(text, path);` 后，第 16 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
