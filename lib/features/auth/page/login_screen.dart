import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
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

  late final AnimationController _shakeController;
  late final VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _Constants.shakeDurationMs),
    );
    _videoController = VideoPlayerController.asset('assets/kunkun.mp4')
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
    _shakeController.dispose();
    _videoController.dispose();
    super.dispose();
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
    final theme = FTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<LoginController>();
    final state = controller.state;
    _syncState(state);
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
            child: Container(
              color: Colors.black.withValues(alpha: _Constants.overlayAlpha),
            ),
          ),

          SafeArea(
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
                          FIcons.messagesSquare,
                          size: _Constants.artIconSize,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: _Constants.smallGap),
                    Text(
                      l10n.loginBrand,
                      textAlign: TextAlign.center,
                      style: theme.typography.xl3.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: _Constants.smallGap),
                    Text(
                      l10n.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.typography.sm.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: _Constants.sectionGap),

                    FTextField(
                      control: FTextFieldControl.managed(
                        controller: _usernameController,
                      ),
                      label: Text(l10n.loginUsernameLabel),
                      hint: l10n.loginUsernameHint,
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
                      hint: l10n.commonPasswordHint,
                      error: state.passwordError != null
                          ? Text(state.passwordError!)
                          : null,
                      textInputAction: TextInputAction.done,
                      onSubmit: (_) => _login(),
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
                          onPress: state.loading ? null : _login,
                          size: FButtonSizeVariant.lg,
                          child: state.loading
                              ? LottieHelper.loadingIndicator(
                                  size: _Constants.buttonLoadingSize,
                                )
                              : Text(
                                  l10n.loginSubmit,
                                  style: const TextStyle(
                                    fontSize: _Constants.buttonFontSize,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: _Constants.fieldGap),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.loginNoAccount,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        FButton(
                          variant: FButtonVariant.ghost,
                          onPress: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.register),
                          child: Text(l10n.loginGoRegister),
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

abstract class _Constants {
  static const int shakeDurationMs = 400;
  static const double overlayAlpha = 0.45;
  static const double horizontalPadding = 32;
  static const double artHeight = 120;
  static const double artIconSize = 80;
  static const double smallGap = 8;
  static const double sectionGap = 40;
  static const double fieldGap = 16;
  static const double fieldGapLarge = 24;
  static const double shakeAmplitude = 6;
  static const double buttonHeight = 48;
  static const double buttonLoadingSize = 28;
  static const double buttonFontSize = 16;
}
