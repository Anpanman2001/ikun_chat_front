import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import 'package:chatfront/core/router/app_routes.dart';
import 'package:chatfront/l10n/app_localizations.dart';
import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_font_set.dart';
import 'package:chatfront/uikit/theme/app_icons.dart';
import 'package:chatfront/uikit/theme/app_spacing.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import 'package:chatfront/uikit/widgets/app_search_bar.dart';
import '../controller/profile_library_controller.dart';
import '../model/profile_media_item.dart';
import '../widget/profile_media_tile.dart';
import '../widget/profile_secondary_scaffold.dart';

class ProfileHistoryPage extends StatelessWidget {
  const ProfileHistoryPage({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileLibraryController(userId: args.userId)..initialize(),
      child: ProfileHistoryView(args: args),
    );
  }
}

class ProfileHistoryView extends StatefulWidget {
  const ProfileHistoryView({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  State<ProfileHistoryView> createState() => _ProfileHistoryViewState();
}

class _ProfileHistoryViewState extends State<ProfileHistoryView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<ProfileLibraryController>();
    final today = controller.history
        .where((item) => item.subtitle.contains(l10n.profileMediaToday))
        .toList();
    final yesterday = controller.history
        .where((item) => item.subtitle.contains(l10n.profileMediaYesterday))
        .toList();
    final rows = <Object>[
      if (today.isNotEmpty) l10n.profileMediaToday,
      ...today,
      if (yesterday.isNotEmpty) l10n.profileMediaYesterday,
      ...yesterday,
    ];

    return ProfileSecondaryScaffold(
      title: l10n.profileHistory,
      args: widget.args,
      actions: [
        FHeaderAction(
          icon: Icon(
            AppIcons.close,
            size: AppSpacing.lg,
            color: context.appColor(AppColorSet.textSecondary),
          ),
          onPress: controller.clearHistory,
        ),
      ],
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: AppSearchBar(
              hintText: l10n.profileMediaSearchHistory,
              controller: _searchController,
              onChanged: controller.setQuery,
            ),
          ),
          Expanded(
            child: controller.loading
                ? const Center(child: CircularProgressIndicator())
                : rows.isEmpty
                    ? Center(
                        child: Text(
                          l10n.profileMediaEmpty,
                          style: context.appTypography(AppFontSet.body).textStyle.copyWith(
                                color: context.appColor(AppColorSet.textTertiary),
                              ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: rows.length,
                        separatorBuilder: (context, index) =>
                            rows[index] is ProfileMediaItem && rows[index + 1] is ProfileMediaItem
                                ? const SizedBox(height: AppSpacing.md)
                                : const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          if (row is String) {
                            return Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.sm),
                              child: Text(
                                row,
                                style: context.appTypography(AppFontSet.titleSmall).textStyle.copyWith(
                                      color: context.appColor(AppColorSet.textPrimary),
                                    ),
                              ),
                            );
                          }
                          return ProfileMediaTile(item: row as ProfileMediaItem);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
