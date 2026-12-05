/// 主页 Shell 状态。
class ShellState {
  const ShellState({this.currentIndex = 0});

  final int currentIndex;

  ShellState copyWith({int? currentIndex}) =>
      ShellState(currentIndex: currentIndex ?? this.currentIndex);
}
