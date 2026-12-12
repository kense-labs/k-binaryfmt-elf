# k-binaryfmt-elf

K1161 · 可执行链接格式 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

小端 ELF64 可重定位对象。按名称查区段和其静态符号表条目的文件位置。对 NOBITS 只检查起点，不将逻辑大小作为文件字节数。仅验证范围和查询所需结构，允许重叠，不执行对象，不校验重定位或调试信息语义。未支持扩展编号、大端与 ELF32。端到端内嵌 Clang 生成的最小和调试对象，覆盖每个截断前缀。

## 使用与验证

在消费项目运行 `k add kense-labs/k-binaryfmt-elf` 和 `k lock`，然后在源码中使用 `import binaryfmt_elf;`。

[实现](binaryfmt_elf.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

在 408 字节编译器产物中，将 .text 文件偏移改为 401–410，大小 0–8，并独立设置最高位。以离文件末尾剩余 7 字节为基准检查合法性、符号条目位置与失败时旧结果保留。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
