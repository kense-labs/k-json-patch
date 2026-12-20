# k-json-patch

K0223 · 文档补丁应用 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

实现 JSON Patch 的单次 replace，保留路径外原文字节，支持根节点。尚无 add、remove、move 和批量补丁。

## 架构与安装

公开接口与实现位于 [`json_patch.k`](json_patch.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import json_patch;`：

```sh
k add kense-labs/k-json-patch --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](json_patch.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：8 个数组位置分别以合法与非法 JSON 替换，并覆盖越界路径。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
