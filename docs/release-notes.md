## 2.1.0-beta.2 — 2026-12-02

- Windows 卸载仅移除应用；所有账户的配置、任务、模型和作品均保留，避免使用另一管理员账户时清错数据。
- 修正任务队列暂停、恢复、取消及完成之间的并发更新，维护检查可区分受损的本地版本记录。
- 乐谱整理可在副本中补全有明确轨尾的音符，提示跳过无时长的音符；修正附点节奏符杠、导出计数及大谱操作。
- 分轨按实际解码的音轨长度校验；改善设置错误提示、诊断日志读取，以及 Mac 源码中的字幕边界、断点下载、预览和深色主题。
- 本次提供未签名 Windows x64 安装包与源码。Mac Beta 下载仍为 2.0.2-beta.1；双平台正式版仍为 2.0.1。

- Windows uninstall removes the application only and preserves every account’s preferences, history, models and work, including when another administrator supplies credentials.
- Synchronize pause, resume, cancellation and completion in the task queue. Damaged local source records are reported separately in model maintenance.
- Prepare dangling MIDI notes in a separate arrangement, with counts for closed and skipped notes. Correct dotted-rhythm beams, exported part counts and large-score interactions.
- Validate stems against decoded audio rather than video length. Improve settings feedback and diagnostic log access; Mac source includes subtitle normalization, resumable downloads, concurrent previews and dark-theme fixes.
- Unsigned Windows x64 installer and full source. Mac Beta remains 2.0.2-beta.1 pending native acceptance. Stable remains 2.0.1 on both platforms.
