import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_header.dart';
import '../../../uikit/widgets/app_text_field.dart';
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
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _usernameFocus.addListener(_handleFocusChange);
    _passwordFocus.addListener(_handleFocusChange);
    _confirmFocus.addListener(_handleFocusChange);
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
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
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
        if (current.usernameError != null) {
          _usernameFocus.requestFocus();
        } else if (current.passwordError != null) {
          _passwordFocus.requestFocus();
        } else if (current.confirmError != null) {
          _confirmFocus.requestFocus();
        }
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
      childPad: false,
      header: AppHeader(
        title: Text(l10n.registerTitle),
        titleAlignment: Alignment.centerLeft,
        leading: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
        style: FHeaderStyleDelta.delta(
          constraints: const BoxConstraints(),
          padding: EdgeInsetsGeometryDelta.value(
            EdgeInsets.symmetric(horizontal: AppSpacing.md),
          ),
          titleTextStyle: TextStyleDelta.delta(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          decoration: DecorationDelta.boxDelta(
            color: context.appColor(AppColorSet.surface),
            border: Border(
              bottom: BorderSide(
                color: context.appColor(AppColorSet.border),
                width: context.appShape(AppShapeSet.borderWidthThin),
              ),
            ),
          ),
        ),
      ),
      child: Material(
        color: context.appColor(AppColorSet.background),
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.formMaxWidth,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: AppSpacing.xl * 3,
                        height: AppSpacing.xl * 3,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.appColor(
                            AppColorSet.fillPrimarySubtle,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          l10n.authBrandMark,
                          style: context
                              .appTypography(AppFontSet.titleLarge)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.fillPrimary,
                                ),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.registerCreateTitle,
                      textAlign: TextAlign.center,
                      style: context
                          .appTypography(AppFontSet.title)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textPrimary),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppTextField(
                            controller: _usernameController,
                            focusNode: _usernameFocus,
                            label: l10n.commonUsernameLabel,
                            hint: l10n.registerUsernameHint,
                            icon: AppIcons.user,
                            errorText: _usernameFocus.hasFocus
                                ? state.usernameError
                                : null,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => controller.clearUsernameError(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            label: l10n.commonPasswordLabel,
                            hint: l10n.registerPasswordHint,
                            icon: Icons.lock_outline,
                            obscure: true,
                            errorText: _passwordFocus.hasFocus
                                ? state.passwordError
                                : null,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => controller.clearPasswordError(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            controller: _confirmPasswordController,
                            focusNode: _confirmFocus,
                            label: l10n.registerConfirmLabel,
                            hint: l10n.commonConfirmPasswordHint,
                            icon: Icons.lock_outline,
                            obscure: true,
                            errorText: _confirmFocus.hasFocus
                                ? state.confirmError
                                : null,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => controller.clearConfirmError(),
                            onSubmitted: (_) => _register(),
                          ),
                          const SizedBox(height: AppSpacing.lg),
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
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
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
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: context.appColor(
                              AppColorSet.fillPrimary,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            textStyle: context
                                .appTypography(AppFontSet.bodySmall)
                                .textStyle
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          child: Text(l10n.registerBackToLogin),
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
