<img src="https://cmach.ccwu.cc/oceanus.png" alt="说明" width="20%">

# Oceanus 


一个 Flutter 网易云音乐客户端,

底层 API 由 [ncm_api_enhanced](https://github.com/cmachsocket/ncm_api_enhanced) 通过 Rust `ncm-api-rs` + FFI 提供,以异步方式供 Flutter 调用。

## 特色

- Flutter 原生跨平台 ，多端统一运行

- 原生 UI , 兼顾性能与体验

- 仅音乐功能，去除广告、社区、视频、直播等非音乐功能

- 0 硬编码UI,适配多种屏幕尺寸，支持横竖屏切换

## 功能

- 搜索 / 歌单 / 专辑 / 艺人 / 我的收藏
- 后台播放 + 锁屏 / 通知栏控制(基于 `audio_service` + `just_audio`)，音质选择
- 同步歌词(基于 `flutter_lyric`)
- 收藏的歌曲 / 专辑 / 艺人 / 歌单
- 亮 / 暗主题 ， 强调色选择
- 下载功能
- 状态栏歌词（在41831端口暴露相关歌词）

## 构建运行

```bash
flutter pub get
flutter run                  
flutter analyze
```
构建需要 Rust 工具链(含目标平台 target);Android 另需 NDK。

```bash
rustup target add aarch64-linux-android   # Android
```

## MAC 构建

因为并没有mac设备，所以mac构建仅在github action通过，未在本地测试过。

欢迎有mac设备的朋友帮忙测试。

## 说明

本项目为个人兴趣开发，非商业用途，禁止用于商业用途。

如侵权，请联系我删除。