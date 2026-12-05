import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../../core/router/app_routes.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/login_controller.dart';

/// 登录页入口：注入 Controller。
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginController(),
      child: const LoginView(),
    );
  }
}

/// 登录页视图：负责输入、动画、导航与提示，校验和请求交给 Controller。
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView>
    with SingleTickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _shakeController;
  late final VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _videoController = VideoPlayerController.asset('assets/kunkun.mp4')
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _videoController.setLooping(true);
        _videoController.play();
      });

    final controller = context.read<LoginController>();
    controller.onSuccess = _handleSuccess;
    controller.onError = _error;
    controller.onValidationFailed = _triggerShake;
  }

  void _triggerShake() {
    if (!mounted) return;
    _shakeController.forward(from: 0);
  }

  void _error(String message) {
    if (!mounted) return;
    showFToast(
      context: context,
      variant: FToastVariant.destructive,
      title: Text(message),
    );
  }

  void _handleSuccess() {
    if (!mounted) return;
    final controller = context.read<LoginController>();
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.main,
      arguments: MainRouteArgs(
        userId: controller.userId ?? '',
        userName: controller.userName ?? '',
      ),
    );
  }

  Future<void> _login() {
    return context.read<LoginController>().login(
      username: _usernameController.text,
      password: _passwordController.text,
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _shakeController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    final controller = context.watch<LoginController>();
    final isVideoReady = _videoController.value.isInitialized;

    return FScaffold(
      child: Stack(
        children: [
          if (isVideoReady)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: VideoPlayer(_videoController),
                ),
              ),
            )
          else
            Positioned.fill(child: Container(color: theme.colors.background)),

          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.45)),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 120,
                      child: LottieHelper.network(
                        LottieHelper.chatBubble,
                        placeholder: Icon(
                          FIcons.messagesSquare,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'IKUN',
                      textAlign: TextAlign.center,
                      style: theme.typography.xl3.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '黑子和陈老表不能用',
                      textAlign: TextAlign.center,
                      style: theme.typography.sm.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 40),

                    FTextField(
                      control: FTextFieldControl.managed(
                        controller: _usernameController,
                      ),
                      label: const Text('坤名'),
                      hint: '请输入坤名ID，要English',
                      error: controller.usernameError != null
                          ? Text(controller.usernameError!)
                          : null,
                      textInputAction: TextInputAction.next,
                      prefixBuilder: (context, style, variants) =>
                          const Icon(FIcons.user),
                    ),
                    const SizedBox(height: 16),

                    FTextField.password(
                      control: FTextFieldControl.managed(
                        controller: _passwordController,
                      ),
                      label: const Text('密码'),
                      hint: '请输入密码',
                      error: controller.passwordError != null
                          ? Text(controller.passwordError!)
                          : null,
                      textInputAction: TextInputAction.done,
                      onSubmit: (_) => _login(),
                    ),
                    const SizedBox(height: 24),

                    AnimatedBuilder(
                      animation: _shakeController,
                      builder: (context, child) {
                        final offset =
                            (_shakeController.value * 2 - 1) *
                            6 *
                            (1 - _shakeController.value).abs();
                        return Transform.translate(
                          offset: Offset(offset, 0),
                          child: child,
                        );
                      },
                      child: SizedBox(
                        height: 48,
                        child: FButton(
                          onPress: controller.loading ? null : _login,
                          size: FButtonSizeVariant.lg,
                          child: controller.loading
                              ? LottieHelper.loadingIndicator(size: 28)
                              : const Text(
                                  '登 录',
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '还没有账号？',
                          style: TextStyle(color: Colors.white70),
                        ),
                        FButton(
                          variant: FButtonVariant.ghost,
                          onPress: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.register),
                          child: const Text('立即注册'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
