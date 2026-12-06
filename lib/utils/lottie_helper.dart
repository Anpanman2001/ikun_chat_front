import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Lottie 动画工具类。
/// 所有动画已本地化到 assets/lottie/，不再依赖远程 CDN。
class LottieHelper {
  // ---- 通用 ----
  static const String loading = 'assets/lottie/loading.json';
  static const String success = 'assets/lottie/success.json';

  // ---- 聊天 ----
  static const String chatBubble = 'assets/lottie/chat_bubble.json';
  static const String sendPlane = 'assets/lottie/send_plane.json';

  // ---- 游戏 ----
  static const String moleIdle = 'assets/lottie/mole_idle.json';
  static const String scorePopup = 'assets/lottie/score_popup.json';
  static const String trophy = 'assets/lottie/trophy.json';
  static const String heartBeat = 'assets/lottie/heart_beat.json';

  // ---- 个人中心 ----
  static const String avatarSpin = 'assets/lottie/avatar_spin.json';
  static const String exitDoor = 'assets/lottie/exit_door.json';

  // ================================================================
  //  工厂方法
  // ================================================================

  /// 本地 Lottie 组件（保留 network 方法名以兼容既有调用点）。
  static Widget network(
    String asset, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    bool repeat = true,
    Widget? placeholder,
  }) {
    return Lottie.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      repeat: repeat,
      animate: true,
      errorBuilder: (context, error, stackTrace) {
        return placeholder ??
            const SizedBox(
              width: 48,
              height: 48,
              child: Center(child: Icon(Icons.animation, color: Colors.grey)),
            );
      },
      frameBuilder: (context, child, composition) {
        if (composition == null) {
          return placeholder ??
              const SizedBox(
                width: 48,
                height: 48,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
        }
        return child;
      },
    );
  }

  /// 加载转圈（替代 CircularProgressIndicator）
  static Widget loadingIndicator({double size = 48}) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        loading,
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }

  /// 聊天 loading 占位
  static Widget chatLoading({double size = 80}) {
    return Center(
      child: Lottie.asset(chatBubble, width: size, height: size, repeat: true),
    );
  }
}
