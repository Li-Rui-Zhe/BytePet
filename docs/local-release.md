# 从 Mac 本地打包

在干净的工作目录使用 Node.js 24、pnpm 10.33.2、Rust stable、Xcode 命令行工具和 Homebrew。先同步 package.json、Cargo.toml、Cargo.lock 和 tauri.conf.json 中的应用版本。

```bash
brew install mingw-w64 makensis
rustup target add aarch64-apple-darwin x86_64-apple-darwin x86_64-pc-windows-gnu
bash scripts/local-release.sh
```

脚本运行测试，构建两个架构的 DMG 和 Windows x64 NSIS 安装程序，检查 Mac 签名、架构及许可文件，并在 `artifacts/local-版本号/` 生成三个安装包和 `SHA256SUMS.txt`。如该目录已存在，请先移走旧产物。进入产物目录后运行 `shasum -a 256 -c SHA256SUMS.txt`。

发布前分别在两种 Mac 上挂载对应 DMG，检查应用能启动并显示托盘。在干净的 Windows x64 环境安装 EXE，确认启动正常且安装目录中的 LICENSE.txt 与源码一致。交叉编译无法替代这些检查。Mac 包为临时签名，Windows 包未签名。

在 GitHub 为本次源码提交创建草稿，使用 docs/releases 中对应版本的说明。只上传两个 DMG 和一个 EXE。将 GitHub 显示的三个 SHA-256 与本地 `SHA256SUMS.txt` 逐一比对，全部一致后再发布。校验文件仅供内部使用。手动运行 Actions 时可在 macos-26 和 macos-15 之间切换 Apple Silicon 队列。
