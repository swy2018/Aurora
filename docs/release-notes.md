## 2.1.0-beta.3 — 2026-12-03

- 请求取消任务时，界面不再同步等待引擎回调；批处理和关闭窗口也使用异步取消。
- Windows 工作台加载时若引擎已停止，会明确提示重新打开。
- Mac 源码修正字幕时间倒退并保留合法重叠；任务进度仅更新对应行。
- 本次提供未签名的 Windows x64 安装包和源码；Mac Beta 保持 2.0.2-beta.1，正式版保持 2.0.1。

- Canceling a task no longer makes the interface wait synchronously for engine callbacks, including during batch cancellation and window close.
- Windows explains when an engine stops before its workbench is ready.
- Mac source keeps subtitle start times ordered without suppressing overlapping speech and updates task progress in place.
- Unsigned Windows x64 installer and full source. Mac Beta remains 2.0.2-beta.1; Stable remains 2.0.1.
