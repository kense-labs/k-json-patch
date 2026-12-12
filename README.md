# k-json-patch

K 语言的文档补丁应用库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

实现 JSON Patch 的单次 replace，保留路径外原文字节，支持根节点。尚无 add、remove、move 和批量补丁。

## 使用

```k
import json_patch from "kense-labs/k-json-patch@main";
```

[实际接口](json_patch.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为8 个数组位置分别以合法与非法 JSON 替换，并覆盖越界路径。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
