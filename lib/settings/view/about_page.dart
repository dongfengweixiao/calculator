import 'dart:async';

import 'package:flutter_it/flutter_it.dart';
import 'package:github/github.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nativeapi_flutter/nativeapi_flutter.dart';

import '../../app/android_platform_bridge.dart';
import '../../app/app_model.dart';
import '../../app_config.dart';
import '../../common/view/common_widgets.dart';
import '../../common/view/progress.dart';
import '../../common/view/tapable_text.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/target_platform_x.dart';
import '../../l10n/l10n.dart';

const _kTileSize = 50.0;

void _openExternalUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
  if (UrlOpener.instance.isSupported()) {
    UrlOpener.instance.open(uri.toString());
  } else if (isAndroid) {
    unawaited(AndroidPlatformBridge.openUrl(uri.toString()));
  }
}

class AboutDialog extends StatelessWidget {
  const AboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      titlePadding: EdgeInsets.zero,
      contentPadding: EdgeInsets.zero,
      title: DialogTitleBar(
        backgroundColor: context.theme.dialogTheme.backgroundColor,
        title: Text(context.l10n.contributors),
      ),
      backgroundColor: context.theme.dialogTheme.backgroundColor,
      content: const SizedBox(height: 800, width: 600, child: _AboutPage()),
    );
  }
}

class _AboutPage extends StatefulWidget with WatchItStatefulWidgetMixin {
  const _AboutPage();

  @override
  State<StatefulWidget> createState() => _AboutPageState();
}

class _AboutPageState extends State<_AboutPage> {
  late Future<List<Contributor>> _contributors;

  @override
  void initState() {
    super.initState();
    _contributors = di<AppModel>().getContributors();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    const radius = Radius.circular(8);

    final linkStyle = theme.textTheme.bodyLarge?.copyWith(
      color: Colors.lightBlue,
      overflow: TextOverflow.visible,
    );
    const maxLines = 3;

    Widget buildPlaceholder() => Container(
      width: _kTileSize,
      height: _kTileSize,
      color: context.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_outline_rounded,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              FutureBuilder<List<Contributor>>(
                future: _contributors,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text(snapshot.error.toString())),
                    );
                  }
                  if (snapshot.hasData) {
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: kLargestSpace,
                        vertical: kSmallestSpace,
                      ),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: _kTileSize,
                              mainAxisSpacing: 5,
                              crossAxisSpacing: 5,
                            ),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final e = snapshot.data!.elementAt(index);
                          return Tooltip(
                            message: e.login ?? '',
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: const BorderRadius.all(radius),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: e.htmlUrl == null
                                    ? null
                                    : () => _openExternalUrl(e.htmlUrl!),
                                child: SizedBox.square(
                                  dimension: _kTileSize,
                                  child: e.avatarUrl == null
                                      ? buildPlaceholder()
                                      : Image.network(
                                          e.avatarUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              buildPlaceholder(),
                                        ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  } else {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Progress()),
                    );
                  }
                },
              ),
              SliverPadding(
                padding: const EdgeInsets.only(
                  left: kLargestSpace,
                  right: kLargestSpace,
                  top: kLargestSpace,
                  bottom: kSmallestSpace,
                ),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    context.l10n.acknowledgementsTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
              ..._acknowledgements.entries.map(
                (e) => SliverPadding(
                  padding: const EdgeInsets.only(
                    left: kLargestSpace + kMediumSpace,
                    right: kLargestSpace,
                    top: kSmallestSpace,
                    bottom: kSmallestSpace,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      spacing: kMediumSpace,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: kSmallestSpace,
                          height: kSmallestSpace,
                          decoration: BoxDecoration(
                            color: context.theme.colorScheme.onSurface,
                            borderRadius: BorderRadius.circular(kButtonRadius),
                          ),
                        ),
                        Flexible(
                          child: TapAbleText(
                            wrapInFlexible: false,
                            text: e.key,
                            onTap: e.value == null
                                ? null
                                : () => _openExternalUrl(e.value!),
                            style: linkStyle,
                            maxLines: maxLines,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            left: kLargestSpace,
            right: kLargestSpace,
            bottom: kMediumSpace,
          ),
          child: TapAbleText(
            style: linkStyle,
            onTap: () => _openExternalUrl(AppConfig.repoUrl),
            text: context.l10n.copyrightNotice,
            maxLines: maxLines,
          ),
        ),
      ],
    );
  }
}

const _acknowledgements = <String, String?>{
  'Microsoft (Windows Calculator Engine)':
      'https://github.com/microsoft/calculator',
  'ThomasBurkhart (watch_it state management and get_it)':
      'https://github.com/sponsors/escamoteur',
};
