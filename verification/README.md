# 有限域契约验证

- 实现提交 `4e98a9aa944feed37a3ce7b9cf03e330ea2412f8`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为数论变换多项式环：Z_3329[X]/(X^16+1) 上的 Cooley-Tukey 正向 NTT、Gentleman-Sande 逆向 INTT 与 Montgomery 约减，与教科书负循环卷积精确一致。
- [独立判据及枚举](model.k) 生成 72 个观察值，期望为真的有 24 个，为假的有 48 个。
- 输入边界为模式 (0=正常NTT乘/1=逆变换验证/2=非法模式) x 系数输入域 (0..3) x 越界系数标记 (0..1) x 偏移种子 (0..2) 共 72 组状态。
- 契约文件 SHA-256 为 `6a8258c6857a0e0e52e302c508d650f1c5c797a7a1067079fe3f928ddb034043`。

## 结果

```text
states: 143 generated, 72 distinct, 0 left on queue, depth 2
actions (times enabled): Done=71 Evaluate=71
VERDICT: PASS
states: 145 generated, 73 distinct, 0 left on queue, depth 2
actions (times enabled): Done=72 Evaluate=72
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if a[i] < 0 || a[i] >= core::Q || b[i] < 0 || b[i] >= core::Q {` 改为 `        if a[i] < 0 || a[i] > core::Q || b[i] < 0 || b[i] > core::Q {` 后，第 3 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
