import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/error_state.dart';
import '../controller/profile_controller.dart';
import '../model/profile_state.dart';
import '../widget/profile_cover_header.dart';
import '../widget/profile_visual_sections.dart';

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
      )..initialize(),
      child: ProfileView(userName: userName, sessionUserId: sessionUserId),
    );
  }
}

/// 资料页视图：P7 视觉优先版（风景封面 + 叠压头像 + 签到视觉卡 + 彩色宫格）。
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

class _ProfileViewState extends State<ProfileView> {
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

  void _openEditProfile() {
    AnalyticsService.instance.event(AnalyticsEvents.profileEditOpen);
    Navigator.of(context).pushNamed(
      AppRoutes.profileEdit,
      arguments: ProfileRouteArgs(
        userId: widget.sessionUserId,
        userName: widget.userName,
      ),
    );
  }

  void _openWelfare() {
    final name = widget.userName;
    if (name.isEmpty) return;
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.welfare, arguments: WelfareRouteArgs(userName: name));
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
      if (picked != null && mounted) {
        await controller.uploadAvatar(picked.path);
      }
    } else {
      await controller.updateAvatar(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<ProfileController>();
    final state = controller.state;
    _syncMessages(state);

    final name = controller.headerData.userName.isNotEmpty
        ? controller.headerData.userName
        : widget.userName;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return FScaffold(
      childPad: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ColoredBox(
          color: context.appColor(AppColorSet.background),
          child: RefreshIndicator(
            onRefresh: controller.refreshAll,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: bottomInset + AppSpacing.xl),
              children: [
                ProfileCoverHeader(
                  userName: name,
                  userId: widget.sessionUserId,
                  avatarUrl: controller.headerData.avatarUrl,
                  rank: state.rank.clamp(1, 99),
                  signature: l10n.profileSignature,
                  onEditProfile: _openEditProfile,
                  onOpenSettings: () => _openSecondaryPage(4),
                  onEditAvatar: _editAvatar,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: state.loading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.xxl * 2,
                          ),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : state.errorMessage != null
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: ErrorState(
                            message: state.errorMessage!,
                            onRetry: controller.loadProfile,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: AppSpacing.sm),
                            ProfileStatsBanner(
                              likes: '${state.bestScore}',
                              followers: '${state.unreadNotifications}',
                              fans: '${state.rank}',
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ProfileCheckInCard(onTap: _openWelfare),
                            const SizedBox(height: AppSpacing.md),
                            ProfileColorGridCard(
                              onWallet: _openWelfare,
                              onMedals: () => _openSecondaryPage(0),
                              onCreator: () => _openSecondaryPage(1),
                              onGameStats: () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.mathDuel),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ProfileHonorBanner(
                              badgeCount:
                                  (state.bestScore > 0 ? 5 : 3) +
                                  (state.rank > 0 ? 3 : 0),
                              onTap: () => _openSecondaryPage(0),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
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
  static const double avatarMaxSize = 512;
  static const int avatarImageQuality = 85;
}
