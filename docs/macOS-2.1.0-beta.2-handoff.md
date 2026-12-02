# Aurora 2.1.0-beta.2：Mac 构建与验收交接

从标签 `v2.1.0-beta.2` 或同一 Release 的已校验 Source.zip 构建。沿用[上版交接](macOS-2.1.0-beta.1-handoff.md)的隔离目录、工具校验、签名、公证及回执要求，不覆盖个人安装、模型和配置。

1. 运行 `dotnet run --project work/audio-studio/AuroraAudioStudio.MacTests -c Release`；进入 `work/audio-studio/AuroraAudioStudio.Mac/Runtime`，运行 `python3 -B -m unittest test_source_updates test_environment test_lifecycle`。
2. 在无开发环境的 Mac 上安装，验证 Finder 启动、权限、依赖引导、模型安装中断后续传；错误的响应范围和校验失败不能替换原文件。
3. 用短样本执行音乐、配音、歌声转换、分轨、MIDI 和字幕。另测视频长于音轨、无语音片段、预览慢客户端和引擎取消；核对真实成品而非连接状态。
4. 在浅色和深色主题、日文和中文下测试设置、模型进度、空成品目录、乐谱整理、重复点击和取消导出。检查轨尾音符提示与实际导出的声部数。
5. 记录机器、架构、系统版本、源码提交、实测范围和未覆盖项。通过签名、公证、装订后核对最终 DMG 的大小和 SHA-256，再将已验收平台资产补到相同预发布记录。不变更正式版 Latest。

在上述原生核验完成以前，Mac Beta 下载仍指向 2.0.2-beta.1，正式版仍是 2.0.1。
