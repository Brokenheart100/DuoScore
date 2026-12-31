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

所有时间均为 2026-12-31 UTC；仓库 `Brokenheart100/DuoScore`（public，`main`），已推送提交 `3444f7d..3820d24`（产品改动 `c56a2b3`、CI `3d8dc9b`、两次流水线修复 `457e1fb`/`3820d24`）。

### 首次运行发现并修复的两个问题

1. **生成物检查误报（CI run 52985542472，失败）**：在全新 `windows-latest` 上 `dart run build_runner build` + `dart run slang` 后，`git status --porcelain` 报告 `workspace_database.g.dart`、`translations*.g.dart` 与 `windows/flutter/generated_plugin*` 被修改。本地用 `git clone`（`core.autocrlf=false`）复现：工作树与索引 blob hash 相同、`git diff` 为空，属于 Windows 全新克隆的 stat/行尾假阳性。修复：CI 改为 `git add -A -- lib windows` 后 `git diff --cached --quiet`，只比较规范化内容，有差异才输出 `git diff --cached --stat` 并失败；同时采用 Dependabot 建议的 actions 主版本。
2. **发布命令参数展开（Release run 52988538345，失败）**：构建、打包、artifact 上传全部成功，仅最后 `gh release create` 报 `no matches found for \`create\``。原因是脚本中 `& gh release create @createArgs` 把数组 splat 与显式子命令混用，PowerShell 将 `release create` 重复传入；仓库未创建 Release 或标签。修复：所有 `gh` 调用改为完整参数数组（`& gh @createArgs`），见 `tool/ci/publish-release.ps1`。失败运行留下的 `duoscore-v0.8.2` artifact 仍保留（自动过期），第二次运行同名覆盖。

### CI（push main，`3820d24`）

