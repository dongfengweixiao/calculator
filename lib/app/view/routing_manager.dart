import 'package:material_ui/material_ui.dart';
import 'package:safe_change_notifier/safe_change_notifier.dart';

import '../../common/logging.dart';
import '../../common/page_ids.dart';

class RoutingManager extends SafeChangeNotifier implements NavigatorObserver {
  RoutingManager({
    String? initialPageId,
    void Function(String pageId)? onPageChanged,
  }) : _selectedPageId = _validateInitialPage(initialPageId),
       _lastNotifiedPageId = _validateInitialPage(initialPageId),
       _onPageChanged = onPageChanged;

  static String _validateInitialPage(String? candidate) {
    if (candidate != null && PageIDs.replacers.contains(candidate)) {
      return candidate;
    }
    return PageIDs.standard;
  }

  final void Function(String pageId)? _onPageChanged;

  String? _selectedPageId;
  String? _lastNotifiedPageId;
  String? get selectedPageId => _selectedPageId;

  void _notifyPageChanged(String pageId) {
    if (_lastNotifiedPageId == pageId) return;
    _lastNotifiedPageId = pageId;
    _onPageChanged?.call(pageId);
  }

  void _setSelectedPageId(String pageId) {
    if (_selectedPageId == pageId) return;
    _selectedPageId = pageId;
    _notifyPageChanged(pageId);
    notifyListeners();
  }

  bool isPageInLibrary(String? pageId) => PageIDs.permanent.contains(pageId);

  Future<void> push({
    required String pageId,
    Widget Function(BuildContext context)? builder,
    bool maintainState = false,
    bool replace = false,
  }) async {
    final inLibrary = isPageInLibrary(pageId);
    assert(inLibrary || builder != null);
    if (selectedPageId == pageId && !replace) {
      return;
    }

    // 切换页面前预先通知外部（如同步 CalculatorModel 模式、离开标准模式时退出置顶），
    // 消除页面构建首帧闪烁上一个模式的状态；_notifyPageChanged 去重避免 didPush 二次触发
    if (inLibrary) {
      _notifyPageChanged(pageId);
    }

    if (inLibrary) {
      if (PageIDs.replacers.contains(pageId)) {
        // 主模式切换清空底层路由栈（避免从 Settings 切到其他模式时旧路由泄漏在栈底）
        await _masterNavigatorKey.currentState?.pushNamedAndRemoveUntil(
          pageId,
          (_) => false,
        );
      } else if (replace) {
        await _masterNavigatorKey.currentState?.pushReplacementNamed(pageId);
      } else {
        await _masterNavigatorKey.currentState?.pushNamed(pageId);
      }
    } else if (builder != null) {
      final materialPageRoute = PageRouteBuilder(
        maintainState: maintainState,
        settings: RouteSettings(name: pageId),
        pageBuilder: (context, _, _) => builder(context),
      );

      if (replace) {
        await _masterNavigatorKey.currentState?.pushReplacement(
          materialPageRoute,
        );
      } else {
        await _masterNavigatorKey.currentState?.push(materialPageRoute);
      }
    }
  }

  void pop() {
    if (!PageIDs.replacers.contains(selectedPageId)) {
      _masterNavigatorKey.currentState?.maybePop();
    } else {
      _masterNavigatorKey.currentState?.popUntil(
        (route) => route.settings.name == selectedPageId,
      );
    }
  }

  bool get canPop => PageIDs.replacers.contains(selectedPageId)
      ? false
      : _masterNavigatorKey.currentState?.canPop() == true;

  @override
  void didPop(Route route, Route? previousRoute) {
    final pageId = previousRoute?.settings.name;

    printMessageInDebugMode(
      'didPop: ${route.settings.name}, previousPageId: ${previousRoute?.settings.name}',
    );
    if (pageId == null) return;
    _setSelectedPageId(pageId);
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    final pageId = route.settings.name;
    printMessageInDebugMode(
      'didPush: $pageId, previousPageId: ${previousRoute?.settings.name}',
    );
    if (pageId == null) return;
    _setSelectedPageId(pageId);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    final pageId = previousRoute?.settings.name;
    printMessageInDebugMode(
      'didRemove: ${route.settings.name}, previousPageId: $pageId',
    );
    if (pageId == null) return;
    _setSelectedPageId(pageId);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    printMessageInDebugMode(
      'didReplace: ${oldRoute?.settings.name}, newPageId: ${newRoute?.settings.name}',
    );
    final pageId = newRoute?.settings.name;
    if (pageId == null) return;
    _setSelectedPageId(pageId);
  }

  @override
  void didStartUserGesture(Route route, Route? previousRoute) {
    printMessageInDebugMode(
      'didStartUserGesture: ${route.settings.name}, previousPageId: ${previousRoute?.settings.name}',
    );
  }

  @override
  void didStopUserGesture() {
    printMessageInDebugMode('didStopUserGesture');
  }

  @override
  void didChangeTop(Route topRoute, Route? previousTopRoute) {
    printMessageInDebugMode('didChangeTop');
  }

  // Note: Navigator.initState ensures assert(observer.navigator == null);
  // Afterwards the Navigator itself sets the navigator of its observers.
  @override
  NavigatorState? get navigator => null;
  final GlobalKey<NavigatorState> _masterNavigatorKey =
      GlobalKey<NavigatorState>();
  GlobalKey<NavigatorState> get masterNavigatorKey => _masterNavigatorKey;
}
