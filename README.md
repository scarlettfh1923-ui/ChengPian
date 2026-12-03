# 成篇

让表达自然成篇。

成篇是一款把口述整理成文章的个人写作工具。它更接近编辑器和创作工作台，而不是聊天助手或问答机器人。

- 应用名：成篇
- 包名：`com.scarlett.chengpian`
- 当前版本：1.0.1
- 界面：细线稿纸（宣纸底、墨色字、细线分层）
- 图标：宣纸上的一笔墨痕，不含汉字

## 下载安装包

签名 APK 放在本仓库的 [Releases](https://github.com/scarlettfh1923-ui/ChengPian/releases) 里，不会提交进 git。

当前版本提供 `ChengPian-1.0.1-arm64.apk`，适用于小米 15 等 64 位（arm64）Android 设备。直接下载安装即可。此前的 `v1.0.0` 仍可在 Releases 中找到。

签名钥匙不在本仓库。若要自己打发布包，请在本地准备独立的密钥，不要把密码写进源码或提交记录。

## 本地构建

需要 Flutter 3.50 以及 Android SDK。

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm64
```

发布签名需要在 `signing/` 下自行放置密钥库，并编写 `signing/signing.properties`（权限建议 600）。这两个文件已被 `.gitignore` 排除，格式可参考 `signing/README.txt`。未配置时，请不要把调试签名当作正式发布钥匙使用。

霞鹜文楷的完整字体不在仓库中。应用已带裁剪后的子集；若要重新裁剪，可把官方 Lite 字体放到 `third_party/fonts/`，再运行 `tool/subset_font.py`。

## 说明

- 状态管理使用 Riverpod，便于按功能拆分和后续替换接口。
- 文稿存在本地 Hive 中；API Key 等密钥只保存在手机上的加密存储里。
- 成文接入以 DeepSeek 为默认路径：在设置里填写 API 密钥即可，地址和模型会自动补上。未开深度思考时使用 `deepseek-chat`，开启后改用 `deepseek-reasoner`。其他兼容接口放在「高级设置」里。
- 成文提示词和提纲提示词可以在设置里修改，并一键恢复默认。自定义稿只存在本机。
- 转写这一版仍以占位实现为主，架构可替换。未配置密钥时，成文会做本地整理。
- Notion 同步先预留入口，这一版不会真正写入。
- 当目标字数大约超过转写的两倍，会先给出可编辑提纲，确认后再成文。扩写只沿着已经说过的意思写，不编造，不注水。

## 目录

```
lib/app/                 启动、底栏、动线
lib/core/                主题、字数、扩写策略
lib/features/            首页、稿库、创作、设置
lib/models/              文稿、提纲、成文选项
lib/services/            录音、转写、成文、导出
lib/services/prompts/    提纲与成文提示词
lib/widgets/             共用组件
signing/                 仅保留说明；钥匙与密码不入库
```
