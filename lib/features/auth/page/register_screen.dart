import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/register_controller.dart';
import '../model/register_state.dart';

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

/// 注册页视图：读取 State，负责输入、动画、提示与返回。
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
      duration: const Duration(milliseconds: _Constants.shakeDurationMs),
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

  void _syncState(RegisterState state) {
    if (!state.validationFailed &&
        state.failureMessage == null &&
        !state.succeeded) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final controller = context.read<RegisterController>();
      final current = controller.state;

      if (current.validationFailed) {
        _shakeController.forward(from: 0);
        controller.clearValidationFailed();
      }
      if (current.failureMessage != null) {
        showFToast(
          context: context,
          variant: FToastVariant.destructive,
          title: Text(current.failureMessage!),
        );
        controller.clearFailure();
      }
      if (current.succeeded) {
        controller.clearSucceeded();
        showFToast(context: context, title: Text(l10n.registerSuccessToast));
        Navigator.of(context).pop();
      }
    });
  }

  Future<void> _register() => context.read<RegisterController>().register(
    username: _usernameController.text,
    password: _passwordController.text,
    confirmPassword: _confirmPasswordController.text,
  );

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<RegisterController>();
    final state = controller.state;
    _syncState(state);

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.registerTitle),
        titleAlignment: Alignment.center,
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: _Constants.horizontalPadding,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _Constants.artHeight,
                  child: LottieHelper.network(
                    LottieHelper.chatBubble,
                    placeholder: Icon(
                      FIcons.userPlus,
                      size: _Constants.artIconSize,
                      color: theme.colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: _Constants.smallGap),
                Text(
                  l10n.registerCreateTitle,
                  textAlign: TextAlign.center,
                  style: theme.typography.xl2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: _Constants.sectionGap),

                FTextField(
                  control: FTextFieldControl.managed(
                    controller: _usernameController,
                  ),
                  label: Text(l10n.commonUsernameLabel),
                  hint: l10n.registerUsernameHint,
                  error: state.usernameError != null
                      ? Text(state.usernameError!)
                      : null,
                  textInputAction: TextInputAction.next,
                  prefixBuilder: (context, style, variants) =>
                      const Icon(FIcons.user),
                ),
                const SizedBox(height: _Constants.fieldGap),

                FTextField.password(
                  control: FTextFieldControl.managed(
                    controller: _passwordController,
                  ),
                  label: Text(l10n.commonPasswordLabel),
                  hint: l10n.registerPasswordHint,
                  error: state.passwordError != null
                      ? Text(state.passwordError!)
                      : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: _Constants.fieldGap),

                FTextField.password(
                  control: FTextFieldControl.managed(
                    controller: _confirmPasswordController,
                  ),
                  label: Text(l10n.registerConfirmLabel),
                  hint: l10n.commonConfirmPasswordHint,
                  error: state.confirmError != null
                      ? Text(state.confirmError!)
                      : null,
                  textInputAction: TextInputAction.done,
                  onSubmit: (_) => _register(),
                ),
                const SizedBox(height: _Constants.fieldGapLarge),

                AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    final offset =
                        (_shakeController.value * 2 - 1) *
                        _Constants.shakeAmplitude *
                        (1 - _shakeController.value).abs();
                    return Transform.translate(
                      offset: Offset(offset, 0),
                      child: child,
                    );
                  },
                  child: SizedBox(
                    height: _Constants.buttonHeight,
                    child: FButton(
                      onPress: state.loading ? null : _register,
                      size: FButtonSizeVariant.lg,
                      child: state.loading
                          ? LottieHelper.loadingIndicator(
                              size: _Constants.buttonLoadingSize,
                            )
                          : Text(
                              l10n.registerSubmit,
                              style: const TextStyle(
                                fontSize: _Constants.buttonFontSize,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: _Constants.smallGap),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.registerHasAccount,
                      style: TextStyle(color: theme.colors.mutedForeground),
                    ),
                    FButton(
                      variant: FButtonVariant.ghost,
                      onPress: () => Navigator.of(context).pop(),
                      child: Text(l10n.registerBackToLogin),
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

abstract class _Constants {
  static const int shakeDurationMs = 400;
  static const double horizontalPadding = 32;
  static const double artHeight = 100;
  static const double artIconSize = 72;
  static const double smallGap = 12;
  static const double sectionGap = 32;
  static const double fieldGap = 16;
  static const double fieldGapLarge = 24;
  static const double shakeAmplitude = 6;
  static const double buttonHeight = 48;
  static const double buttonLoadingSize = 28;
  static const double buttonFontSize = 16;
}
