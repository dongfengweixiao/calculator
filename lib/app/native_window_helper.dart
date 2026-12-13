import 'package:nativeapi_flutter/nativeapi_flutter.dart';

/// 获取当前应用主窗口句柄（容错无窗口环境如单元测试或启动早期阶段）
Window? resolveCurrentWindow() {
  try {
    final current = WindowManager.instance.getCurrent();
    if (current != null) return current;
    final all = WindowManager.instance.getAll();
    if (all.isEmpty) return null;
    for (var i = 1; i < all.length; i++) {
      all[i].dispose();
    }
    return all.first;
  } catch (_) {
    return null;
  }
}
