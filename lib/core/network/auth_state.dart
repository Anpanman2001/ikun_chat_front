/// 供网络层读取的轻量鉴权状态，避免 services 与状态管理层循环依赖。
class AuthState {
  String? token;
  void Function()? onUnauthorized;

  bool get isLoggedIn => token != null && token!.isNotEmpty;
}
