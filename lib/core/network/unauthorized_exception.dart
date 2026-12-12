/// 服务端判定 token 失效，用于终止重试并阻止错误提示。
class UnauthorizedException implements Exception {
  const UnauthorizedException();
}
