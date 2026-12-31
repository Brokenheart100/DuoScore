# CI/CD 验收记录

**日期**　2026-12-31。**范围**　GitHub Actions（`Brokenheart100/DuoScore`，public，`main`）与本地等价命令。对应 [持续集成与发布](../ci.md)。

## 本地预检

| 检查 | 结果 |
| --- | --- |
| `flutter analyze` | No issues found |
| `flutter test` | 121 passed |
| `python -m pytest -q` | 21 passed |
| `dart run build_runner build` | 生成物与提交一致（再次运行 hash 不变，约 53 s） |
| `dart run slang` / `dart run slang analyze --full` | `timestamp: false` 下输出确定；无缺失/未用键 |
| `dart format --output=none --set-exit-if-changed lib test` | 87 files，0 changed |
| `actionlint` 1.7.12（`.github/workflows/*.yml`） | 通过（exit 0） |
| PowerShell 语法检查 | `prepare-runtime.ps1`、`package-app.ps1`、`assemble-release.ps1`、`publish-release.ps1` 均通过 |
| `tool/ci/prepare-runtime.ps1` | 使用缓存归档成功；10 s 内完成；Audiveris JAR SHA-256 校验通过 |
| `tool/package-windows.ps1` 本地全量打包 | 成功；`DuoScore-0.8.2-Windows-x64-Portable.zip` 278,800,557 bytes；运行时版本 Python 3.14.7 / PyMuPDF 2.3 / fontTools 4.62.1 / Audiveris 5.11.0 / JDK 25.0.4.1 |
| `tool/ci/package-app.ps1` / `assemble-release.ps1` / `publish-release.ps1 -GenerateOnly` | 通过；App zip、`SHA256SUMS.txt` 与中英 release notes 生成正确 |

## GitHub Actions 运行

（待首次推送后填写：CI run 链接、耗时、步骤结果、artifact；CD 草稿 run 链接、资产大小、校验和、Release 状态及清理/保留决定。）

## 已知限制

- CI 不运行需要真实 Audiveris、Microsoft Print to PDF、桌面交互或长时间运行的 `integration_test/` 与 `tool/verify-p*.ps1`；完整包 GUI 验收使用本地 `tool/package-windows.ps1 -Verify`。
- 发布包未做代码签名；运行时归档从 GitHub/Adoptium 下载、Python 包从 PyPI 安装；完整包构建需要外网。
- 尚未启用分支保护必需检查；建议仓库管理员添加 `Verify (Windows x64)` 必需检查。

[README](../../README.md) · [CI/CD 说明](../ci.md)
