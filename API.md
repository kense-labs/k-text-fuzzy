# 模糊评分接口草案

建议导入名为 `text_fuzzy`。以下为讨论用伪签名，未承诺 K ABI。

```text
score_match(query: const u8[:], target: const u8[:], out: FuzzyMatch&) -> i64
score_match_case_sensitive(query: const u8[:], target: const u8[:], out: FuzzyMatch&) -> i64
match_positions(query: const u8[:], target: const u8[:], positions: i64[>..]&, out: FuzzyMatch&) -> i64
is_subsequence(query: const u8[:], target: const u8[:]) -> bool
compare_match(a: FuzzyMatch, b: FuzzyMatch) -> i64
fuzzy_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文本与字符偏移，首个夹具使用「为模糊评分构造最小有效文本与字符偏移，调用 score_match。对照组覆盖ASCII、汉字、组合音标与空串」 |
| 成功 | 返回文本结果与位置映射，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。无效序列返回首个错误的字节位置 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
