# Finder Open Terminal

卸载已安装版本：

```bash
make uninstall
```

```
请从零生成一个完整可运行的 macOS 项目，目标是高保真复刻一个“Finder 右键菜单打开Terminal”的应用。不要自由发挥，不要改架构，不要增加额外功能，严格按下面规格输出完整项目文件内容。

目标功能
1. 这是一个 macOS 宿主 App + Finder Sync Extension 项目。
2. 在 Finder 右键菜单中增加一个一级菜单项，标题必须是：打开 Terminal
3. 点击“打开 Terminal”后，不管Terminal是否已经打开，都会新开一个 Terminal 窗口并把目录定位到当前文件夹。
4. 宿主 App 必须作为后台 agent 运行：
   - 不显示普通窗口
   - 不出现在 Dock
   - 不弹任何授权面板
   - 不弹任何 Host 窗口

技术要求
1. 使用 Swift Package Manager。
2. 平台必须是 macOS 13+。
3. 最终通过 Makefile 组装成 .app + .appex 结构，而不是 Xcode 工程。
4. 必须生成完整文件，不要只给片段。
```
