import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// 单个地鼠洞的展示数据，由 Controller 生成。
class GameCellData {
  const GameCellData({required this.index, required this.state});

  final int index;

  /// 0=空, 1=冒出中, 2=等待被敲, 3=被打中, 4=缩回中
  final int state;
}

/// 纯展示组件：地鼠状态动画，不持有游戏逻辑。
class GameCell extends StatelessWidget {
  const GameCell({super.key, required this.data, required this.onTap});

  final GameCellData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: data.state == 0
          ? _buildHole(context)
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _buildMole(
                data.state,
                key: ValueKey('mole_${data.index}_${data.state}'),
              ),
            ),
    );
  }

  Widget _buildHole(BuildContext context) {
    final theme = FTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colors.muted,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildMole(int state, {Key? key}) {
    final widget = Container(
      key: key,
      decoration: BoxDecoration(
        color: state == 3 ? Colors.orange[300] : Colors.brown[400],
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: _Constants.shadowBlur,
            offset: Offset(0, _Constants.shadowOffsetY),
          ),
        ],
      ),
      child: Center(
        child: Text(
          state == 3 ? '💥' : '🐹',
          style: const TextStyle(fontSize: _Constants.moleFontSize),
        ),
      ),
    );

    return Transform.scale(
      scale: _moleSize(state),
      child: Opacity(
        opacity: state == 4 ? 0.2 : 1.0,
        child: Transform.rotate(angle: state == 3 ? 0.3 : 0, child: widget),
      ),
    );
  }

  double _moleSize(int state) => switch (state) {
    1 => 1.15,
    2 => 1.0,
    3 => 0.7,
    4 => 0.2,
    _ => 1.0,
  };
}

abstract class _Constants {
  static const double moleFontSize = 32;
  static const double shadowBlur = 4;
  static const double shadowOffsetY = 2;
}
