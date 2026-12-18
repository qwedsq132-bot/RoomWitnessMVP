# RoomWitness MVP（iOS）

这是 Project 18 的**最简单可运行版本**：用 iPhone 后置 LiDAR 扫描一个房间，导出 USDZ，然后通过系统分享面板发送/保存。

它只做核心闭环，不包含完整版设计中的本地库、Capture Record JSON、错误记录、多房间、物体扫描或自动质量评分。

## 没有 Mac 怎么办

Windows + iPhone 可以先看 [WINDOWS_BUILD_GUIDE.md](WINDOWS_BUILD_GUIDE.md)：用 GitHub Actions 的 macOS runner 编译未签名 IPA，再在 Windows 上用 Sideloadly 安装。该路线需要 GitHub 和免费 Apple ID，签名通常 7 天失效；如果学校有 Mac 实验室，仍然优先用 Mac。

## 运行环境

- macOS + Xcode 15 或更新版本
- 一台带后置 LiDAR 的 iPhone：
  - iPhone 12 Pro / Pro Max 或更新的 Pro 机型
  - iOS 17 或更新版本
- 数据线，或同一个 Apple ID 下的无线调试
- 一个 Apple ID（免费的个人 Team 即可做本地演示）

> RoomPlan 的实时扫描不能在没有 LiDAR 的模拟器里完成。模拟器可以打开 App，但按钮会显示设备不支持；真正扫描必须在真机上跑。

## 打开和运行

1. 在 Mac 上解压（或直接打开）`RoomWitnessMVP` 文件夹。
2. 双击 `RoomWitnessMVP.xcodeproj`。
3. 右上角 Scheme 选择 **RoomWitnessMVP**，运行设备选择你的 iPhone。
4. 选中项目 `RoomWitnessMVP` → Target → **Signing & Capabilities**：
   - 勾选 **Automatically manage signing**；
   - 在 **Team** 中选择你自己的 Apple ID / Personal Team；
   - 如果 Bundle Identifier 冲突，把 `com.group18.roomwitness.mvp` 改成你自己唯一的 ID。
5. 手机开启开发者模式（Settings → Privacy & Security → Developer Mode），连接并信任电脑。
6. 点击 Run（⌘R）。
7. 首次点击“Scan a room”时允许相机权限。

如果 Xcode 提示 provisioning profile 问题，优先检查：

- 是否已经选择 Team；
- Bundle Identifier 是否唯一；
- 手机是否已连接、解锁并在 Xcode 中显示为可用设备。

免费个人 Team 的签名通常会在几天后过期；重新 Run 一次即可，不影响演示。

## 使用流程

```text
打开 App
→ 点击 Scan a room
→ 缓慢走动，让 LiDAR 扫到四周墙面
→ 点击 Stop scan
→ 等待 Processing
→ Export ready
→ 点击 Share USDZ，通过系统分享面板保存到 Files / 发送
```

扫描时：

- 一次只扫一个房间；
- 尽量保持墙面、地面、门、窗都在视野里；
- 走慢一点，避免快速转身；
- 不要扫人、文件、屏幕和个人物品；
- 房间较暗或有镜子/玻璃时，结果可能不完整。

## 文件会导出到哪里

导出的文件在 App 的 Documents 目录：

```text
RoomWitness-YYYY-MM-DD-HHmmss.usdz
```

App 已开启文件共享（File Sharing），因此可以在 iPhone 的“文件”App → “我的 iPhone” → “RoomWitness”中找到，也可以直接用分享面板分享。

## 代码结构

```text
RoomWitnessMVP/
├─ RoomWitnessMVP.xcodeproj
└─ RoomWitnessMVP/
   ├─ RoomWitnessMVPApp.swift     App 入口
   ├─ ContentView.swift           首页：设备检测、扫描入口、导出结果、分享
   ├─ ScanScreen.swift            RoomCaptureView 的 SwiftUI 包装 + 导出逻辑
   └─ Assets.xcassets/            App 图标
```

核心流程：

- `RoomCaptureSession.isSupported`：判断设备是否有 LiDAR；
- `RoomCaptureView`：使用 Apple 自带的房间扫描界面；
- `RoomCaptureSession.Configuration()`：启动扫描；
- `RoomCaptureViewDelegate`：接收 `CapturedRoom`；
- `CapturedRoom.export(to:exportOptions: .parametric)`：导出 USDZ；
- `ShareLink`：系统分享；
- `FileManager`：保存到 Documents。

## 这个 MVP 的边界

包含：

- LiDAR 支持检测；
- 开始/停止单房间扫描；
- 把扫描结果导出为 USDZ；
- 在 App 内显示导出文件；
- 通过系统分享面板分享；
- 无 LiDAR 设备上的明确提示；
- 取消扫描 / 处理中状态。

不包含：

- 本地扫描库和重命名；
- Capture Record JSON；
- 多房间 / 整栋建筑；
- 物体扫描；
- 自动质量评分；
- 编辑模型；
- 云端或账号；
- Android / 网页版；
- App Store 发布。

这些内容在 `Group18_RoomWitness_Project_Lifecycle_Dossier` 里有更完整的设计，但为了“最简单可运行”，这里刻意没有实现。

## 如果 `.xcodeproj` 打不开

这个工程文件是手工生成的，没有在 Xcode 里实际打开过。如果 Xcode 提示项目格式问题，可以用 2 分钟手动建一个：

1. Xcode → File → New → Project → iOS → App。
2. Product Name 填 `RoomWitnessMVP`，Interface 选 **SwiftUI**，Language 选 **Swift**，最低系统选 **iOS 17.0**。
3. 新建完成后，用本文件夹里的三个 `.swift` 文件替换工程中的同名文件（`RoomWitnessMVPApp.swift`、`ContentView.swift`、`ScanScreen.swift`）。
4. 打开 Target → Info，添加 **Privacy - Camera Usage Description**：
   `RoomWitness uses the camera and LiDAR to scan the room you choose.`
5. 同样在 Signing & Capabilities 选择 Team，然后在真机上 Run。

`RoomPlan` 不需要手动拖框架；`import RoomPlan` 会自动链接系统框架。

## 已知限制

- 只能扫描一个房间；
- 精度是厘米级，不是毫米级；
- 不是测绘级工具，不能用于测量、结构或法律用途；
- LiDAR 只在 Pro 机型上；
- 模拟器不能扫描；
- 这个仓库在 Windows 上生成，**尚未在 Xcode 中实际编译过**；代码基于 Apple 的 RoomPlan API。若 Xcode 报错，把 Build 日志发我，我继续修。
