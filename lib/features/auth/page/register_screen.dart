import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_header.dart';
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
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<RegisterController>();
    final state = controller.state;
    _syncState(state);

    return FScaffold(
      header: AppHeader(
        title: Text(l10n.registerTitle),
        titleAlignment: Alignment.center,
        leading: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.formMaxWidth,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: AppSpacing.xxl * 3,
                      child: LottieHelper.network(
                        LottieHelper.chatBubble,
                        placeholder: Icon(
                          FIcons.userPlus,
                          size: AppSpacing.xxl * 2,
                          color: context.appColor(AppColorSet.fillPrimary),
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.registerCreateTitle,
                      textAlign: TextAlign.center,
                      style: context
                          .appTypography(AppFontSet.headline)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textPrimary),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    SizedBox(height: AppSpacing.xl),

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
                    SizedBox(height: AppSpacing.lg),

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
                    SizedBox(height: AppSpacing.lg),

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
                    SizedBox(height: AppSpacing.xl),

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
                      child: AppButton(
                        label: l10n.registerSubmit,
                        onPressed: state.loading ? null : _register,
                        loading: state.loading,
                        expanded: true,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.registerHasAccount,
                          style: context
                              .appTypography(AppFontSet.bodySmall)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.textSecondary,
                                ),
                              ),
                        ),
                        AppButton(
                          variant: AppButtonVariant.ghost,
                          label: l10n.registerBackToLogin,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const int shakeDurationMs = 400;
  static const double shakeAmplitude = 6;
}
