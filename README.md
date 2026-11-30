# 日版佳能 IXUS 95 IS 解锁简体中文菜单

日版机身写的是 **IXY DIGITAL 110 IS**，同系列在其他地区叫 **Digital IXUS 95 IS** 或 **PowerShot SD1200 IS**。这份脚本已在一台日版 **GM1.00C** 上实测成功。用 SD 卡临时加载 CHDK，运行一次脚本，就可以在佳能原厂设置里选简体中文。整个过程不用刷写固件，也不用先导出固件。取卡重启和恢复出厂设置后的结果尚未单独验证。

## 准备 SD 卡

1. **核对版本。** 本次实测用的是 CHDK 平台 `ixus95_sd1200`、固件 `100c`。如果不知道版本，用 ExifTool 查看这台相机拍摄的原始 JPG。实测照片的 Model 为 `Canon IXY DIGITAL 110 IS`，Firmware Revision 为 `1.00 rev 3.00`，对应 GM1.00C。其他版本的内部地址可能不同。[ExifTool](https://exiftool.org/)
2. **下载 CHDK。** Windows 下右键点下载的 ZIP，选“全部提取”。打开解压后的文件夹，找到 `PS.FI2` 和整个 `CHDK` 文件夹。这次实测用的是 1.6.1 r6355。如果这台相机已经能运行对应版本的 CHDK，直接去第 4 步。[实测版本完整包](https://www.mighty-hoernsche.de/bins/ixus95_sd1200-100c-1.6.1-6355-full.zip)
3. **打开存储卡。** 相机关机后取卡，插进读卡器。在“此电脑”里双击 SD 卡，看到 `DCIM` 文件夹就停下。把刚才解压出来的 `PS.FI2` 和 `CHDK` 放在这一层，让它们和 `DCIM` 并排。原来的照片留在原位。
4. **放入脚本。** 在脚本页面点 **Download raw file**。双击卡里的 `CHDK`，再打开 `SCRIPTS`，把下载的 `LANG110.LUA` 放进去。如果缺少 `SCRIPTS`，在 `CHDK` 里右键点空白处 → 新建 → 文件夹，命名为 `SCRIPTS`。最后检查文件路径是 `CHDK/SCRIPTS/LANG110.LUA`，安全弹出卡，装回相机。[脚本下载页](./LANG110.LUA)

## 在相机上运行

1. 从关机状态按机背的 **▶ 回放键**开机。看到照片或无图像提示后，按 **MENU**，选 **Firm Update／ファームアップデート**，按 **FUNC./SET** 确认。等 CHDK 启动画面结束。这里借用佳能菜单从卡上加载 CHDK。
2. **短按 ▶ 回放键**，看到屏幕底部出现红色 `<ALT>`。按 **MENU** 打开 CHDK 菜单，进 **Miscellaneous Stuff → Enable Lua Native Calls**，设为 **On**。出现确认框时选 **Yes**。已经开启就返回。
3. 在 CHDK 菜单进入 **Script Settings → Load Script from File**。也可以在显示红色 `<ALT>` 的回放画面直接按方向键中间的 **FUNC./SET** 打开脚本菜单。蓝条停在 **Load Script from File** 时，再按一次 **FUNC./SET** 才会打开文件列表。下方显示 `NO SCRIPT` 表示还没选脚本。
4. 用上下键选 **LANG110.LUA**，按 **FUNC./SET**。回到菜单，确认脚本标题是 **IXY 110 Language List**。退出菜单，保持回放模式，底部仍有红色 `<ALT>`。**全按一次快门，马上松手。**
5. 看到 `List saved. Open Language` 表示写入后已读回核对。看到 `List already open` 表示列表已经打开。提示会停留约 8 秒。如果只看到 `<ALT> Shortcuts`，可以直接去原厂语言页查看结果。
6. 短按 **▶**，等红色 `<ALT>` 消失。在回放画面**按住 FUNC./SET，再按一下 MENU**，松开两个键。看到语言列表后，选 **简体中文**，按 **FUNC./SET**。再按 MENU 打开佳能设置，就能查看菜单文字。这个快捷键见日版说明书第 19 页。[佳能说明书](https://canon.jp/-/media/Project/Canon/CanonJP/Website/support/manual/digitalcamera/old/ixy110is-cug-ja-02.pdf#page=19)

## 报错和备份

| 屏幕提示 | 下一步 |
| --- | --- |
| `Start in playback mode` | 关机，用 ▶ 回放键开机，再加载 CHDK。 |
| `Enable Lua Native Calls` | 按上面第 2 步开启开关。 |
| `Wrong camera or CHDK build`、`Wrong firmware`、`Wrong settings function` | 核对机型、固件和 CHDK 平台，保留脚本的版本检查。 |
| `Wrong language record size`、`Unexpected list type` | 相机读出的记录与实测条件不同。停在这里，记下完整提示。 |
| `Backup exists: stop`、`Backup mismatch`、`Settings changed: stop` | 保留卡根目录的备份，打开佳能语言页查看当前列表，避免重复写入。 |
| `Readback failed: stop` 或自动关机 | 写入结果未知。保留备份和屏幕提示，先检查原厂菜单。 |

首次修改前，脚本会在 SD 卡根目录生成 **I110LANG.BAK**（16 字节）。请保留这台相机自己的备份。目前脚本只提供解锁功能。

## 脚本改了什么

这版固件将语言设置保存在参数 `0x4008`。脚本核对机型、固件版本和保存函数的指令特征，读取原始 16 字节记录，备份并校验。它把第 5 个字节从 `1` 改成 `0`，保留其他 15 字节，再调用佳能的设置保存函数，并逐字节读回核对。具体选哪种语言，仍由佳能原厂菜单处理。

另一个日版型号 **IXY 200** 使用不同的固件和参数，单独有一份脚本。[IXY 200 教程](https://github.com/Messenger001/canon-ixy200-language-menu)
