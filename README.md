# k-binaryfmt-elf

K1161 · 可执行链接格式 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

小端 ELF64 可重定位对象。按名称查区段和其静态符号表条目的文件位置。对 NOBITS 只检查起点，不将逻辑大小作为文件字节数。仅验证范围和查询所需结构，允许重叠，不执行对象，不校验重定位或调试信息语义。未支持扩展编号、大端与 ELF32。端到端内嵌 Clang 生成的最小和调试对象，覆盖每个截断前缀。

## 架构与安装

公开接口与实现位于 [`binaryfmt_elf.k`](binaryfmt_elf.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import binaryfmt_elf;`：

```sh
k add kense-labs/k-binaryfmt-elf --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](binaryfmt_elf.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：在 408 字节编译器产物中，将 .text 文件偏移改为 401–410，大小 0–8，并独立设置最高位。以离文件末尾剩余 7 字节为基准检查合法性、符号条目位置与失败时旧结果保留。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
