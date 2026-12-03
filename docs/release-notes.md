## 2.1.0 — 2026-12-03

- Windows 支持整理多轨 MIDI、导出 MusicXML 和回放校对，保留原始文件。
- 修复取消分轨后立即关窗可能误报失败的问题：等待引擎和任务记录完成后再关闭。
- 改进工作台停止提示、分轨时长校验和模型来源检查；卸载保留用户数据。
- 提供 Windows x64 未签名安装包与完整源码。Mac 正式版仍为 2.0.1；缺 VC++/WebView2 的裸机首装待验。

- Prepare multitrack MIDI scores, export MusicXML and audition arrangements without changing the original files.
- Closing after canceling stem separation now waits for the engine and task records instead of marking the task failed.
- Improved workbench messages, stem duration validation and model source checks. Uninstall preserves user data.
- Unsigned Windows x64 installer and full source. Mac Stable remains 2.0.1. A first install without VC++/WebView2 remains untested.
