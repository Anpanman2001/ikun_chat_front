import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import 'package:chatfront/core/router/app_routes.dart';
import 'package:chatfront/l10n/app_localizations.dart';
import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_icons.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import 'package:chatfront/uikit/widgets/app_header.dart';
import 'package:chatfront/uikit/widgets/app_tab_bar.dart';

class ProfileSecondaryScaffold extends StatelessWidget {
  const ProfileSecondaryScaffold({
    super.key,
    required this.title,
    required this.child,
    required this.args,
    this.actions = const [],
    this.showBottomBar = true,
    this.activeTab = 3,
  });

  final String title;
  final Widget child;
  final ProfileRouteArgs args;
  final List<Widget> actions;
  final bool showBottomBar;
  final int activeTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = <AppTabItem>[
      AppTabItem(icon: AppIcons.chat, label: l10n.tabChat),
      AppTabItem(icon: AppIcons.game, label: l10n.tabGame),
      AppTabItem(icon: AppIcons.video, label: l10n.tabVideo),
      AppTabItem(icon: AppIcons.profile, label: l10n.tabProfile),
    ];

    void goToMainTab(int index) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.main,
        (_) => false,
        arguments: MainRouteArgs(
          userId: args.userId,
          userName: args.userName,
          initialTab: index,
        ),
      );
    }

    return Scaffold(
      body: FScaffold(
        childPad: false,
        header: AppHeader(
          title: Text(title),
          titleAlignment: Alignment.center,
          leading: [
            FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
          ],
          trailing: actions,
        ),
        footer: showBottomBar
            ? AppTabBar(
                items: tabs,
                index: activeTab,
                onTap: goToMainTab,
              )
            : null,
        child: ColoredBox(
          color: context.appColor(AppColorSet.background),
          child: child,
        ),
      ),
    );
  }
}
