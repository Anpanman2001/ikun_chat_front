import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_header.dart';
import '../../../uikit/widgets/error_state.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/profile_controller.dart';
import '../model/profile_state.dart';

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
      child: ProfileView(userName: userName, sessionUserId: sessionUserId),
    );
  }
}

/// 资料页视图：读取 Controller 的 State / ViewModel，负责 UI 与交互。
class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.userName,
    required this.sessionUserId,
  });

  final String userName;
  final String sessionUserId;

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

  void _openSecondaryPage(int index) {
    const routes = [
      AppRoutes.profileWorks,
      AppRoutes.profileFavorites,
      AppRoutes.profileHistory,
      AppRoutes.profileNotifications,
      AppRoutes.profileSettings,
    ];
    Navigator.of(context).pushNamed(
      routes[index],
      arguments: ProfileRouteArgs(
        userId: widget.sessionUserId,
        userName: widget.userName,
      ),
    );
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
              leading: const Icon(AppIcons.camera),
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
                  AppIcons.logout,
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
    final state = controller.state;
    _syncMessages(state);

    return FScaffold(
      childPad: false,
      header: AppHeader(
        title: Text(l10n.profileTitle),
        titleAlignment: Alignment.center,
        trailing: [
          FHeaderAction(
            icon: Icon(
              AppIcons.settings,
              size: AppSpacing.lg,
              color: context.appColor(AppColorSet.textSecondary),
            ),
            onPress: () => _openSecondaryPage(4),
          ),
        ],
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
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                children: [
                  _profileCard(context, controller, l10n),
                  SizedBox(height: AppSpacing.md),
                  _statsCard(context, state, l10n),
                  SizedBox(height: AppSpacing.md),
                  _menuCard(context, l10n),
                  SizedBox(height: AppSpacing.md),
                  _memberBanner(context, l10n),
                  SizedBox(height: AppSpacing.lg),
                  AppButton(
                    variant: AppButtonVariant.destructive,
                    label: state.loggingOut
                        ? l10n.profileLoggingOut
                        : l10n.profileLogout,
                    icon: AppIcons.logout,
                    onPressed: state.loggingOut ? null : _handleLogout,
                    loading: state.loggingOut,
                    expanded: true,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _profileCard(
    BuildContext context,
    ProfileController controller,
    AppLocalizations l10n,
  ) {
    final name = controller.headerData.userName.isNotEmpty
        ? controller.headerData.userName
        : widget.userName;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      showShadow: false,
      child: Row(
        children: [
          AppAvatar(
            initial: name.substring(0, 1),
            imageUrl: controller.headerData.avatarUrl,
            size: AppAvatarSize.large,
            onTap: _editAvatar,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTypography(AppFontSet.titleSmall).textStyle
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: AppSpacing.xs / 2),
                Text(
                  l10n.profileUserId,
                  style: context.appTypography(AppFontSet.caption).textStyle
                      .copyWith(color: context.appColor(AppColorSet.textTertiary)),
                ),
                SizedBox(height: AppSpacing.xs / 2),
                Text(
                  l10n.profileSignature,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTypography(AppFontSet.bodySmall).textStyle
                      .copyWith(color: context.appColor(AppColorSet.textSecondary)),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: _editNickname,
            borderRadius: BorderRadius.circular(
              context.appShape(AppShapeSet.radiusSm),
            ),
            child: Container(
              width: 44,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.appColor(AppColorSet.fillPrimarySubtle),
                borderRadius: BorderRadius.circular(
                  context.appShape(AppShapeSet.radiusSm),
                ),
              ),
              child: Text(
                l10n.profileEditShort,
                style: context.appTypography(AppFontSet.labelSmall).textStyle
                    .copyWith(
                      color: context.appColor(AppColorSet.fillPrimary),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsCard(
    BuildContext context,
    ProfileState state,
    AppLocalizations l10n,
  ) {
    final values = [
      (l10n.profileFollowers, '${state.bestScore}'),
      (l10n.profileFans, '${state.rank}'),
      (l10n.profileLikes, '${state.unreadNotifications}'),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      showShadow: false,
      child: Row(
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0)
              Container(
                width: context.appShape(AppShapeSet.borderWidthThin),
                height: AppSpacing.xl * 2,
                color: context.appColor(AppColorSet.border),
              ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    values[i].$2,
                    style: context.appTypography(AppFontSet.title).textStyle
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: AppSpacing.xs / 2),
                  Text(
                    values[i].$1,
                    style: context.appTypography(AppFontSet.caption).textStyle
                        .copyWith(color: context.appColor(AppColorSet.textSecondary)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final items = [
      (l10n.profileWorks, AppIcons.video, false),
      (l10n.profileFavorites, AppIcons.favorite, false),
      (l10n.profileHistory, AppIcons.history, false),
      (l10n.profileMessages, AppIcons.message, false),
      (l10n.profileSettings, AppIcons.settings, true),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      showShadow: false,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            InkWell(
              onTap: () => _openSecondaryPage(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + AppSpacing.xs / 2,
                ),
                child: Row(
                  children: [
                    Icon(
                      items[i].$2,
                      size: AppSpacing.xl,
                      color: context.appColor(AppColorSet.textSecondary),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        items[i].$1,
                        style: context.appTypography(AppFontSet.body).textStyle,
                      ),
                    ),
                    Icon(
                      AppIcons.chevronRight,
                      size: AppSpacing.xl,
                      color: context.appColor(AppColorSet.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
            if (i < items.length - 1)
              Divider(
                height: 1,
                indent: AppSpacing.xl * 3 + AppSpacing.md,
                endIndent: AppSpacing.md,
                color: context.appColor(AppColorSet.border),
              ),
          ],
        ],
      ),
    );
  }

  Widget _memberBanner(BuildContext context, AppLocalizations l10n) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.welfare,
        arguments: WelfareRouteArgs(userName: widget.userName),
      ),
      borderRadius: BorderRadius.circular(context.appShape(AppShapeSet.radiusSm)),
      child: Container(
        height: AppSpacing.xl * 2,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: context.appColor(AppColorSet.fillPrimarySubtle),
          borderRadius: BorderRadius.circular(
            context.appShape(AppShapeSet.radiusSm),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.profileMemberBanner,
                style: context.appTypography(AppFontSet.body).textStyle.copyWith(
                      color: context.appColor(AppColorSet.fillPrimary),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Icon(
              AppIcons.chevronRight,
              size: AppSpacing.xl,
              color: context.appColor(AppColorSet.fillPrimary),
            ),
          ],
        ),
      ),
    );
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
  static const double fieldGap = 12;
  static const double logoLottieHeight = 80;
  static const double logoIconSize = 48;
}
