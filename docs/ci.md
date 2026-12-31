# 持续集成与发布（CI/CD）

本仓库使用 GitHub Actions 在 Windows x64 上自动验证、构建和发布 DuoScore。工作流位于 `.github/workflows/`，打包与发布辅助脚本位于 `tool/ci/`。本机等价命令与验收记录见[CI/CD 验收记录](verification/ci.md)。

## 工作流一览

| 工作流 | 触发 | 内容 |
| --- | --- | --- |
| [CI](../.github/workflows/ci.yml) | push 到 `main`、针对 `main` 的 Pull Request、手动 `workflow_dispatch` | 代码生成一致性、格式、静态分析、Flutter/Flutter 测试、Python 测试、Windows Release 构建与应用包 artifact |
| [Release](../.github/workflows/release.yml) | 推送 `v*` 标签、手动 `workflow_dispatch` | 构建完整便携包（含内置运行时）与仅应用包，生成 SHA-256，创建或更新 GitHub Release |

两个工作流都固定 Flutter `3.47.5` 与 Python `3.14`，在 `windows-latest` 上运行；CI 权限为 `contents: read`，只有 Release 具备 `contents: write`。同一分支的新 CI 运行会取消旧运行；Release 不自动取消。

## CI 检查项

`.github/workflows/ci.yml` 的 `Verify (Windows x64)` 依次执行：

1. `flutter pub get`，安装 `tool/requirements-p0.txt` 中的 Python 测试依赖。
2. 重新生成代码并校验与提交内容一致：`dart run build_runner build`、`dart run slang`，随后执行 `git add -A -- lib windows` 与 `git diff --cached --quiet`；有差异时输出 `git diff --cached --stat` 并失败。这里比较的是规范化后的暂存内容，而非 `git status`：首次 CI 运行（run 52985542472）在干净的 `windows-latest` 上发现 `git status` 会把刚重新生成但字节完全相同的 `workspace_database.g.dart`、`translations*.g.dart` 与 Windows 生成文件误报为修改（本地复现 `git diff` 为空、工作树与索引 hash 一致）；改为暂存比较后不再受行尾或 stat 缓存影响。`slang.yaml` 已设 `timestamp: false`，生成结果可复现；`--delete-conflicting-outputs` 在当前 build_runner 中已移除，请勿使用。
3. `dart format --output=none --set-exit-if-changed lib test`。
4. `flutter analyze`。
5. `flutter test`（当前 121 项）。
6. `python -m pytest -q`（当前 21 项）。
7. `flutter build windows --release --no-pub`。
8. `./tool/ci/package-app.ps1 -OutputDirectory artifacts/ci`，生成 `DuoScore-<version>-Windows-x64-App.zip` 与 `.sha256`，上传为 `duoscore-windows-x64-app` artifact（保留 14 天）。

本地复现：

```powershell
flutter pub get
dart run build_runner build
dart run slang
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
python -m pytest -q
flutter build windows --release --no-pub
./tool/ci/package-app.ps1
```

## 发布流程

Release 工作流要求标签与 `pubspec.yaml` 版本一致：当前版本 `0.8.2+10` 对应标签 `v0.8.2`（也允许 `v0.8.2-*` 预发布标签）。标签不匹配会在第一步失败，避免发布错误版本。

### 自动发布（标签）

```powershell
git tag v0.8.2
git push origin v0.8.2
```

推送 `v*` 标签会触发构建并创建正式 Release（标签含 `-` 自动标记为 prerelease）。若同名 Release 已存在，工作流会更新标题/说明并覆盖上传资产，可安全重跑。

### 手动草稿验收

```powershell
gh workflow run release.yml -f tag=v0.8.2 -f draft=true
gh run watch
gh release view v0.8.2
```

`draft=true` 只创建/更新草稿，不会公开；检查资产、说明和校验和后再在 GitHub 上发布，或再次手动触发 `draft=false`（也可推送标签）发布。`prerelease=true` 可把正式标签的发布标记为预发布。

### 产物

| 资产 | 说明 |
| --- | --- |
| `DuoScore-<version>-Windows-x64-Portable.zip` | 完整离线包：内置 Audiveris、JDK、Python、PyMuPDF、fontTools 与 x64 VC++ 运行库，解压后运行 `duoscore.exe` |
| `DuoScore-<version>-Windows-x64-Portable.json` | 完整包清单：SHA-256、字节数、运行时版本与逐文件摘要 |
| `DuoScore-<version>-Windows-x64-App.zip` | 仅应用构建（阅读与标注可用；识别/导出需另配外置引擎，见 [README](../README.md)） |
| `SHA256SUMS.txt` | 以上发布资产的 SHA-256 校验和 |

