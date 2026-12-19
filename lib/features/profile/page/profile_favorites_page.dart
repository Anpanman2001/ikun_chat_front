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
import '../controller/profile_library_controller.dart';
import '../widget/profile_filter_bar.dart';
import '../widget/profile_media_tile.dart';
import '../widget/profile_secondary_scaffold.dart';

class ProfileFavoritesPage extends StatelessWidget {
  const ProfileFavoritesPage({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileLibraryController(userId: args.userId)..initialize(),
      child: ProfileFavoritesView(args: args),
    );
  }
}

class ProfileFavoritesView extends StatefulWidget {
  const ProfileFavoritesView({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  State<ProfileFavoritesView> createState() => _ProfileFavoritesViewState();
}

class _ProfileFavoritesViewState extends State<ProfileFavoritesView> {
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
    final items = controller.favorites;

    return ProfileSecondaryScaffold(
      title: l10n.profileFavorites,
      args: widget.args,
      actions: [
        FHeaderAction(
          icon: Icon(
            AppIcons.edit,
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
              hintText: l10n.profileMediaSearchFavorites,
              controller: _searchController,
              filters: [
                (label: l10n.profileMediaFilterAll, value: 'all'),
                (label: l10n.profileMediaFilterVideo, value: 'video'),
                (label: l10n.profileMediaFilterImage, value: 'image'),
              ],
              selectedValue: controller.favoriteFilter,
              onQueryChanged: controller.setQuery,
              onFilterChanged: controller.setFavoriteFilter,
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
                            trailing: IconButton(
                              icon: Icon(
                                AppIcons.heart,
                                color: context.appColor(AppColorSet.fillPrimary),
                              ),
                              onPressed: () => controller.toggleFavorite(item.id),
                              tooltip: l10n.profileFavorites,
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
