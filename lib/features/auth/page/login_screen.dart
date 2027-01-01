import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_text_field.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/login_controller.dart';
import '../model/login_state.dart';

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

/// 登录页视图：读取 State，负责输入、动画、导航与提示。
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView>
    with SingleTickerProviderStateMixin {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();

  late final AnimationController _shakeController;
  late final VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();
    _usernameFocus.addListener(_handleFocusChange);
    _passwordFocus.addListener(_handleFocusChange);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _Constants.shakeDurationMs),
    );
    _videoController = VideoPlayerController.asset(_Constants.videoAsset)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _videoController.setLooping(true);
        _videoController.play();
      });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    _shakeController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  void _syncState(LoginState state) {
    if (!state.validationFailed &&
        state.failureMessage == null &&
        !state.succeeded) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<LoginController>();
      final current = controller.state;

      if (current.validationFailed) {
        _shakeController.forward(from: 0);
        if (current.usernameError != null) {
          _usernameFocus.requestFocus();
        } else if (current.passwordError != null) {
          _passwordFocus.requestFocus();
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
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.main,
          arguments: MainRouteArgs(
            userId: controller.userId ?? '',
            userName: controller.userName ?? '',
          ),
        );
      }
    });
  }

  Future<void> _login() => context.read<LoginController>().login(
    username: _usernameController.text,
    password: _passwordController.text,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<LoginController>();
    final state = controller.state;
    _syncState(state);
    final isVideoReady = _videoController.value.isInitialized;

    final onGlass = context.appColor(AppColorSet.textOnPrimary);
    final subduedOnGlass = onGlass.withValues(alpha: 0.75);

    return FScaffold(
      childPad: false,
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
            Positioned.fill(
              child: ColoredBox(
                color: context.appColor(AppColorSet.background),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColor(AppColorSet.overlayScrim),
                    context
                        .appColor(AppColorSet.overlayScrim)
                        .withValues(alpha: 0.12),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.formMaxWidth,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  child: AppCard(
                    style: AppCardStyle.glass,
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
                              FIcons.messagesSquare,
                              size: AppSpacing.xxl * 2,
                              color: onGlass,
                            ),
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.loginBrand,
                          textAlign: TextAlign.center,
                          style: context
                              .appTypography(AppFontSet.headline)
                              .textStyle
                              .copyWith(
                                color: onGlass,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.loginSubtitle,
                          textAlign: TextAlign.center,
                          style: context
                              .appTypography(AppFontSet.body)
                              .textStyle
                              .copyWith(color: subduedOnGlass),
                        ),
                        SizedBox(height: AppSpacing.xl),

                        AppTextField(
                          controller: _usernameController,
                          focusNode: _usernameFocus,
                          label: l10n.loginUsernameLabel,
                          hint: l10n.loginUsernameHint,
                          icon: AppIcons.user,
                          errorText: _usernameFocus.hasFocus
                              ? state.usernameError
                              : null,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => controller.clearUsernameError(),
                        ),
                        SizedBox(height: AppSpacing.lg),

                        AppTextField(
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          label: l10n.commonPasswordLabel,
                          hint: l10n.commonPasswordHint,
                          icon: Icons.lock_outline,
                          obscure: true,
                          errorText: _passwordFocus.hasFocus
                              ? state.passwordError
                              : null,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => controller.clearPasswordError(),
                          onSubmitted: (_) => _login(),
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
                            label: l10n.loginSubmit,
                            onPressed: state.loading ? null : _login,
                            loading: state.loading,
                            expanded: true,
                          ),
                        ),
                        SizedBox(height: AppSpacing.md),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.loginNoAccount,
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
                              onPressed: () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.register),
                              style: TextButton.styleFrom(
                                foregroundColor: context.appColor(
                                  AppColorSet.fillPrimary,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                textStyle: context
                                    .appTypography(AppFontSet.bodySmall)
                                    .textStyle
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              child: Text(l10n.loginGoRegister),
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
        ],
      ),
    );
  }
}

abstract class _Constants {
  static const int shakeDurationMs = 400;
  static const double shakeAmplitude = 6;
  static const String videoAsset = 'assets/kunkun.mp4';
}
