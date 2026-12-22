# 有限域契约验证

- 实现提交 `3d612a52f8ec00e20889632b78362186a2569e32`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为大小写无关子序列模糊评分器，按首字匹配、词边界、连续命中加分并扣除间隔惩罚；非子序列明确判为未命中。
- [独立判据及枚举](model.k) 生成 18 个观察值，期望为真的有 10 个，为假的有 8 个。
- 输入边界为枚举匹配与非匹配查询对、词边界与连续前缀样本，校验命中判定及前缀/边界得分严格高于分散命中。
- 契约文件 SHA-256 为 `67dd65469dfa3b8a1ac674b4745670ad91c865da2d7a547dccdd836540423c5b`。

## 结果

```text
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
states: 37 generated, 19 distinct, 0 left on queue, depth 2
actions (times enabled): Done=18 Evaluate=18
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if text_fuzzy_core::to_lower_ascii(target[t_idx]) == text_fuzzy_core::to_lower_ascii(query[q_idx]) {
            if first_pos < 0 { first_pos = t_idx; }
            score += 10;
            if t_idx == 0 {
                score += 8;
            } else if text_fuzzy_core::is_sep(target[t_idx - 1]) || (text_fuzzy_core::is_lower(target[t_idx - 1]) && text_fuzzy_core::is_upper(target[t_idx])) {
                score += 6;
            }
            if prev_pos >= 0 {
                if t_idx == prev_pos + 1 {
                    score += 5;
                } else {
                    score -= (t_idx - prev_pos - 1);
                }
            }
            prev_pos = t_idx;
            q_idx += 1;
        }
    }
    if q_idx == query.len {` 改为 `        if text_fuzzy_core::to_lower_ascii(target[t_idx]) == text_fuzzy_core::to_lower_ascii(query[q_idx]) {
            if first_pos < 0 { first_pos = t_idx; }
            score += 10;
            if t_idx == 0 {
                score += 8;
            } else if text_fuzzy_core::is_sep(target[t_idx - 1]) || (text_fuzzy_core::is_lower(target[t_idx - 1]) && text_fuzzy_core::is_upper(target[t_idx])) {
                score += 6;
            }
            if prev_pos >= 0 {
                if t_idx == prev_pos + 1 {
                    score += 5;
                } else {
                    score -= (t_idx - prev_pos - 1);
                }
            }
            prev_pos = t_idx;
            q_idx += 1;
        }
    }
    if q_idx > query.len {` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
