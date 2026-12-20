# k-text-fuzzy

K0039 · 模糊评分 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

大小写无关子序列模糊评分器，按首字匹配、词边界、连续命中加分并扣除间隔惩罚；非子序列明确判为未命中。

## 架构与安装

根门面 [`text_fuzzy.k`](text_fuzzy.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import text_fuzzy;`：

```sh
k add kense-labs/k-text-fuzzy --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](text_fuzzy.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：枚举匹配与非匹配查询对、词边界与连续前缀样本，校验命中判定及前缀/边界得分严格高于分散命中。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
