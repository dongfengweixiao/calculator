import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safe_change_notifier/safe_change_notifier.dart';

import '../../common/view/common_widgets.dart';
import '../../common/view/icons.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../l10n/l10n.dart';

class LicensesDialog extends StatefulWidget with WatchItStatefulWidgetMixin {
  const LicensesDialog({super.key});

  @override
  State<LicensesDialog> createState() => _LicensesDialogState();
}

class _LicensesDialogState extends State<LicensesDialog> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    di<LicenseStore>().load(LicenseRegistry.licenses);
  }

  @override
  Widget build(BuildContext context) {
    final packages = watchPropertyValue((LicenseStore s) => s.packages);
    final model = di<LicenseStore>();
    final colorScheme = context.colorScheme;

    final safeIndex = packages.isEmpty
        ? -1
        : _selectedIndex.clamp(0, packages.length - 1);

    return Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kContainerRadius),
      ),
      child: SizedBox(
        height: 800,
        width: 800,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 560;
            if (!isWide) {
              return _NarrowLicensesView(
                packages: packages,
                model: model,
              );
            }

            return Row(
              children: [
                SizedBox(
                  width: 240,
                  child: Container(
                    color: colorScheme.surfaceContainerLow,
                    child: Column(
                      children: [
                        DialogTitleBar(
                          isClosable: false,
                          title: Text(context.l10n.dependencies),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: kSmallestSpace,
                              vertical: kSmallestSpace,
                            ),
                            itemCount: packages.length,
                            itemBuilder: (context, index) {
                              final selected = index == safeIndex;
                              return ListTile(
                                dense: true,
                                selected: selected,
                                selectedTileColor: colorScheme
                                    .secondaryContainer
                                    .withValues(alpha: 0.6),
                                selectedColor: colorScheme.onSecondaryContainer,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    kButtonRadius,
                                  ),
                                ),
                                title: Text(
                                  packages[index],
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onTap: () =>
                                    setState(() => _selectedIndex = index),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: safeIndex >= 0
                      ? LicenseView(
                          key: ValueKey(packages[safeIndex]),
                          licenses: model.licenses(packages[safeIndex]),
                        )
                      : Scaffold(
                          appBar: DialogTitleBar(
                            onClose: () => Navigator.of(
                              context,
                              rootNavigator: true,
                            ).pop(),
                          ),
                          body: const Center(
                            child: CircularProgressIndicator.adaptive(),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NarrowLicensesView extends StatefulWidget {
  const _NarrowLicensesView({required this.packages, required this.model});

  final List<String> packages;
  final LicenseStore model;

  @override
  State<_NarrowLicensesView> createState() => _NarrowLicensesViewState();
}

class _NarrowLicensesViewState extends State<_NarrowLicensesView> {
  String? _selectedPackage;

  @override
  Widget build(BuildContext context) {
    if (_selectedPackage != null) {
      return LicenseView(
        key: ValueKey(_selectedPackage),
        licenses: widget.model.licenses(_selectedPackage!),
        onBack: () => setState(() => _selectedPackage = null),
      );
    }

    return Scaffold(
      appBar: DialogTitleBar(
        title: Text(context.l10n.dependencies),
        onClose: () => Navigator.of(context, rootNavigator: true).pop(),
      ),
      body: ListView.builder(
        itemCount: widget.packages.length,
        itemBuilder: (context, index) {
          final pkg = widget.packages[index];
          return ListTile(
            title: Text(pkg),
            onTap: () => setState(() => _selectedPackage = pkg),
          );
        },
      ),
    );
  }
}

class LicenseStore extends SafeChangeNotifier {
  Map<String, List<LicenseEntry>> _licenses = {};

  List<String> get packages => _licenses.keys.toList();
  List<LicenseEntry> licenses(String package) => _licenses[package] ?? const [];

  Future<void> load(Stream<LicenseEntry> licenses) async {
    final loaded = <String, List<LicenseEntry>>{};
    await for (final license in licenses) {
      final package = license.packages.first;
      loaded.putIfAbsent(package, () => []).add(license);
    }
    _licenses = loaded;
    notifyListeners();
  }
}

class LicenseView extends StatefulWidget {
  const LicenseView({super.key, required this.licenses, this.onBack});

  final List<LicenseEntry> licenses;
  final VoidCallback? onBack;

  @override
  State<LicenseView> createState() => _LicenseViewState();
}

class _LicenseViewState extends State<LicenseView> {
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DialogTitleBar(
        onClose: () => Navigator.of(context, rootNavigator: true).pop(),
        leading: widget.onBack != null
            ? IconButton(
                icon: Icon(Iconz.goBack),
                onPressed: widget.onBack,
              )
            : null,
        title: Text(widget.licenses.first.packages.first),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.licenses.length,
        itemBuilder: (context, index) =>
            LicenseText(license: widget.licenses[index]),
        physics: const NeverScrollableScrollPhysics(),
      ),
      bottomNavigationBar: Visibility(
        visible: widget.licenses.length > 1,
        child: NaviBar(controller: _controller, length: widget.licenses.length),
      ),
    );
  }
}

class LicenseText extends StatelessWidget {
  const LicenseText({super.key, required this.license});

  final LicenseEntry license;

  @override
  Widget build(BuildContext context) {
    final paragraphs = license.paragraphs.toList();
    const padding = EdgeInsetsDirectional.all(kLargestSpace);
    return ListView.builder(
      padding: padding,
      itemCount: paragraphs.length,
      itemBuilder: (context, index) {
        final paragraph = paragraphs[index];
        final isCentered = paragraph.indent == LicenseParagraph.centeredIndent;
        final indent = isCentered ? 0.0 : paragraph.indent * 16.0;
        return Padding(
          padding: padding + EdgeInsetsDirectional.only(start: indent),
          child: Text(
            paragraph.text,
            textAlign: isCentered ? TextAlign.center : TextAlign.left,
          ),
        );
      },
    );
  }
}

class NaviBar extends StatelessWidget {
  const NaviBar({super.key, required this.length, required this.controller});

  final int length;
  final PageController controller;

  int get _currentPage =>
      controller.hasClients ? (controller.page?.round() ?? 0) : 0;
  bool get _hasPreviousPage => _currentPage > 0;
  bool get _hasNextPage => _currentPage < length - 1;

  void _animateToPage(int page) {
    controller.animateToPage(
      page,
      duration: kSlideDuration,
      curve: kSlideCurve,
    );
  }

  void _previousPage() {
    controller.previousPage(duration: kSlideDuration, curve: kSlideCurve);
  }

  void _nextPage() {
    controller.nextPage(duration: kSlideDuration, curve: kSlideCurve);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(kNaviBarPadding),
            child: NaviButton(
              onPressed: _hasPreviousPage ? _previousPage : null,
              icon: Icon(Iconz.goBack),
            ),
          ),
          Expanded(
            child: Center(
              child: length <= 10
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(length, (index) {
                        final selected = index == _currentPage;
                        return GestureDetector(
                          onTap: () => _animateToPage(index),
                          child: AnimatedContainer(
                            duration: kSlideDuration,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: selected ? 10 : 7,
                            height: selected ? 10 : 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? colorScheme.primary
                                  : colorScheme.outlineVariant,
                            ),
                          ),
                        );
                      }),
                    )
                  : Text(
                      '${_currentPage + 1} / $length',
                      style: context.textTheme.bodyMedium,
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(kNaviBarPadding),
            child: NaviButton(
              onPressed: _hasNextPage ? _nextPage : null,
              icon: Icon(Iconz.goNext),
            ),
          ),
        ],
      ),
    );
  }
}

class NaviButton extends StatefulWidget {
  const NaviButton({
    super.key,
    this.enabled = true,
    required this.onPressed,
    required this.icon,
  });

  final bool enabled;
  final VoidCallback? onPressed;
  final Widget icon;

  @override
  State<NaviButton> createState() => _NaviButtonState();
}

class _NaviButtonState extends State<NaviButton> {
  Timer? _repeatTimer;

  void _startRepeat() {
    _repeatTimer ??= Timer.periodic(
      kSlideDuration,
      (_) => widget.onPressed?.call(),
    );
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  @override
  void didUpdateWidget(NaviButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _stopRepeat();
    }
  }

  @override
  void dispose() {
    _stopRepeat();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => widget.enabled ? _startRepeat() : null,
      onLongPressEnd: (_) => _stopRepeat(),
      onLongPressCancel: _stopRepeat,
      child: IconButton(
        onPressed: widget.enabled ? widget.onPressed : null,
        icon: widget.icon,
      ),
    );
  }
}

const kLicensePadding = 8.0;
const kLicenseIndent = 16.0;
const kNaviBarPadding = 10.0;
const kSlideCurve = Curves.easeInOut;
const kSlideDuration = Duration(milliseconds: 200);
