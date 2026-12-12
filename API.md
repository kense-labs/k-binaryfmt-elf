# 可执行链接格式接口草案

建议导入名为 `binaryfmt_elf`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_sections(input, options) -> Result
elf_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 目标文件与区段范围，首个夹具使用「为可执行链接格式构造最小有效目标文件与区段范围，调用 read_sections。对照组覆盖编译最小对象和带调试段对象」 |
| 成功 | 返回结构元信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。异常偏移不得越过文件末尾 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
