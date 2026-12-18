# Windows + iPhone 无 Mac 构建与安装指南

目标：在 Windows 上用 GitHub 的 **macOS runner** 编译 iOS 工程，再把未签名 IPA 用 **Sideloadly** 安装到 iPhone。

> 这是没有 Mac 时的应急路线。它能用于课程演示，但不是官方开发流程；免费 Apple ID 的签名通常 **7 天失效**。如果学校有 Mac 实验室，仍然优先用 Mac。

## 前提

- Windows 10/11
- 带 USB 数据线的 iPhone（建议 iPhone 12 Pro 或更新 Pro）
- Apple ID（免费账号即可）
- GitHub 账号
- 已安装 Git，或使用 GitHub Desktop
- 已安装 iTunes（从 Apple 官网下载，不是 Microsoft Store 版）、Sideloadly

## 第 1 步：把项目推送到 GitHub

GitHub Actions 只会在仓库里找 `.github/workflows`。请把 `RoomWitnessMVP` 文件夹的内容作为仓库根目录。

在 Windows 的 `RoomWitnessMVP` 文件夹中打开 PowerShell：

```powershell
git init
git add .
git commit -m "Initial RoomWitness MVP"
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/roomwitness-mvp.git
git push -u origin main
```

注意：

- `.github` 是隐藏文件夹，`git add .` 会包含它；
- 用 GitHub 网页上传时，要在文件资源管理器里显示隐藏项目，确保 `.github` 也上传；
- 仓库建议设为 **Public**。免费 GitHub 账户的 macOS runner 在公开仓库上可用；私有仓库的 macOS 构建额度可能受限。

## 第 2 步：运行 GitHub Actions

1. 打开仓库的 **Actions** 标签。
2. 选择 **Build unsigned iOS IPA**。
3. 点击 **Run workflow** → **Run workflow**。
4. 等待构建完成。
5. 下载 artifact：**RoomWitnessMVP-unsigned-ipa**。
6. 解压后会得到 `RoomWitnessMVP-unsigned.ipa`。

如果构建失败，打开失败的 step 查看 `xcodebuild` 日志，把日志发我。

## 第 3 步：用 Sideloadly 安装

1. 安装 iTunes（Apple 官网版本）并在 Windows 上连接 iPhone，点击“信任”。
2. 安装 [Sideloadly](https://sideloadly.io/)。
3. 打开 Sideloadly，连接 iPhone。
4. 把 `RoomWitnessMVP-unsigned.ipa` 拖进 Sideloadly。
5. 填入你的 Apple ID。
6. 按提示完成双重验证（若出现）。
7. 点击 **Start**，等待签名和安装。

首次安装后，iPhone 可能要求：

- **Settings → Privacy & Security → Developer Mode → On**，然后重启；
- **Settings → General → VPN & Device Management → 信任开发者证书**。

如果 Developer Mode 选项先没有出现，先完成一次安装尝试，再回到设置里查看。

## 第 4 步：运行

打开 **RoomWitness**：

1. 点击 **Scan a room**；
2. 允许相机权限；
3. 缓慢走动，扫到一个房间；
4. 点击 **Stop scan**；
5. 等待 **Scan exported**；
6. 点击 **Share USDZ** 保存或发送。

## 免费签名限制

- 免费 Apple ID 签名通常 **7 天过期**；
- 同一次只能安装少量自签名 App；
- 过期后重新用 Sideloadly 安装同一 IPA 即可；
- 若 Sideloadly 无法处理你的 iOS 版本，使用学校 Mac / 借 Mac 会更稳；
- 这是第三方安装方式，使用前确认不违反课程或学校规定。

## 如果 iPhone 不是 Pro 机型

`RoomCaptureSession.isSupported` 会返回 `false`，App 会显示：

> RoomPlan is not supported on this device

这说明 iPhone 没有后置 LiDAR。此时必须换一台 iPhone 12 Pro / Pro Max 或更新 Pro 机型，才能扫描。
