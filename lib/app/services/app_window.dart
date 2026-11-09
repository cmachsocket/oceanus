import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:window_manager/window_manager.dart';

/// 主窗口门面 —— 把 nativeapi 的窗口句柄查找和收发事件收在一处。
///
/// window_manager 0.6 取消了 0.5 版的 `windowManager` 全局单例和
/// `WindowListener` mixin,改用 nativeapi 的 [WindowManager.instance] +
/// [Window.addListener]。业务侧只管 [show] / [hide] / [focus] / [close]
/// 和事件回调,句柄怎么找到的由这里负责。
class AppWindow {
  AppWindow._();

  /// 已解析的窗口句柄。
  ///
  /// nativeapi 的 [Window] 持有原生句柄(靠 finalizer 释放),必须长期存活,
  /// 所以这里缓存一份,不每次重新查。
  static Window? _window;

  /// 当前主窗口。平台还没造出窗口时为 null。
  static Window? get current => _window ??= _resolve();

  /// 主窗口当前是否可见 —— 实时读原生状态,不缓存。
  static bool get isVisible => current?.isVisible ?? false;

  static Window? _resolve() {
    final manager = WindowManager.instance;
    final active = manager.getCurrent();
    if (active != null) return active;
    // Windows 的 getCurrent() 走 GetActiveWindow(),窗口还没激活时返回 null,
    // 退回到枚举可见窗口。
    final all = manager.getAll();
    for (final window in all) {
      if (window.isVisible) return window;
    }
    return all.isEmpty ? null : all.first;
  }

  /// 等待原生窗口就绪,返回是否等到。
  ///
  /// 0.5 版的 `windowManager.ensureInitialized()` 在 0.6 里已删除 —— 窗口发现
  /// 改由 nativeapi 在原生侧完成,Dart 侧只需要等句柄出现。Linux 的 runner
  /// 在第一帧之后才 `gtk_widget_show`,Dart 的 main 跑得比它早,所以要轮询。
  static Future<bool> ensureReady({
    Duration timeout = const Duration(seconds: 3),
    Duration interval = const Duration(milliseconds: 50),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (current == null) {
      if (DateTime.now().isAfter(deadline)) {
        debugPrint('[AppWindow] 等待原生窗口超时');
        return false;
      }
      await Future<void>.delayed(interval);
    }
    return true;
  }

  /// 显示窗口(先从最小化恢复)。
  static void show() {
    final window = current;
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
  }

  /// 隐藏窗口。
  static void hide() {
    current?.hide();
  }

  /// 聚焦窗口。
  static void focus() {
    current?.focus();
  }

  /// 请求关闭窗口。返回 false 表示平台不支持或窗口不存在。
  ///
  /// 关闭请求仍会走可取消流程,监听方可以拦下来(见 TrayController)。
  static bool close() => current?.close() ?? false;

  /// 订阅窗口事件。返回 null 表示窗口还不存在。
  static ListenerId? addListener(
    FutureOr<void> Function(WindowEvent) callback,
  ) {
    final window = current;
    if (window == null) return null;
    return window.addListener(callback);
  }

  /// 取消订阅。返回 false 表示句柄已失效。
  static bool removeListener(ListenerId listenerId) {
    final window = current;
    if (window == null) return false;
    return window.removeListener(listenerId);
  }
}
