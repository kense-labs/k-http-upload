# k-http-upload

K0439 · 可恢复上传 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

可恢复分片上传状态机：严格偏移连续性、单分片限额、总长越界防护及非零校验和门控完成。

## 架构与安装

根门面 [`http_upload.k`](http_upload.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import http_upload;`：

```sh
k add kense-labs/k-http-upload --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](http_upload.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：总长、当前偏移、分片偏移/长度、分片上限及校验和合法性组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
