import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 资料页头像区域的展示数据，由 Controller 生成。
class ProfileHeaderData {
  const ProfileHeaderData({
    required this.avatarUrl,
    required this.userName,
    required this.hint,
  });

  final String? avatarUrl;
  final String userName;
  final String hint;
}

/// 纯展示组件：不读 Provider、不做业务判断。
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.data,
    required this.animation,
    required this.onTap,
  });

  final ProfileHeaderData data;
  final Animation<double> animation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final angle = animation.value * 2 * 3.14159;
                return Transform.rotate(
                  angle: angle,
                  child: Transform.scale(
                    scale:
                        1 +
                        (animation.value <= 0.5
                            ? animation.value * 0.2
                            : (1 - animation.value) * 0.2),
                    child: child,
                  ),
                );
              },
              child: _buildAvatar(context),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: context.appColor(AppColorSet.fillPrimary),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  FIcons.pencil,
                  size: AppSpacing.lg,
                  color: context.appColor(AppColorSet.textOnPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final url = data.avatarUrl;
    if (url != null) {
      return FAvatar(
        image: NetworkImage(url),
        size: AppSpacing.xxl * 3 + AppSpacing.md,
      );
    }
    return FAvatar.raw(
      size: AppSpacing.xxl * 3 + AppSpacing.md,
      child: Container(
        decoration: BoxDecoration(
          color: context.appColor(AppColorSet.fillPrimarySubtle),
          shape: BoxShape.circle,
        ),
        child: Icon(
          FIcons.user,
          size: AppSpacing.xxl * 2,
          color: context.appColor(AppColorSet.fillPrimary),
        ),
      ),
    );
  }
}
