import '../../../core/config/app_config.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/unauthorized_exception.dart';
import '../../../models/user_model.dart';

/// 资料页唯一数据入口，只负责接口访问与 DTO 解析，可注入 ApiClient 便于测试。
class ProfileRepository {
  ProfileRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<UserModel> fetchProfile() async {
    final result = await _api.get<Map<String, dynamic>>(
      '/api/user/profile',
      fromJson: _asMap,
    );
    return UserModel.fromJson(
      _unwrap(result, AppL10n.require.profileLoadFailed),
    );
  }

  Future<String> updateNickname(String nickname) async {
    final result = await _api.put<Map<String, dynamic>>(
      '/api/user/nickname',
      fromJson: _asMap,
      data: {'nickname': nickname},
    );
    return _unwrap(result, AppL10n.require.profileNicknameUpdateFailed)['nickname']
        as String;
  }

  Future<String?> updateAvatar(String? avatarUrl) async {
    final result = await _api.put<Map<String, dynamic>>(
      '/api/user/avatar',
      fromJson: _asMap,
      data: {'avatar_url': avatarUrl},
    );
    return _unwrap(
      result,
      AppL10n.require.profileAvatarUpdateFailed,
    )['avatar_url'] as String?;
  }

  Future<String> uploadAvatar(String filePath) async {
    final result = await _api.upload<Map<String, dynamic>>(
      '/api/upload',
      filePath: filePath,
      field: 'image',
      fromJson: _asMap,
    );
    final raw = _unwrap(
      result,
      AppL10n.require.profileAvatarUploadFailed,
    )['image_url'] as String? ?? '';
    return raw.startsWith('/') ? '${AppConfig.baseUrl}$raw' : raw;
  }

  static Map<String, dynamic> _asMap(dynamic json) =>
      Map<String, dynamic>.from(json as Map);

  static Map<String, dynamic> _unwrap(
    ApiResult<Map<String, dynamic>> result,
    String fallback,
  ) =>
      result.when(
        success: (data) => data,
        failure: (status, message) {
          if (status == 401 || status == 403) {
            throw const UnauthorizedException();
          }
          throw Exception(message.isEmpty ? fallback : message);
        },
      );
}
