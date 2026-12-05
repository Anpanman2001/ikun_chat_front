import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../uikit/widgets/error_state.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/profile_controller.dart';
import '../model/profile_state.dart';
import '../widget/profile_header.dart';
import '../widget/profile_row.dart';

/// 资料页入口：注入 Controller 并触发首次加载。
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileController(userName: userName)..initialize(),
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

  @override
  void initState() {
    super.initState();
    _avatarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _avatarController.dispose();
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
      if (actionError != null &&
          controller.state.actionError == actionError) {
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
    final controller = context.read<ProfileController>();
    final input = TextEditingController(
      text: controller.state.profile?.nickname ?? '',
    );
    final result = await showFDialog<String>(
      context: context,
      builder: (ctx, style, animation) => FDialog(
        title: const Text('修改昵称'),
        body: FTextField(
          control: FTextFieldControl.managed(controller: input),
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
            onPress: () => Navigator.of(ctx).pop(input.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    input.dispose();

    if (result == null || result.isEmpty || !mounted) return;
    if (result.length < 2 || result.length > 20) {
      showFToast(
        context: context,
        variant: FToastVariant.destructive,
        title: const Text('昵称长度需在 2-20 个字符之间'),
      );
      return;
    }
    await controller.updateNickname(result);
  }

  Future<void> _editAvatar() async {
    final controller = context.read<ProfileController>();
    final hasAvatar = controller.headerData.avatarUrl != null;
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
                title: const Text(
                  '移除头像',
                  style: TextStyle(color: Colors.red),
                ),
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
    final state = controller.state;
    _syncMessages(state);

    return FScaffold(
      header: FHeader.nested(
        title: const Text('我的'),
        titleAlignment: Alignment.center,
      ),
      child: state.loading
          ? Center(child: LottieHelper.loadingIndicator(size: 64))
          : state.errorMessage != null
          ? ErrorState(
              message: state.errorMessage!,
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
                  ProfileHeader(
                    data: controller.headerData,
                    animation: _avatarController,
                    onTap: _editAvatar,
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onLongPress: () =>
                        _avatarController.forward(from: 0),
                    child: Center(
                      child: Text(
                        controller.headerData.hint,
                        style: TextStyle(
                          color: theme.colors.mutedForeground,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ..._buildRows(controller),
                  const Divider(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: state.loggingOut ? null : _handleLogout,
                      prefix: const Icon(FIcons.logOut),
                      child: Text(
                        state.loggingOut ? '退出中...' : '退出登录',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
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
