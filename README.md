# k-pqc-ntt

K2006 · 数论变换多项式环 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

数论变换多项式环：Z_3329[X]/(X^16+1) 上的 Cooley-Tukey 正向 NTT、Gentleman-Sande 逆向 INTT 与 Montgomery 约减，与教科书负循环卷积精确一致。

## 架构与安装

根门面 [`pqc_ntt.k`](pqc_ntt.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_ntt;`：

```sh
k add kense-labs/k-pqc-ntt --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_ntt.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：模式 (0=正常NTT乘/1=逆变换验证/2=非法模式) x 系数输入域 (0..3) x 越界系数标记 (0..1) x 偏移种子 (0..2) 共 72 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
