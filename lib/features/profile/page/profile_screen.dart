import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../uikit/widgets/error_state.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/profile_controller.dart';
import '../widget/profile_row.dart';

/// 资料页入口：注入 Controller。
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          ProfileController(userName: userName)..initialize(),
      child: ProfileView(userName: userName),
    );
  }
}

/// 资料页视图：只负责 UI、弹窗与事件转发。
class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.userName});

  final String userName;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _avatarController;

  @override
  void initState() {
    super.initState();
    _avatarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    final controller = context.read<ProfileController>();
    controller.onNotice = _notice;
    controller.onError = _error;
  }

  void _notice(String message) {
    if (!mounted) return;
    showFToast(context: context, title: Text(message));
  }

  void _error(String message) {
    if (!mounted) return;
    showFToast(
      context: context,
      variant: FToastVariant.destructive,
      title: Text(message),
    );
  }

  @override
  void dispose() {
    _avatarController.dispose();
    super.dispose();
  }

  Future<void> _editNickname() async {
    final controller = TextEditingController(
      text: context.read<ProfileController>().profile?.nickname ?? '',
    );
    final result = await showFDialog<String>(
      context: context,
      builder: (ctx, style, animation) => FDialog(
        title: const Text('修改昵称'),
        body: FTextField(
          control: FTextFieldControl.managed(controller: controller),
          hint: '2-20 个字符',
          maxLength: 20,
          autofocus: true,
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FButton(
            onPress: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result == null || result.isEmpty || !mounted) return;
    if (result.length < 2 || result.length > 20) {
      _error('昵称长度需在 2-20 个字符之间');
      return;
    }
    await context.read<ProfileController>().updateNickname(result);
  }

  Future<void> _editAvatar() async {
    final controller = context.read<ProfileController>();
    final hasAvatar = controller.profile?.avatarUrl != null;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选择'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('拍照'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            if (hasAvatar)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('移除头像', style: TextStyle(color: Colors.red)),
                onTap: () => Navigator.of(ctx).pop(null),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;

    if (source != null) {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null) await controller.uploadAvatar(picked.path);
    } else if (hasAvatar) {
      await controller.updateAvatar(null);
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showFDialog<bool>(
      context: context,
      builder: (ctx, style, animation) => FDialog(
        title: const Text('退出登录'),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('确定要退出登录吗？'),
            const SizedBox(height: 12),
            SizedBox(
              height: 80,
              child: LottieHelper.network(
                LottieHelper.exitDoor,
                placeholder: Icon(
                  FIcons.logOut,
                  size: 48,
                  color: FTheme.of(context).colors.mutedForeground,
                ),
              ),
            ),
          ],
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FButton(
            onPress: () => Navigator.of(ctx).pop(true),
            child: const Text('确定退出'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await context.read<ProfileController>().logout();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    final controller = context.watch<ProfileController>();
    final profile = controller.profile;

    return FScaffold(
      header: FHeader.nested(
        title: const Text('我的'),
        titleAlignment: Alignment.center,
      ),
      child: controller.loading
          ? Center(child: LottieHelper.loadingIndicator(size: 64))
          : controller.error != null
          ? ErrorState(
              message: controller.error!,
              onRetry: controller.loadProfile,
            )
          : RefreshIndicator(
              onRefresh: controller.loadProfile,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 32,
                ),
                children: [
                  GestureDetector(
                    onTap: _editAvatar,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _avatarController,
                            builder: (context, child) {
                              final angle =
                                  _avatarController.value * 2 * 3.14159;
                              return Transform.rotate(
                                angle: angle,
                                child: Transform.scale(
                                  scale: 1 +
                                      (_avatarController.value <= 0.5
                                          ? _avatarController.value * 0.2
                                          : (1 - _avatarController.value) * 0.2),
                                  child: child,
                                ),
                              );
                            },
                            child: profile?.avatarUrl != null
                                ? FAvatar(
                                    image: NetworkImage(profile!.avatarUrl!),
                                    size: 104,
                                  )
                                : FAvatar.raw(
                                    size: 104,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: theme.colors.secondary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        FIcons.user,
                                        size: 52,
                                        color: theme.colors.primary,
                                      ),
                                    ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: theme.colors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                FIcons.pencil,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onLongPress: () =>
                        _avatarController.forward(from: 0),
                    child: Center(
                      child: Text(
                        '点击修改头像，长按旋转',
                        style: TextStyle(
                          color: theme.colors.mutedForeground,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ProfileRow(
                    icon: FIcons.idCard,
                    label: '昵称',
                    value: profile?.nickname ?? '',
                    trailing: Icon(
                      FIcons.chevronRight,
                      color: theme.colors.mutedForeground,
                    ),
                    onTap: _editNickname,
                  ),
                  const Divider(height: 1),
                  ProfileRow(
                    icon: FIcons.user,
                    label: '账号',
                    value: profile?.username ?? widget.userName,
                  ),
                  const Divider(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: controller.loggingOut ? null : _handleLogout,
                      prefix: const Icon(FIcons.logOut),
                      child: Text(
                        controller.loggingOut ? '退出中...' : '退出登录',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
