import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import 'package:chatfront/core/router/app_routes.dart';
import 'package:chatfront/l10n/app_localizations.dart';
import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_font_set.dart';
import 'package:chatfront/uikit/theme/app_icons.dart';
import 'package:chatfront/uikit/theme/app_shape_set.dart';
import 'package:chatfront/uikit/theme/app_spacing.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import '../controller/profile_library_controller.dart';
import '../widget/profile_filter_bar.dart';
import '../widget/profile_media_tile.dart';
import '../widget/profile_secondary_scaffold.dart';

class ProfileWorksPage extends StatelessWidget {
  const ProfileWorksPage({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileLibraryController(userId: args.userId)..initialize(),
      child: ProfileWorksView(args: args),
    );
  }
}

class ProfileWorksView extends StatefulWidget {
  const ProfileWorksView({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  State<ProfileWorksView> createState() => _ProfileWorksViewState();
}

class _ProfileWorksViewState extends State<ProfileWorksView> {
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
    final items = controller.works;

    return ProfileSecondaryScaffold(
      title: l10n.profileWorks,
      args: widget.args,
      actions: [
        FHeaderAction(
          icon: Icon(
            AppIcons.plus,
            size: AppSpacing.lg,
            color: context.appColor(AppColorSet.textSecondary),
          ),
          onPress: () => showFToast(context: context, title: Text(l10n.settingsComingSoon)),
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
            child: ProfileFilterBar(
              hintText: l10n.profileMediaSearchWorks,
              controller: _searchController,
              filters: [
                (label: l10n.profileMediaFilterAll, value: 'all'),
                (label: l10n.profileMediaFilterPublished, value: 'published'),
                (label: l10n.profileMediaFilterDraft, value: 'draft'),
              ],
              selectedValue: controller.workFilter,
              onQueryChanged: controller.setQuery,
              onFilterChanged: controller.setWorkFilter,
            ),
          ),
          Expanded(
            child: controller.loading
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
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
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ProfileMediaTile(
                            item: item,
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: context.appColor(AppColorSet.fillPrimarySubtle),
                                borderRadius: BorderRadius.circular(
                                  context.appShape(AppShapeSet.radiusPill),
                                ),
                              ),
                              child: Text(
                                item.tag,
                                style: context.appTypography(AppFontSet.caption).textStyle.copyWith(
                                      color: context.appColor(AppColorSet.fillPrimary),
                                    ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