- Run：[52989661141](https://github.com/Brokenheart100/DuoScore/actions/runs/52989661141)，run number 12，`push`，`Verify (Windows x64)`，**success**，总耗时约 7 分 30 秒（15:21:23–15:28:56 UTC）。
- 步骤结果：Checkout success；Set up Flutter success（约 1 分 41 秒）；Set up Python success；Install Python test dependencies success；Resolve Flutter dependencies success；Check generated code is up to date success（约 58 秒）；Check Dart formatting success；Static analysis success；Run Flutter tests success；Run Python tests success；Build Windows release success（约 2 分钟）；Package app build success；Upload app build artifact success；全部 Post/Complete 步骤 success。
- Artifact：`duoscore-windows-x64-app`，19,030,943 bytes，过期时间 2027-01-14T15:28:48Z。上一次同一流水线在 `457e1fb` 上的 run [52987354852](https://github.com/Brokenheart100/DuoScore/actions/runs/52987354852) 也全部 success（15:06:04–15:16:10 UTC），artifact 19,030,953 bytes。
- 失败记录：首次 run [52985542472](https://github.com/Brokenheart100/DuoScore/actions/runs/52985542472) 在生成物检查步骤失败（修复前），其余步骤 skipped。
- 文档提交 `dfb30f4` 触发的 CI run [52990926772](https://github.com/Brokenheart100/DuoScore/actions/runs/52990926772) 也 **success**（15:30:00–15:36:38 UTC，约 6 分 38 秒）；artifact `duoscore-windows-x64-app` 19,030,949 bytes，过期 2027-01-14T15:36:31Z。这是最新一次 `main` CI。

### CD 草稿验证（workflow_dispatch，`3820d24`，`tag=v0.8.2`，`draft=true`）

- Run：[52989671357](https://github.com/Brokenheart100/DuoScore/actions/runs/52989671357)，`Release`，**success**，15:21:27–15:27:21 UTC（约 6 分钟）。步骤全部 success：Checkout、Resolve release metadata（`version=0.8.2`、`tag=v0.8.2`、`draft=true`、`prerelease=false`）、Set up Flutter、Set up Python、Install runtime Python packages、Resolve Flutter dependencies、Cache runtime downloads、Fetch pinned Audiveris and JDK runtimes、Build full portable bundle、Package app-only build、Assemble release assets and checksums、Upload workflow artifacts、Publish GitHub release。运行时下载为缓存未命中（首次），Python 3.14.11。
- Artifact：`duoscore-v0.8.2`，296,901,729 bytes，过期 2027-01-30T15:26:29Z。
- Draft Release：[v0.8.2 / DuoScore 0.8.2](https://github.com/Brokenheart100/DuoScore/releases/tag/v0.8.2)，release id `505523411`，`draft=true`、`prerelease=false`，未公开、无 tag ref（仅草稿），供人工检查后发布；本次未执行公开（非草稿）发布。

| 草稿资产 | 字节 | GitHub digest / SHA-256 |
| --- | --- | --- |
| `DuoScore-0.8.2-Windows-x64-Portable.zip` | 278,954,155 | `e69a368ebb5bfdb8d55917d4d33241f0279634c1d778a31b034a29d895785969` |
| `DuoScore-0.8.2-Windows-x64-Portable.json` | 199,209 | `6e73880757be21c2ef96398c305f6b15c901105cbb5050851fbbbe408fc15d19` |
| `DuoScore-0.8.2-Windows-x64-App.zip` | 19,052,205 | `7e2ee80a35e41d67819dfcecebed0d6a17d0d62ccf3c20bc74936ba296f78be8` |
| `SHA256SUMS.txt` | 317 | `bcae2c0209f7d4bc55333d327fac022cb6a45b23e480613eac10159a64f90983` |

- 回读验证：从草稿下载 `SHA256SUMS.txt` 与 `DuoScore-0.8.2-Windows-x64-App.zip`，`sha256sum -c` 对 App zip 校验 **OK**；ZIP 22 个条目、`testzip()` 无损坏，含 `duoscore.exe`（91,648 bytes）、`data/app.so`（11,174,792 bytes）、`flutter_windows.dll`、`data/icudtl.dat` 及各插件 DLL，不含 `.pdb`。草稿清单的 `sha256`/`bytes` 与便携 ZIP 的 GitHub digest/实际大小一致，`versions` 为 `python 3.14.11、pymupdf 2.3、fontTools 4.62.1、audiveris 5.11.0、jdk 25.0.4.1、jars 55`。未下载 279 MB 便携 ZIP 做本地运行验收。
- 构建的 release notes 含资产清单、内置运行时版本、相对上一标签的变更与 run 链接；`Commit: 3820d24…`。本地用旧 0.8.2 便携包做的打包脚本预演得到不同哈希（本地 Python 3.14.7、CRT 不同），仅用于验证脚本链路，不作为发布资产。

### 首次推送后的附带结果

- Dependabot 配置生效并自动创建了 9 个升级 PR（`actions/checkout` v4→v7、`actions/setup-python` v5→v7、`actions/upload-artifact` v4→v7、`actions/cache` v4→v6；`pytest`、`pillow`、`pypdfium2`、`fonttools` 在 `/tool` 与 `/tool/ci`）。工作流已直接采用上述 actions 主版本，其余 Python 依赖升级 PR 保留待审阅，未自动合并。
- 9 个 Dependabot PR 触发的旧版 CI 运行因首次生成物误报而失败；它们不是 `main` 的必需检查，也未合并。`main` 上最终 CI（52989661141）与草稿发布（52989671357）均成功。

## 已知限制

- CI 不运行需要真实 Audiveris、Microsoft Print to PDF、桌面交互或长时间运行的 `integration_test/` 与 `tool/verify-p*.ps1`；完整包 GUI 验收使用本地 `tool/package-windows.ps1 -Verify`。
- 发布包未做代码签名；运行时归档从 GitHub/Adoptium 下载、Python 包从 PyPI 安装；完整包构建需要外网。
- 尚未启用分支保护必需检查；建议仓库管理员添加 `Verify (Windows x64)` 必需检查。

[README](../../README.md) · [CI/CD 说明](../ci.md)
