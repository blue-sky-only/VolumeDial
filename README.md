# VolumeDial

一个 macOS 菜单栏常驻应用，输入 0-100 的数字即可将系统音量调节到对应百分比。

## 功能

- 菜单栏实时显示当前系统音量百分比。
- 点击菜单栏图标弹出面板，输入数字并点击「调节」即刻生效（也支持回车）。
- 查询当前音量：菜单栏数字即为当前音量，面板顶部同时显示。
- 输入校验：仅接受 0-100 的整数，空值、非数字、小数或超范围输入会给出中文提示。
- 音量被键盘快捷键或其他应用改变时，菜单栏数字会自动刷新。

## 环境要求

- macOS 13 及以上（使用了 SwiftUI `MenuBarExtra`）。
- Xcode 或已安装的 Swift 工具链（推荐 Xcode 15+）。

## 构建与运行

在项目根目录执行：

```bash
chmod +x Scripts/build_app.sh
./Scripts/build_app.sh
```

脚本会生成 `VolumeDial.app`。双击即可运行，也可将其拖入「应用程序」文件夹。
应用为菜单栏常驻形式（`LSUIElement=true`），不会在 Dock 中显示图标。

## 开机自动启动

执行安装脚本，会把应用复制到 `~/Applications/VolumeDial.app`，并配置 LaunchAgent 在每次登录时自动运行：

```bash
./Scripts/install_autostart.sh
```

关闭自动启动：

```bash
./Scripts/uninstall_autostart.sh
```

注意：重新执行 `build_app.sh` 后，`~/Applications` 中的副本不会自动更新，需要重新运行一次安装脚本。该配置可在「系统设置 > 通用 > 登录项与扩展 > 后台项目」中看到。

如需改用系统设置手动添加：打开「系统设置 > 通用 > 登录项与扩展」，点击「登录项」下的「+」，选择 `VolumeDial.app` 即可。

## 开发命令

```bash
swift build          # 调试构建
swift test           # 运行输入校验单元测试
swift build -c release  # 发布构建
```

## 技术实现

- 音量读写基于 CoreAudio，直接操作默认输出设备的 `VirtualMainVolume`（不支持时回退到主声道 `VolumeScalar`），精度为 1%。
- 输入校验逻辑位于 `Sources/VolumeDialCore/VolumeValidator.swift`，并有对应的单元测试覆盖边界情况。
- 菜单栏界面使用 SwiftUI `MenuBarExtra`，样式为 `.window`，以支持输入框交互。
