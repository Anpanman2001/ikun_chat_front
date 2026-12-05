import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../utils/lottie_helper.dart';
import '../controller/register_controller.dart';

/// 注册页入口：注入 Controller。
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterController(),
      child: const RegisterView(),
    );
  }
}

/// 注册页视图：负责输入、动画、提示与返回，校验和请求交给 Controller。
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView>
    with SingleTickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    final controller = context.read<RegisterController>();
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
    showFToast(context: context, title: const Text('注册成功，请登录'));
    Navigator.of(context).pop();
  }

  Future<void> _register() {
    return context.read<RegisterController>().register(
      username: _usernameController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    final controller = context.watch<RegisterController>();

    return FScaffold(
      header: FHeader.nested(
        title: const Text('注册账号'),
        titleAlignment: Alignment.center,
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 100,
                  child: LottieHelper.network(
                    LottieHelper.chatBubble,
                    placeholder: Icon(
                      FIcons.userPlus,
                      size: 72,
                      color: theme.colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '创建新账号',
                  textAlign: TextAlign.center,
                  style: theme.typography.xl2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),

                FTextField(
                  control: FTextFieldControl.managed(
                    controller: _usernameController,
                  ),
                  label: const Text('用户名'),
                  hint: '2-32 个字符',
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
                  hint: '至少 6 位',
                  error: controller.passwordError != null
                      ? Text(controller.passwordError!)
                      : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                FTextField.password(
                  control: FTextFieldControl.managed(
                    controller: _confirmPasswordController,
                  ),
                  label: const Text('确认密码'),
                  hint: '请再次输入密码',
                  error: controller.confirmError != null
                      ? Text(controller.confirmError!)
                      : null,
                  textInputAction: TextInputAction.done,
                  onSubmit: (_) => _register(),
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
                      onPress: controller.loading ? null : _register,
                      size: FButtonSizeVariant.lg,
                      child: controller.loading
                          ? LottieHelper.loadingIndicator(size: 28)
                          : const Text('注 册', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '已有账号？',
                      style: TextStyle(color: theme.colors.mutedForeground),
                    ),
                    FButton(
                      variant: FButtonVariant.ghost,
                      onPress: () => Navigator.of(context).pop(),
                      child: const Text('返回登录'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
