# Mac 2.1.0 原生验收

2026-12-04，Apple M5 Pro / 24 GB / macOS 27.2.1（26B131）。本轮向既有 v2.1.0 正式版追加 Mac 包，不移动标签、不替换 Windows 附件。

## 来源与修复

- 基础标签提交：`e915d6b4e587b2de78bedc2493cd9f6f652f34a3`。
- Mac 实际构建提交：`5522381937806e9e0b4d1898bf13b6c958dfe018`。另附 `Aurora-Audio-Studio-2.1.0-macOS-Source.zip` 与摘要，对应此提交；原 `Source.zip` 继续对应原标签。后续官网与验收文档提交不改变已构建代码。
- 修复分轨时长校验：函数内音频数组变量 `wave` 遮蔽标准库模块，导致三种分轨路径报错。回归先在旧代码复现，修复后 RoFormer、RoFormer Vocals、Demucs 真实短样本均通过。
- 更新随包工具锁定版本，并通过同一 SoX 安装目录的库 API 校验缺失版本横幅；没有放宽版本要求。同步音频规范化测试，验证 44.1 kHz、双声道、16 位、时长及原始素材不变。

## 回归与真实任务

- 121 项 MacTests、55 项 Python 回归通过；Release210、Score、36 项输出完整性、工作区及四语言检查通过。NuGet 审计未报告已知漏洞。
- Qwen3-TTS 1.7B Base / CustomVoice、Seed-VC、ACE-Step 生成有效 WAV，最终工作台输出与成果回执一致。Qwen / Seed 使用 MPS，ACE 使用 MPS + MLX。
- RoFormer Vocals 生成 2 WAV，RoFormer 生成六轨及伴奏共 7 WAV，Demucs 生成 4 WAV；均为 436690 帧、44.1 kHz，数值有限。Transkun 生成 26 音符、Basic Pitch 生成 18 音符，Whisper Small 生成有效字幕。分轨、MIDI 与字幕使用 CPU。
- 使用包内工具和受限系统 PATH，在全新隔离模型目录安装管理环境、托管 Python 与 Whisper Small，随后实际生成 SRT。此项是开发机上的空白数据目录验证，不等同全新系统或全新用户账户。
- 原生界面完成分轨、MIDI 入库、乐谱导出与参考音频播放。导出的 MusicXML 经 W3C MusicXML 4.0 Schema 和独立 Verovio 6.4.1 渲染验证；多声部回归文件亦通过。
- 正在运行的长分轨任务取消后立即关窗，重启前读回状态为 canceled、输出清单为空。任务列表中段滚动在后台进度更新期间保持；没有将未完成的中段键盘焦点验证计为通过。
- 中文浅色、日语深色及 940 × 700 点窄窗口完成渲染检查。截图使用与发布包相同的代码载荷，仅在隔离 QA 副本中设置数据目录、语言和主题；未修改发布 DMG。官网展示 2.1.0 功能入口实机截图。

## 安装包

- 版本 2.1.0，构建号 2010099；62 个 Mach-O 均为 arm64，加载依赖无构建机绝对路径（库自身 install ID 单独处理）。7 个运行时 Python 文件与构建源码一致。
- Developer ID：Daozhi Aixinjueluo（V9JR96Z9YW）；公证提交 `0468bb1e-dd64-4752-a1dc-e370cd647c3a`，状态 Accepted。装订、严格签名、Gatekeeper 与最终 DMG 只读挂载验证通过，包内无测试 LSEnvironment。
- 文件：`Aurora-Audio-Studio-2.1.0-arm64.dmg`，101888203 字节。
- SHA-256：`46b20d771b712ce5a3759e312add99f04505dcd4d53933223d6da34440ee02bf`。
- Mac 源码 ZIP SHA-256：`9a0dbdb6114df4357af69da4eede4cda6110d8a34b6a420897cc3b803f8148d1`。
- 更新助手对最终应用执行签名、Gatekeeper、版本校验通过；助手源码相对已验收的 2.0.2-beta.1 未变。本轮未重新完成 2.1.0 自动覆盖升级／回退的完整重启往返，不沿用旧版本结论作为本轮实测。
- `/Applications/Aurora Audio Studio.app` 保持原有 2.0.0，未被测试替换。用户模型、设置及作品不属于发布清理范围。

## 验证边界

未验证 Intel、全部 macOS 版本、全部可选模型、长素材质量、主观音质、全新系统首装及所有失败路径。四语言文本检查不等于每种语言完整交互验收；本轮主题／语言渲染由隔离配置加载，后台自动化未完成下拉菜单切换验收。原生音频预览在滚动时出现覆盖固定页头的视觉问题，未在本轮修复。Windows 的验收与限制见 [Windows 2.1.0](validation-2.1.0.md)。

已从 GitHub 公开地址回下载 DMG、对应源码及两个摘要文件，SHA-256 与本地逐字节一致；回下载 DMG 的 hdiutil 验证通过。原四个 Windows／标签源码附件的 ID、大小与摘要均未变。官网中英文在 1440 和 390 像素宽度下无横向溢出，Stable 与 Beta 下载均指向两平台 2.1.0。临时文件按用户批准的准确清单清理，源码、完整 Git 历史、工具链和凭据保留。