同一批资产也会作为 `duoscore-<tag>` artifact 上传到 Actions 运行页（保留 30 天）。

### 固定运行时来源

[`tool/ci/prepare-runtime.ps1`](../tool/ci/prepare-runtime.ps1) 在构建前下载并校验以下归档，再以 `msiexec /a` 无系统改动地解压 Audiveris；下载缓存位于 `build/ci-runtime/downloads`（Actions 缓存）。

| 运行时 | 固定版本/来源 | SHA-256 |
| --- | --- | --- |
| Audiveris | 5.11.0 Windows console x64 MSI，GitHub `Audiveris/audiveris` release `5.11.0` | MSI `5f1b4e96a12c53c7da426814b76e599363c4181e291855996e0a6878dda95f71`；`app/audiveris.jar` 由打包脚本固定校验 `47d8e482d6566ebb64d5e8bd121f6a381ca8cef27521000b861885a19413b428` |
| JDK | Eclipse Temurin JDK 25.0.4.1+1 Windows x64 zip，Adoptium `temurin25-binaries` | `00c847d804f4a78e9f04f2683faf14fed898535b177b7fc704486cb0284e9283` |
| Python 包 | `tool/ci/requirements-runtime.txt`：`pymupdf==2.3`、`fonttools==4.62.1` | 由 pip 解析；`package_windows.py` 校验已安装版本 |
| VC++ CRT | `windows-latest` 镜像内由 vswhere 定位的 x64 CRT | 由镜像决定，记录于完整包清单 |

`tool/package-windows.ps1` 会校验以上运行时、构建 `lib/main.dart`、生成 ZIP 与清单；`tool/ci/assemble-release.ps1` 整理资产与校验和；`tool/ci/publish-release.ps1` 校验清单并用 `gh` 创建/更新 Release。

## 权限、密钥与安全

- 不需要额外 Secrets：运行时全部来自公开的固定 URL；`GITHUB_TOKEN` 在 CI 中只读，在 Release 中仅申请 `contents: write` 用于创建 Release。
- 工作流不使用 `pull_request_target`，不在 Release 中检出或执行不可信 PR 代码；PR 仅运行只读 CI。
- 所有 `uses:` 使用当前主版本（`actions/checkout@v7`、`actions/setup-python@v7`、`actions/upload-artifact@v7`、`actions/cache@v6`）；第三方 `subosito/flutter-action@v2` 仅用于安装 Flutter SDK。Dependabot 首次运行创建的依赖升级 PR 尚未合并，由 CI 验证。
- 当前未做代码签名/时间戳：发布包由 GitHub Actions 构建，Windows SmartScreen 可能提示未知发布者。签名与密钥属于后续发布硬化项，不在公开工作流中处理。
- 未自动启用分支保护；建议在仓库设置中要求 `Allow auto-merge` 之外的 `Verify (Windows x64)` 必需检查与 PR 审阅（需要管理员权限）。
- `.github/dependabot.yml` 每周检查 GitHub Actions、pub 依赖与 Python 依赖（`tool/requirements-p0.txt`、`tool/ci/requirements-runtime.txt`），由 CI 验证 PR。首次推送后 Dependabot 立即创建了 9 个升级 PR（checkout/setup-python/upload-artifact/cache、pytest、pillow、pypdfium2、fonttools×2）；它们不属于本次流水线交付，保留待审阅，不自动合并。

## 不在 CI 中运行的项目

- 需要真实 Audiveris 识别、Microsoft Print to PDF、桌面交互或数分钟运行的 `integration_test/`、`tool/verify-p*.ps1` 与完整包 GUI 验收（`tool/package-windows.ps1 -Verify`）。CI 只做确定性单元/组件/服务测试、真实 Release 编译与打包；发布前可用 `-Verify` 的真机验收流程单独运行。
- 完整包 GUI `-Verify` 在本地 `tool/package-windows.ps1 -Verify` 中执行；本仓库的发布流水线构建并校验归档与清单，不代替真机验收。

## 已知限制与后续

- 仅 Windows x64；没有 macOS/Linux/Web 构建。
- 发布构建依赖 GitHub/Adoptium/PyPI 的网络可用性；下载归档按 SHA-256 固定，PyPI 包按版本固定。
- 首次运行或大版本更新需约 5–12 分钟（SDK、依赖与完整包构建）；缓存可缩短后续运行。

[README](../README.md) · [架构](architecture.md) · [CI/CD 验收记录](verification/ci.md) · [ADR-0004](decisions/0004-theme-and-i18n.md)
