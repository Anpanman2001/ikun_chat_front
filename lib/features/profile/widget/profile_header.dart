import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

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
    final theme = FTheme.of(context);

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
                    scale: 1 +
                        (animation.value <= 0.5
                            ? animation.value * 0.2
                            : (1 - animation.value) * 0.2),
                    child: child,
                  ),
                );
              },
              child: _buildAvatar(theme),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  FIcons.pencil,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(FThemeData theme) {
    final url = data.avatarUrl;
    if (url != null) {
      return FAvatar(image: NetworkImage(url), size: 104);
    }
    return FAvatar.raw(
      size: 104,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colors.secondary,
          shape: BoxShape.circle,
        ),
        child: Icon(FIcons.user, size: 52, color: theme.colors.primary),
      ),
    );
  }
}
