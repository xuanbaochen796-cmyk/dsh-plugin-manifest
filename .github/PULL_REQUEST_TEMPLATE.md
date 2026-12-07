## 改了什么

<!-- 一句话说明，例：verify.ps1 的启动探针改为失败关闭 -->

## 影响面

- [ ] 只改文档
- [ ] 改脚本（需要同步更新测试）
- [ ] 改清单（`plugins.json` / `install.ps1` / `插件名单.md` / README 表）
- [ ] 涉及可选件或其风险说明
- [ ] 涉及默认行为或兼容性（需要维护者确认）

## 自检

```text
pwsh -NoProfile -File tests/boot-probe.Tests.ps1   -> RESULT:
pwsh -NoProfile -File tests/manifest.Tests.ps1     -> RESULT:
全部 .ps1 语法解析                                 -> OK / ERR:
```

## 安全影响

<!-- 是否引入新的网络请求、文件改写、权限要求或第三方下载？没有就写「无」。-->

## 相关 Issue

Closes #
