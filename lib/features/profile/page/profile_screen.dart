import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_controller.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_header.dart';
import '../../../uikit/widgets/app_stat_tile.dart';
import '../../../uikit/widgets/error_state.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/profile_controller.dart';
import '../model/profile_state.dart';
import '../widget/profile_header.dart';
import '../widget/profile_row.dart';

/// 资料页入口：注入 Controller 并触发首次加载。
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.userName,
    required this.sessionUserId,
  });

  final String userName;
  final String sessionUserId;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthController>();
    return ChangeNotifierProvider(
      create: (_) => ProfileController(
        userName: userName,
        sessionUserId: sessionUserId,
        auth: auth,
        syncNickname: auth.updateNickname,
        syncAvatar: auth.updateAvatar,
        logoutAction: auth.logout,
      )..initialize(),
      child: ProfileView(userName: userName),
    );
  }
}

/// 资料页视图：读取 Controller 的 State / ViewModel，负责 UI 与交互。
class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.userName});

  final String userName;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _avatarController;
  TextEditingController? _nicknameController;

  @override
  void initState() {
    super.initState();
    _avatarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _Constants.avatarAnimMs),
    );
  }

  @override
  void dispose() {
    _avatarController.dispose();
    _nicknameController?.dispose();
    super.dispose();
  }

  void _syncMessages(ProfileState state) {
    final notice = state.notice;
    final actionError = state.actionError;
    if (notice == null && actionError == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<ProfileController>();
      if (notice != null && controller.state.notice == notice) {
        showFToast(context: context, title: Text(notice));
        controller.clearNotice();
      }
      if (actionError != null && controller.state.actionError == actionError) {
        showFToast(
          context: context,
          variant: FToastVariant.destructive,
          title: Text(actionError),
        );
        controller.clearActionError();
      }
    });
  }

  Future<void> _editNickname() async {
    final l10n = AppLocalizations.of(context);
    final controller = context.read<ProfileController>();
    _nicknameController?.dispose();
    final input = _nicknameController = TextEditingController(
      text: controller.state.profile?.nickname ?? '',
    );
    final result = await showFDialog<String>(
      context: context,
      builder: (ctx, style, animation) => FDialog(
        title: Text(l10n.profileEditNicknameTitle),
        body: SizedBox(
          width: double.maxFinite,
          child: FTextField(
            control: FTextFieldControl.managed(controller: input),
            hint: l10n.profileNicknameHint,
            maxLength: _Constants.nicknameMaxLength,
            maxLines: 1,
          ),
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FButton(
            onPress: () => Navigator.of(ctx).pop(input.text.trim()),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty || !mounted) return;
    if (result.length < _Constants.nicknameMinLength ||
        result.length > _Constants.nicknameMaxLength) {
      showFToast(
        context: context,
        variant: FToastVariant.destructive,
        title: Text(l10n.profileNicknameLengthError),
      );
      return;
    }
    await controller.updateNickname(result);
  }

  Future<void> _editAvatar() async {
    final l10n = AppLocalizations.of(context);
    final controller = context.read<ProfileController>();
    final hasAvatar = controller.headerData.avatarUrl != null;
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.profilePickFromGallery),
              onTap: () => Navigator.of(
                ctx,
              ).pop(_AvatarAction.pick(ImageSource.gallery)),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.profileTakePhoto),
              onTap: () =>
                  Navigator.of(ctx).pop(_AvatarAction.pick(ImageSource.camera)),
            ),
            if (hasAvatar)
              ListTile(
                leading: Icon(
                  Icons.delete,
                  color: context.appColor(AppColorSet.danger),
                ),
                title: Text(
                  l10n.profileRemoveAvatar,
                  style: context
                      .appTypography(AppFontSet.body)
                      .textStyle
                      .copyWith(color: context.appColor(AppColorSet.danger)),
                ),
                onTap: () => Navigator.of(ctx).pop(_AvatarAction.remove),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;

    if (action.source != null) {
      final picked = await ImagePicker().pickImage(
        source: action.source!,
        maxWidth: _Constants.avatarMaxSize,
        maxHeight: _Constants.avatarMaxSize,
        imageQuality: _Constants.avatarImageQuality,
      );
      if (picked != null) await controller.uploadAvatar(picked.path);
    } else {
      await controller.updateAvatar(null);
    }
  }

  Future<void> _handleLogout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showFDialog<bool>(
      context: context,
      builder: (ctx, style, animation) => FDialog(
        title: Text(l10n.profileLogoutTitle),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.profileLogoutConfirm),
            const SizedBox(height: _Constants.fieldGap),
            SizedBox(
              height: _Constants.logoLottieHeight,
              child: LottieHelper.network(
                LottieHelper.exitDoor,
                placeholder: Icon(
                  FIcons.logOut,
                  size: _Constants.logoIconSize,
                  color: context.appColor(AppColorSet.textSecondary),
                ),
              ),
            ),
          ],
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FButton(
            onPress: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.profileLogoutConfirmButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final success = await context.read<ProfileController>().logout();
    if (!success || !mounted) return;
    if (mounted) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<ProfileController>();
    final themeController = context.watch<AppThemeController>();
    final state = controller.state;
    _syncMessages(state);

    return FScaffold(
      header: AppHeader(
        title: Text(l10n.profileTitle),
        titleAlignment: Alignment.center,
      ),
      child: state.loading
          ? Center(
              child: LottieHelper.loadingIndicator(
                size: _Constants.loadingSize,
              ),
            )
          : state.errorMessage != null
          ? ErrorState(
              message: state.errorMessage!,
              onRetry: controller.loadProfile,
            )
          : RefreshIndicator(
              onRefresh: controller.refreshAll,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: _Constants.horizontalPadding,
                  vertical: _Constants.verticalPadding,
                ),
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        ProfileHeader(
                          data: controller.headerData,
                          animation: _avatarController,
                          onTap: _editAvatar,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        GestureDetector(
                          onLongPress: () => _avatarController.forward(from: 0),
                          child: Center(
                            child: Text(
                              controller.headerData.hint,
                              style: context
                                  .appTypography(AppFontSet.bodySmall)
                                  .textStyle
                                  .copyWith(
                                    color: context.appColor(
                                      AppColorSet.textSecondary,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.profileAchievementTitle,
                              style: context
                                  .appTypography(AppFontSet.title)
                                  .textStyle
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                AppBadge(
                                  label: l10n.profileRank(state.rank),
                                  icon: Icons.bar_chart,
                                ),
                                AppBadge(
                                  label: l10n.profileNotifications(
                                    state.unreadNotifications,
                                  ),
                                  icon: Icons.notifications_none,
                                  tone: AppColorSet.info,
                                ),
                                AppBadge(
                                  label: l10n.profileLevel(
                                    controller.achievementLevel,
                                  ),
                                  icon: FIcons.trophy,
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppStatTile(
                                label: l10n.profileBestScore(state.bestScore),
                                value: '${state.bestScore}',
                                icon: FIcons.trophy,
                              ),
                            ),
                            SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: AppStatTile(
                                label: l10n.settingsTheme,
                                value: themeController.darkMode
                                    ? l10n.settingsThemeDark
                                    : l10n.settingsThemeLight,
                                icon: Icons.brightness_6,
                                accent: AppColorSet.info,
                                onTap: themeController.toggleDarkMode,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.md),
                        LinearProgressIndicator(
                          value: controller.achievementProgress,
                          minHeight: AppSpacing.xs / 2,
                          backgroundColor: context.appColor(
                            AppColorSet.fillNeutral,
                          ),
                          color: context.appColor(AppColorSet.fillPrimary),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppCard(
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.welfare,
                      arguments: WelfareRouteArgs(userName: widget.userName),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Container(
                          width: AppSpacing.xxl * 2,
                          height: AppSpacing.xxl * 2,
                          decoration: BoxDecoration(
                            color: context.appColor(
                              AppColorSet.fillPrimarySubtle,
                            ),
                            borderRadius: BorderRadius.circular(
                              context.appShape(AppShapeSet.radiusMd),
                            ),
                          ),
                          child: Icon(
                            Icons.card_giftcard,
                            color: context.appColor(AppColorSet.fillPrimary),
                          ),
                        ),
                        SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.tabWelfare,
                                style: context
                                    .appTypography(AppFontSet.titleSmall)
                                    .textStyle
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.welfareTasksTitle,
                                style: context
                                    .appTypography(AppFontSet.bodySmall)
                                    .textStyle
                                    .copyWith(
                                      color: context.appColor(
                                        AppColorSet.textSecondary,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          FIcons.chevronRight,
                          color: context.appColor(AppColorSet.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(children: _buildRows(controller)),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  AppButton(
                    variant: AppButtonVariant.destructive,
                    label: state.loggingOut
                        ? l10n.profileLoggingOut
                        : l10n.profileLogout,
                    icon: FIcons.logOut,
                    onPressed: state.loggingOut ? null : _handleLogout,
                    loading: state.loggingOut,
                    expanded: true,
                  ),
                ],
              ),
            ),
    );
  }

  List<Widget> _buildRows(ProfileController controller) {
    final widgets = <Widget>[];
    for (final row in controller.rows) {
      widgets.add(
        ProfileRow(
          data: row,
          onTap: row.kind == ProfileRowKind.nickname ? _editNickname : null,
        ),
      );
      widgets.add(const Divider(height: 1));
    }
    return widgets;
  }
}

class _AvatarAction {
  const _AvatarAction(this.source);
  final ImageSource? source;
  static const remove = _AvatarAction(null);
  static _AvatarAction pick(ImageSource source) => _AvatarAction(source);
}

abstract class _Constants {
  static const int avatarAnimMs = 600;
  static const int nicknameMinLength = 2;
  static const int nicknameMaxLength = 20;
  static const double avatarMaxSize = 512;
  static const int avatarImageQuality = 85;
  static const double loadingSize = 64;
  static const double horizontalPadding = 32;
  static const double verticalPadding = 32;
  static const double fieldGap = 12;
  static const double logoLottieHeight = 80;
  static const double logoIconSize = 48;
}
