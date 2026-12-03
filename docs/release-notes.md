## 2.1.0 — 2026-12-03

- Windows 与 Mac 支持整理多轨 MIDI、导出 MusicXML 和回放校对，保留原始文件。
- 修复取消分轨后立即关窗可能误报失败的问题，等待引擎和任务记录完成后再关闭。
- Mac 修复分轨 WAV 时长检查中的变量遮蔽错误；兼容更新后的随包工具。
- 提供 Windows x64 未签名安装包、已签名并公证的 Apple Silicon Mac 安装包及各自对应源码。缺 VC++/WebView2 的 Windows 裸机首装仍待验。
- 改进工作台停止提示与模型来源检查；Windows 卸载继续保留用户数据。

- Windows and Mac prepare multitrack MIDI scores, export MusicXML and audition arrangements without changing original files.
- Closing after canceling stem separation waits for the engine and task records instead of marking the task failed.
- Mac fixes a shadowed WAV reader in stem duration validation and supports updated bundled tools.
- Unsigned Windows x64 installer, signed and notarized Apple Silicon Mac package, and matching source archives. Windows first installation without VC++/WebView2 remains untested.
- Improved workbench stop messages and model source checks; Windows uninstall preserves user data.
