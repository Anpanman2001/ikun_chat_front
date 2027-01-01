import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'ikun'**
  String get appTitle;

  /// No description provided for @commonLoading.
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get commonLoading;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get commonClose;

  /// No description provided for @commonNoData.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get commonNoData;

  /// No description provided for @commonPasswordLabel.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get commonPasswordLabel;

  /// No description provided for @commonPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入密码'**
  String get commonPasswordHint;

  /// No description provided for @commonUsernameLabel.
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get commonUsernameLabel;

  /// No description provided for @commonConfirmPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'请再次输入密码'**
  String get commonConfirmPasswordHint;

  /// No description provided for @commonPasswordRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入密码'**
  String get commonPasswordRequired;

  /// No description provided for @commonUsernameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入用户名'**
  String get commonUsernameRequired;

  /// No description provided for @commonConfirmPasswordRequired.
  ///
  /// In zh, this message translates to:
  /// **'请再次输入密码'**
  String get commonConfirmPasswordRequired;

  /// No description provided for @errorSessionExpired.
  ///
  /// In zh, this message translates to:
  /// **'登录已过期，请重新登录'**
  String get errorSessionExpired;

  /// No description provided for @errorRequestFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'请求失败：{error}'**
  String errorRequestFailedDetail(String error);

  /// No description provided for @errorRequestFailed.
  ///
  /// In zh, this message translates to:
  /// **'请求失败'**
  String get errorRequestFailed;

  /// No description provided for @errorConnectionTimeout.
  ///
  /// In zh, this message translates to:
  /// **'连接超时，请检查网络'**
  String get errorConnectionTimeout;

  /// No description provided for @errorServerTimeout.
  ///
  /// In zh, this message translates to:
  /// **'服务器响应超时'**
  String get errorServerTimeout;

  /// No description provided for @errorNetworkUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'网络连接失败，请检查网络'**
  String get errorNetworkUnavailable;

  /// No description provided for @errorRetryLater.
  ///
  /// In zh, this message translates to:
  /// **'请求失败，请稍后重试'**
  String get errorRetryLater;

  /// No description provided for @notificationChannelName.
  ///
  /// In zh, this message translates to:
  /// **'聊天消息'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDesc.
  ///
  /// In zh, this message translates to:
  /// **'收到新聊天消息时通知'**
  String get notificationChannelDesc;

  /// No description provided for @loginBrand.
  ///
  /// In zh, this message translates to:
  /// **'IKUN'**
  String get loginBrand;

  /// No description provided for @loginSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'黑子和陈老表不能用'**
  String get loginSubtitle;

  /// No description provided for @loginUsernameLabel.
  ///
  /// In zh, this message translates to:
  /// **'坤名'**
  String get loginUsernameLabel;

  /// No description provided for @loginUsernameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入坤名ID，要English'**
  String get loginUsernameHint;

  /// No description provided for @loginSubmit.
  ///
  /// In zh, this message translates to:
  /// **'登 录'**
  String get loginSubmit;

  /// No description provided for @loginNoAccount.
  ///
  /// In zh, this message translates to:
  /// **'还没有账号？'**
  String get loginNoAccount;

  /// No description provided for @loginGoRegister.
  ///
  /// In zh, this message translates to:
  /// **'立即注册'**
  String get loginGoRegister;

  /// No description provided for @loginFailed.
  ///
  /// In zh, this message translates to:
  /// **'登录失败'**
  String get loginFailed;

  /// No description provided for @loginFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'登录失败: {error}'**
  String loginFailedDetail(String error);

  /// No description provided for @loginUsernameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入坤名'**
  String get loginUsernameRequired;

  /// No description provided for @loginUsernameTooShort.
  ///
  /// In zh, this message translates to:
  /// **'用户名至少 2 个字符'**
  String get loginUsernameTooShort;

  /// No description provided for @registerSuccessToast.
  ///
  /// In zh, this message translates to:
  /// **'注册成功，请登录'**
  String get registerSuccessToast;

  /// No description provided for @registerTitle.
  ///
  /// In zh, this message translates to:
  /// **'注册账号'**
  String get registerTitle;

  /// No description provided for @registerCreateTitle.
  ///
  /// In zh, this message translates to:
  /// **'创建新账号'**
  String get registerCreateTitle;

  /// No description provided for @registerUsernameHint.
  ///
  /// In zh, this message translates to:
  /// **'2-32 个字符'**
  String get registerUsernameHint;

  /// No description provided for @registerPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'至少 6 位'**
  String get registerPasswordHint;

  /// No description provided for @registerConfirmLabel.
  ///
  /// In zh, this message translates to:
  /// **'确认密码'**
  String get registerConfirmLabel;

  /// No description provided for @registerSubmit.
  ///
  /// In zh, this message translates to:
  /// **'注 册'**
  String get registerSubmit;

  /// No description provided for @registerHasAccount.
  ///
  /// In zh, this message translates to:
  /// **'已有账号？'**
  String get registerHasAccount;

  /// No description provided for @registerBackToLogin.
  ///
  /// In zh, this message translates to:
  /// **'返回登录'**
  String get registerBackToLogin;

  /// No description provided for @registerFailed.
  ///
  /// In zh, this message translates to:
  /// **'注册失败'**
  String get registerFailed;

  /// No description provided for @registerFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'注册失败: {error}'**
  String registerFailedDetail(String error);

  /// No description provided for @registerUsernameTooShort.
  ///
  /// In zh, this message translates to:
  /// **'用户名至少 2 个字符'**
  String get registerUsernameTooShort;

  /// No description provided for @registerUsernameTooLong.
  ///
  /// In zh, this message translates to:
  /// **'用户名最多 32 个字符'**
  String get registerUsernameTooLong;

  /// No description provided for @registerPasswordTooShort.
  ///
  /// In zh, this message translates to:
  /// **'密码至少 6 位'**
  String get registerPasswordTooShort;

  /// No description provided for @registerPasswordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次密码输入不一致'**
  String get registerPasswordMismatch;

  /// No description provided for @chatTitle.
  ///
  /// In zh, this message translates to:
  /// **'聊天室'**
  String get chatTitle;

  /// No description provided for @chatInputHint.
  ///
  /// In zh, this message translates to:
  /// **'输入消息...'**
  String get chatInputHint;

  /// No description provided for @chatLoadError.
  ///
  /// In zh, this message translates to:
  /// **'无法连接到服务器，请检查网络'**
  String get chatLoadError;

  /// No description provided for @chatImagePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'[图片]'**
  String get chatImagePlaceholder;

  /// No description provided for @chatUnknownUser.
  ///
  /// In zh, this message translates to:
  /// **'未知用户'**
  String get chatUnknownUser;

  /// No description provided for @chatImageSendFailed.
  ///
  /// In zh, this message translates to:
  /// **'图片发送失败，请重试'**
  String get chatImageSendFailed;

  /// No description provided for @chatSendFailed.
  ///
  /// In zh, this message translates to:
  /// **'发送失败，请重试'**
  String get chatSendFailed;

  /// No description provided for @chatConnectionConnected.
  ///
  /// In zh, this message translates to:
  /// **'连接正常'**
  String get chatConnectionConnected;

  /// No description provided for @chatConnectionDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'连接已断开'**
  String get chatConnectionDisconnected;

  /// No description provided for @chatQuickHello.
  ///
  /// In zh, this message translates to:
  /// **'你好'**
  String get chatQuickHello;

  /// No description provided for @chatQuickEmoji.
  ///
  /// In zh, this message translates to:
  /// **'哈哈'**
  String get chatQuickEmoji;

  /// No description provided for @chatQuickThanks.
  ///
  /// In zh, this message translates to:
  /// **'谢谢'**
  String get chatQuickThanks;

  /// No description provided for @chatAiSummaryTitle.
  ///
  /// In zh, this message translates to:
  /// **'消息速览'**
  String get chatAiSummaryTitle;

  /// No description provided for @chatSessionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'会话列表'**
  String get chatSessionsTitle;

  /// No description provided for @chatInsightUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'该功能暂不可用，请稍后再试'**
  String get chatInsightUnavailable;

  /// No description provided for @chatAiSummaryFailed.
  ///
  /// In zh, this message translates to:
  /// **'AI 摘要加载失败: {error}'**
  String chatAiSummaryFailed(String error);

  /// No description provided for @chatFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get chatFilterAll;

  /// No description provided for @chatFilterUnread.
  ///
  /// In zh, this message translates to:
  /// **'未读'**
  String get chatFilterUnread;

  /// No description provided for @chatFilterGroup.
  ///
  /// In zh, this message translates to:
  /// **'群聊'**
  String get chatFilterGroup;

  /// No description provided for @chatNoSessions.
  ///
  /// In zh, this message translates to:
  /// **'暂无会话'**
  String get chatNoSessions;

  /// No description provided for @chatSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索好友、群聊或兴趣话题'**
  String get chatSearchHint;

  /// No description provided for @chatSearchNoResults.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的会话'**
  String get chatSearchNoResults;

  /// No description provided for @chatSessionsFailed.
  ///
  /// In zh, this message translates to:
  /// **'会话列表加载失败: {error}'**
  String chatSessionsFailed(String error);

  /// No description provided for @gameTitle.
  ///
  /// In zh, this message translates to:
  /// **'打地鼠'**
  String get gameTitle;

  /// No description provided for @gameOverTitle.
  ///
  /// In zh, this message translates to:
  /// **'游戏结束！'**
  String get gameOverTitle;

  /// No description provided for @gameScoreCurrent.
  ///
  /// In zh, this message translates to:
  /// **'本次得分：{score}'**
  String gameScoreCurrent(int score);

  /// No description provided for @gameScoreBest.
  ///
  /// In zh, this message translates to:
  /// **'历史最高：{score}'**
  String gameScoreBest(int score);

  /// No description provided for @gameBestScore.
  ///
  /// In zh, this message translates to:
  /// **'最高分: {score}'**
  String gameBestScore(int score);

  /// No description provided for @gameSubmitScore.
  ///
  /// In zh, this message translates to:
  /// **'提交分数'**
  String get gameSubmitScore;

  /// No description provided for @gameViewLeaderboard.
  ///
  /// In zh, this message translates to:
  /// **'查看排行榜'**
  String get gameViewLeaderboard;

  /// No description provided for @gamePlayAgain.
  ///
  /// In zh, this message translates to:
  /// **'再来一局'**
  String get gamePlayAgain;

  /// No description provided for @gameStart.
  ///
  /// In zh, this message translates to:
  /// **'开始游戏'**
  String get gameStart;

  /// No description provided for @gameScorePopup.
  ///
  /// In zh, this message translates to:
  /// **'+{score}'**
  String gameScorePopup(int score);

  /// No description provided for @gameCombo.
  ///
  /// In zh, this message translates to:
  /// **'Combo x{count}'**
  String gameCombo(int count);

  /// No description provided for @gameSubmitSuccess.
  ///
  /// In zh, this message translates to:
  /// **'分数提交成功！'**
  String get gameSubmitSuccess;

  /// No description provided for @gameSubmitFailed.
  ///
  /// In zh, this message translates to:
  /// **'提交分数失败'**
  String get gameSubmitFailed;

  /// No description provided for @gameSubmitFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'提交失败: {error}'**
  String gameSubmitFailedDetail(String error);

  /// No description provided for @gameHeaderScore.
  ///
  /// In zh, this message translates to:
  /// **'分数: {score}'**
  String gameHeaderScore(int score);

  /// No description provided for @gameHeaderTime.
  ///
  /// In zh, this message translates to:
  /// **'时间: {seconds}s'**
  String gameHeaderTime(int seconds);

  /// No description provided for @leaderboardTitle.
  ///
  /// In zh, this message translates to:
  /// **'排行榜'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardMyRank.
  ///
  /// In zh, this message translates to:
  /// **'我的排名：第{rank}名  分数 {score}'**
  String leaderboardMyRank(String rank, String score);

  /// No description provided for @leaderboardLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'获取排行榜失败'**
  String get leaderboardLoadFailed;

  /// No description provided for @myRankLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'获取排名失败'**
  String get myRankLoadFailed;

  /// No description provided for @profileTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get profileTitle;

  /// No description provided for @profileEditNicknameTitle.
  ///
  /// In zh, this message translates to:
  /// **'修改昵称'**
  String get profileEditNicknameTitle;

  /// No description provided for @profileNicknameHint.
  ///
  /// In zh, this message translates to:
  /// **'2-20 个字符'**
  String get profileNicknameHint;

  /// No description provided for @profileNicknameLengthError.
  ///
  /// In zh, this message translates to:
  /// **'昵称长度需在 2-20 个字符之间'**
  String get profileNicknameLengthError;

  /// No description provided for @profilePickFromGallery.
  ///
  /// In zh, this message translates to:
  /// **'从相册选择'**
  String get profilePickFromGallery;

  /// No description provided for @profileTakePhoto.
  ///
  /// In zh, this message translates to:
  /// **'拍照'**
  String get profileTakePhoto;

  /// No description provided for @profileRemoveAvatar.
  ///
  /// In zh, this message translates to:
  /// **'移除头像'**
  String get profileRemoveAvatar;

  /// No description provided for @profileLogoutTitle.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get profileLogoutTitle;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要退出登录吗？'**
  String get profileLogoutConfirm;

  /// No description provided for @profileLogoutConfirmButton.
  ///
  /// In zh, this message translates to:
  /// **'确定退出'**
  String get profileLogoutConfirmButton;

  /// No description provided for @profileLogout.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get profileLogout;

  /// No description provided for @profileLoggingOut.
  ///
  /// In zh, this message translates to:
  /// **'退出中...'**
  String get profileLoggingOut;

  /// No description provided for @profileAvatarHint.
  ///
  /// In zh, this message translates to:
  /// **'点击修改头像，长按旋转'**
  String get profileAvatarHint;

  /// No description provided for @profileNicknameLabel.
  ///
  /// In zh, this message translates to:
  /// **'昵称'**
  String get profileNicknameLabel;

  /// No description provided for @profileUsernameLabel.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get profileUsernameLabel;

  /// No description provided for @profileLoadError.
  ///
  /// In zh, this message translates to:
  /// **'加载失败，下拉刷新重试'**
  String get profileLoadError;

  /// No description provided for @profileNicknameUpdated.
  ///
  /// In zh, this message translates to:
  /// **'昵称修改成功'**
  String get profileNicknameUpdated;

  /// No description provided for @profileAvatarUpdated.
  ///
  /// In zh, this message translates to:
  /// **'头像修改成功'**
  String get profileAvatarUpdated;

  /// No description provided for @profileUpdateFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'修改失败: {error}'**
  String profileUpdateFailedDetail(String error);

  /// No description provided for @profileUploadFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'上传失败: {error}'**
  String profileUploadFailedDetail(String error);

  /// No description provided for @profileLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'获取用户信息失败'**
  String get profileLoadFailed;

  /// No description provided for @profileNicknameUpdateFailed.
  ///
  /// In zh, this message translates to:
  /// **'修改昵称失败'**
  String get profileNicknameUpdateFailed;

  /// No description provided for @profileAvatarUpdateFailed.
  ///
  /// In zh, this message translates to:
  /// **'修改头像失败'**
  String get profileAvatarUpdateFailed;

  /// No description provided for @profileAvatarUploadFailed.
  ///
  /// In zh, this message translates to:
  /// **'上传头像失败'**
  String get profileAvatarUploadFailed;

  /// No description provided for @profileAchievementTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的成就'**
  String get profileAchievementTitle;

  /// No description provided for @profileLevel.
  ///
  /// In zh, this message translates to:
  /// **'等级 {level}'**
  String profileLevel(int level);

  /// No description provided for @profileBestScore.
  ///
  /// In zh, this message translates to:
  /// **'最高分 {score}'**
  String profileBestScore(int score);

  /// No description provided for @profileRank.
  ///
  /// In zh, this message translates to:
  /// **'排名 {rank}'**
  String profileRank(int rank);

  /// No description provided for @profileNotifications.
  ///
  /// In zh, this message translates to:
  /// **'通知 {count}'**
  String profileNotifications(int count);

  /// No description provided for @profileEditShort.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get profileEditShort;

  /// No description provided for @profileUserId.
  ///
  /// In zh, this message translates to:
  /// **'ID: 10086'**
  String get profileUserId;

  /// No description provided for @profileSignature.
  ///
  /// In zh, this message translates to:
  /// **'保持热爱，奔赴山海'**
  String get profileSignature;

  /// No description provided for @profileFollowers.
  ///
  /// In zh, this message translates to:
  /// **'关注'**
  String get profileFollowers;

  /// No description provided for @profileFans.
  ///
  /// In zh, this message translates to:
  /// **'粉丝'**
  String get profileFans;

  /// No description provided for @profileLikes.
  ///
  /// In zh, this message translates to:
  /// **'获赞'**
  String get profileLikes;

  /// No description provided for @profileWorks.
  ///
  /// In zh, this message translates to:
  /// **'我的作品'**
  String get profileWorks;

  /// No description provided for @profileFavorites.
  ///
  /// In zh, this message translates to:
  /// **'我的收藏'**
  String get profileFavorites;

  /// No description provided for @profileHistory.
  ///
  /// In zh, this message translates to:
  /// **'观看历史'**
  String get profileHistory;

  /// No description provided for @profileMessages.
  ///
  /// In zh, this message translates to:
  /// **'消息中心'**
  String get profileMessages;

  /// No description provided for @profileSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get profileSettings;

  /// No description provided for @profileEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑资料'**
  String get profileEditTitle;

  /// No description provided for @profileEditUserId.
  ///
  /// In zh, this message translates to:
  /// **'ID: {id}'**
  String profileEditUserId(String id);

  /// No description provided for @profileEditSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get profileEditSave;

  /// No description provided for @profileEditAvatar.
  ///
  /// In zh, this message translates to:
  /// **'编辑头像'**
  String get profileEditAvatar;

  /// No description provided for @profileEditGender.
  ///
  /// In zh, this message translates to:
  /// **'性别'**
  String get profileEditGender;

  /// No description provided for @profileEditGenderMale.
  ///
  /// In zh, this message translates to:
  /// **'男'**
  String get profileEditGenderMale;

  /// No description provided for @profileEditGenderFemale.
  ///
  /// In zh, this message translates to:
  /// **'女'**
  String get profileEditGenderFemale;

  /// No description provided for @profileEditBirthday.
  ///
  /// In zh, this message translates to:
  /// **'生日'**
  String get profileEditBirthday;

  /// No description provided for @profileEditBirthdayValue.
  ///
  /// In zh, this message translates to:
  /// **'2000-01-01'**
  String get profileEditBirthdayValue;

  /// No description provided for @profileEditRegion.
  ///
  /// In zh, this message translates to:
  /// **'地区'**
  String get profileEditRegion;

  /// No description provided for @profileEditRegionValue.
  ///
  /// In zh, this message translates to:
  /// **'北京'**
  String get profileEditRegionValue;

  /// No description provided for @profileEditSignatureLabel.
  ///
  /// In zh, this message translates to:
  /// **'个性签名'**
  String get profileEditSignatureLabel;

  /// No description provided for @profileEditSignatureValue.
  ///
  /// In zh, this message translates to:
  /// **'热爱游戏与美食的日常'**
  String get profileEditSignatureValue;

  /// No description provided for @profileEditTags.
  ///
  /// In zh, this message translates to:
  /// **'我的标签'**
  String get profileEditTags;

  /// No description provided for @profileEditTagGame.
  ///
  /// In zh, this message translates to:
  /// **'游戏'**
  String get profileEditTagGame;

  /// No description provided for @profileEditTagFood.
  ///
  /// In zh, this message translates to:
  /// **'美食'**
  String get profileEditTagFood;

  /// No description provided for @profileEditTagMusic.
  ///
  /// In zh, this message translates to:
  /// **'音乐'**
  String get profileEditTagMusic;

  /// No description provided for @profileEditCompleteness.
  ///
  /// In zh, this message translates to:
  /// **'资料完善度'**
  String get profileEditCompleteness;

  /// No description provided for @profileEditSaved.
  ///
  /// In zh, this message translates to:
  /// **'资料已保存'**
  String get profileEditSaved;

  /// No description provided for @profileEditSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，请稍后重试'**
  String get profileEditSaveFailed;

  /// No description provided for @settingsTheme.
  ///
  /// In zh, this message translates to:
  /// **'主题模式'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get settingsThemeDark;

  /// No description provided for @tabChat.
  ///
  /// In zh, this message translates to:
  /// **'聊天'**
  String get tabChat;

  /// No description provided for @tabGame.
  ///
  /// In zh, this message translates to:
  /// **'游戏'**
  String get tabGame;

  /// No description provided for @tabWelfare.
  ///
  /// In zh, this message translates to:
  /// **'福利'**
  String get tabWelfare;

  /// No description provided for @tabProfile.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get tabProfile;

  /// No description provided for @tabVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get tabVideo;

  /// No description provided for @videoSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索视频'**
  String get videoSearchHint;

  /// No description provided for @videoCategoryRecommend.
  ///
  /// In zh, this message translates to:
  /// **'推荐'**
  String get videoCategoryRecommend;

  /// No description provided for @videoCategoryHot.
  ///
  /// In zh, this message translates to:
  /// **'热门'**
  String get videoCategoryHot;

  /// No description provided for @videoCategoryGame.
  ///
  /// In zh, this message translates to:
  /// **'游戏'**
  String get videoCategoryGame;

  /// No description provided for @videoCategoryLife.
  ///
  /// In zh, this message translates to:
  /// **'生活'**
  String get videoCategoryLife;

  /// 视频分类标签：按 category code 返回本地化名称
  ///
  /// In zh, this message translates to:
  /// **'{category, select, recommend{推荐} hot{热门} game{游戏} life{生活} other{其他}}'**
  String videoCategoryLabel(String category);

  /// No description provided for @videoPlayableStatus.
  ///
  /// In zh, this message translates to:
  /// **'可播放'**
  String get videoPlayableStatus;

  /// 视频发布时间
  ///
  /// In zh, this message translates to:
  /// **'发布于 {date}'**
  String videoPublishedAt(String date);

  /// No description provided for @videoPlayCount.
  ///
  /// In zh, this message translates to:
  /// **'{count}播放'**
  String videoPlayCount(String count);

  /// No description provided for @videoDanmakuCount.
  ///
  /// In zh, this message translates to:
  /// **'{count}弹幕'**
  String videoDanmakuCount(String count);

  /// No description provided for @videoLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'视频列表加载失败'**
  String get videoLoadFailed;

  /// No description provided for @videoPlayerLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'视频播放失败，请稍后重试'**
  String get videoPlayerLoadFailed;

  /// No description provided for @videoRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get videoRetry;

  /// No description provided for @videoPlayerTitle.
  ///
  /// In zh, this message translates to:
  /// **'视频播放'**
  String get videoPlayerTitle;

  /// No description provided for @videoPlay.
  ///
  /// In zh, this message translates to:
  /// **'播放'**
  String get videoPlay;

  /// No description provided for @videoPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get videoPause;

  /// No description provided for @videoFullscreen.
  ///
  /// In zh, this message translates to:
  /// **'全屏'**
  String get videoFullscreen;

  /// No description provided for @videoExitFullscreen.
  ///
  /// In zh, this message translates to:
  /// **'退出全屏'**
  String get videoExitFullscreen;

  /// 视频详情统计信息
  ///
  /// In zh, this message translates to:
  /// **'播放 {play}  弹幕 {danmaku}  点赞 {like}'**
  String videoStatsLine(String play, String danmaku, String like);

  /// No description provided for @videoActionShare.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get videoActionShare;

  /// No description provided for @videoRelatedTitle.
  ///
  /// In zh, this message translates to:
  /// **'相关推荐'**
  String get videoRelatedTitle;

  /// No description provided for @videoHdTag.
  ///
  /// In zh, this message translates to:
  /// **'高清'**
  String get videoHdTag;

  /// No description provided for @welfarePrizeListHint.
  ///
  /// In zh, this message translates to:
  /// **'有机会刮出以下奖品'**
  String get welfarePrizeListHint;

  /// No description provided for @welfareDailyChanceHint.
  ///
  /// In zh, this message translates to:
  /// **'每日1次抽奖机会，详见活动规则'**
  String get welfareDailyChanceHint;

  /// No description provided for @welfareActivityPeriod.
  ///
  /// In zh, this message translates to:
  /// **'本次活动时间：2026年7月1日-2026年12月31日'**
  String get welfareActivityPeriod;

  /// No description provided for @welfareShare.
  ///
  /// In zh, this message translates to:
  /// **'分享给好友'**
  String get welfareShare;

  /// No description provided for @welfareCompletedTitle.
  ///
  /// In zh, this message translates to:
  /// **'今日份快乐已送达'**
  String get welfareCompletedTitle;

  /// No description provided for @welfareMoreChances.
  ///
  /// In zh, this message translates to:
  /// **'获得更多抽奖机会'**
  String get welfareMoreChances;

  /// No description provided for @welfareCongrats.
  ///
  /// In zh, this message translates to:
  /// **'恭喜！{name}'**
  String welfareCongrats(String name);

  /// No description provided for @welfareWatermark.
  ///
  /// In zh, this message translates to:
  /// **'ONVO'**
  String get welfareWatermark;

  /// No description provided for @welfareScratchArea.
  ///
  /// In zh, this message translates to:
  /// **'刮奖区'**
  String get welfareScratchArea;

  /// No description provided for @welfareTasksTitle.
  ///
  /// In zh, this message translates to:
  /// **'做任务领福利'**
  String get welfareTasksTitle;

  /// No description provided for @welfareHistoryTasks.
  ///
  /// In zh, this message translates to:
  /// **'历史任务'**
  String get welfareHistoryTasks;

  /// No description provided for @welfareTaskShareL60.
  ///
  /// In zh, this message translates to:
  /// **'分享L60交付12万台海报'**
  String get welfareTaskShareL60;

  /// No description provided for @welfareTaskShareNov.
  ///
  /// In zh, this message translates to:
  /// **'分享11月交付量海报'**
  String get welfareTaskShareNov;

  /// No description provided for @welfareRecordsTitle.
  ///
  /// In zh, this message translates to:
  /// **'抽奖记录'**
  String get welfareRecordsTitle;

  /// No description provided for @welfareLogoPrefix.
  ///
  /// In zh, this message translates to:
  /// **'每日'**
  String get welfareLogoPrefix;

  /// No description provided for @welfareLogoAccent.
  ///
  /// In zh, this message translates to:
  /// **'乐'**
  String get welfareLogoAccent;

  /// No description provided for @welfareLogoSuffix.
  ///
  /// In zh, this message translates to:
  /// **'到'**
  String get welfareLogoSuffix;

  /// No description provided for @welfareTaskPointsHint.
  ///
  /// In zh, this message translates to:
  /// **'得积分，规则详情 ›'**
  String get welfareTaskPointsHint;

  /// No description provided for @welfareTaskDeadline.
  ///
  /// In zh, this message translates to:
  /// **'需2026/12/04 00:00前完成'**
  String get welfareTaskDeadline;

  /// No description provided for @welfareClaimTask.
  ///
  /// In zh, this message translates to:
  /// **'领取任务'**
  String get welfareClaimTask;

  /// No description provided for @welfareTaskClaimed.
  ///
  /// In zh, this message translates to:
  /// **'任务已领取，积分稍后到账'**
  String get welfareTaskClaimed;

  /// No description provided for @welfareTaskClaimedShort.
  ///
  /// In zh, this message translates to:
  /// **'已领取'**
  String get welfareTaskClaimedShort;

  /// No description provided for @welfareTaskClaimFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'任务领取失败：{error}'**
  String welfareTaskClaimFailedDetail(String error);

  /// No description provided for @welfareStreakCompleted.
  ///
  /// In zh, this message translates to:
  /// **'已连续抽奖7天，额外抽奖机会已解锁！'**
  String get welfareStreakCompleted;

  /// No description provided for @welfareCoinCaption.
  ///
  /// In zh, this message translates to:
  /// **'Blue Sky Coming'**
  String get welfareCoinCaption;

  /// No description provided for @welfarePrizeWonTitle.
  ///
  /// In zh, this message translates to:
  /// **'恭喜你获得'**
  String get welfarePrizeWonTitle;

  /// No description provided for @welfarePointsHint.
  ///
  /// In zh, this message translates to:
  /// **'积分可在惊喜商城兑换各类精品'**
  String get welfarePointsHint;

  /// No description provided for @welfareViewPrizes.
  ///
  /// In zh, this message translates to:
  /// **'查看奖品'**
  String get welfareViewPrizes;

  /// No description provided for @welfareStreakHint.
  ///
  /// In zh, this message translates to:
  /// **'再连续抽奖 {days} 天，得1次额外抽奖机会！'**
  String welfareStreakHint(int days);

  /// No description provided for @welfareShareJoy.
  ///
  /// In zh, this message translates to:
  /// **'分享喜悦'**
  String get welfareShareJoy;

  /// No description provided for @welfareSubsidyLabel.
  ///
  /// In zh, this message translates to:
  /// **'加电补贴'**
  String get welfareSubsidyLabel;

  /// No description provided for @welfarePrizeAmount.
  ///
  /// In zh, this message translates to:
  /// **'¥{amount}'**
  String welfarePrizeAmount(String amount);

  /// No description provided for @welfareNoRecords.
  ///
  /// In zh, this message translates to:
  /// **'暂无记录，快去刮一张吧'**
  String get welfareNoRecords;

  /// No description provided for @welfareTodayUsed.
  ///
  /// In zh, this message translates to:
  /// **'今日机会已用完'**
  String get welfareTodayUsed;

  /// No description provided for @welfareTodayAvailable.
  ///
  /// In zh, this message translates to:
  /// **'今日可刮：1张普通通卡'**
  String get welfareTodayAvailable;

  /// No description provided for @welfarePageTitle.
  ///
  /// In zh, this message translates to:
  /// **'每日签到'**
  String get welfarePageTitle;

  /// No description provided for @welfareHeroTag.
  ///
  /// In zh, this message translates to:
  /// **'每日乐到'**
  String get welfareHeroTag;

  /// No description provided for @welfareHeroTitleLine1.
  ///
  /// In zh, this message translates to:
  /// **'再连续抽奖 {days} 天'**
  String welfareHeroTitleLine1(int days);

  /// No description provided for @welfareHeroTitleLine2.
  ///
  /// In zh, this message translates to:
  /// **'得 1 次额外抽奖机会！'**
  String get welfareHeroTitleLine2;

  /// No description provided for @welfareHeroTodayUsed.
  ///
  /// In zh, this message translates to:
  /// **'今日机会已用完，明天再来'**
  String get welfareHeroTodayUsed;

  /// No description provided for @welfareScratchHint.
  ///
  /// In zh, this message translates to:
  /// **'手指涂抹刮开涂层，揭晓今日好礼'**
  String get welfareScratchHint;

  /// No description provided for @welfareSubsidyGlyph.
  ///
  /// In zh, this message translates to:
  /// **'补'**
  String get welfareSubsidyGlyph;

  /// No description provided for @welfareTaskSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'每日任务 · 得积分'**
  String get welfareTaskSubtitle;

  /// No description provided for @welfareTaskGo.
  ///
  /// In zh, this message translates to:
  /// **'去完成'**
  String get welfareTaskGo;

  /// No description provided for @welfarePosterTag.
  ///
  /// In zh, this message translates to:
  /// **'登录专属福利'**
  String get welfarePosterTag;

  /// No description provided for @welfarePosterCalendarGlyph.
  ///
  /// In zh, this message translates to:
  /// **'签'**
  String get welfarePosterCalendarGlyph;

  /// No description provided for @welfarePosterCoinAmount.
  ///
  /// In zh, this message translates to:
  /// **'+10'**
  String get welfarePosterCoinAmount;

  /// No description provided for @welfarePosterSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'连续签到 7 天，最高领 30 金币'**
  String get welfarePosterSubtitle;

  /// No description provided for @welfarePosterEntryHint.
  ///
  /// In zh, this message translates to:
  /// **'点击前往每日签到页，好礼等你解锁'**
  String get welfarePosterEntryHint;

  /// No description provided for @welfarePosterEntryAction.
  ///
  /// In zh, this message translates to:
  /// **'去签到 ›'**
  String get welfarePosterEntryAction;

  /// No description provided for @welfareResetSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已重置今日刮卡与签到数据'**
  String get welfareResetSuccess;

  /// No description provided for @welfareResetFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'重置失败: {error}'**
  String welfareResetFailedDetail(String error);

  /// No description provided for @welfareSaveRecordFailedDetail.
  ///
  /// In zh, this message translates to:
  /// **'保存记录失败: {error}'**
  String welfareSaveRecordFailedDetail(String error);

  /// No description provided for @welfarePrizeSubsidy.
  ///
  /// In zh, this message translates to:
  /// **'{amount} 元加电补贴'**
  String welfarePrizeSubsidy(String amount);

  /// No description provided for @welfarePrizePoints.
  ///
  /// In zh, this message translates to:
  /// **'{points}幸运好礼积分'**
  String welfarePrizePoints(String points);

  /// No description provided for @welfarePrizeTryAgain.
  ///
  /// In zh, this message translates to:
  /// **'谢谢参与，明天再来'**
  String get welfarePrizeTryAgain;

  /// No description provided for @profileMediaWork1Title.
  ///
  /// In zh, this message translates to:
  /// **'周末vlog海边日落'**
  String get profileMediaWork1Title;

  /// No description provided for @profileMediaWork2Title.
  ///
  /// In zh, this message translates to:
  /// **'三步搞定穿搭配色'**
  String get profileMediaWork2Title;

  /// No description provided for @profileMediaWork3Title.
  ///
  /// In zh, this message translates to:
  /// **'深夜电台第三期'**
  String get profileMediaWork3Title;

  /// No description provided for @profileMediaWork4Title.
  ///
  /// In zh, this message translates to:
  /// **'城市漫步4K'**
  String get profileMediaWork4Title;

  /// No description provided for @profileMediaFavorite1Title.
  ///
  /// In zh, this message translates to:
  /// **'一个人也要好好吃饭'**
  String get profileMediaFavorite1Title;

  /// No description provided for @profileMediaFavorite2Title.
  ///
  /// In zh, this message translates to:
  /// **'2026秋冬穿搭指南'**
  String get profileMediaFavorite2Title;

  /// No description provided for @profileMediaFavorite3Title.
  ///
  /// In zh, this message translates to:
  /// **'效率提升的5个习惯'**
  String get profileMediaFavorite3Title;

  /// No description provided for @profileMediaFavorite4Title.
  ///
  /// In zh, this message translates to:
  /// **'城市夜景延时摄影'**
  String get profileMediaFavorite4Title;

  /// No description provided for @profileMediaAuthor.
  ///
  /// In zh, this message translates to:
  /// **'作者：{author}'**
  String profileMediaAuthor(String author);

  /// No description provided for @profileMediaStats.
  ///
  /// In zh, this message translates to:
  /// **'播放 {play} · 点赞 {like}'**
  String profileMediaStats(String play, String like);

  /// No description provided for @profileMediaTagPublic.
  ///
  /// In zh, this message translates to:
  /// **'公开'**
  String get profileMediaTagPublic;

  /// No description provided for @profileMediaTagDraft.
  ///
  /// In zh, this message translates to:
  /// **'草稿'**
  String get profileMediaTagDraft;

  /// No description provided for @profileMediaToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get profileMediaToday;

  /// No description provided for @profileMediaYesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天'**
  String get profileMediaYesterday;

  /// No description provided for @profileMediaProgress.
  ///
  /// In zh, this message translates to:
  /// **'进度 {percent}%'**
  String profileMediaProgress(int percent);

  /// No description provided for @profileMediaSearchWorks.
  ///
  /// In zh, this message translates to:
  /// **'搜索我的作品'**
  String get profileMediaSearchWorks;

  /// No description provided for @profileMediaSearchFavorites.
  ///
  /// In zh, this message translates to:
  /// **'搜索收藏内容'**
  String get profileMediaSearchFavorites;

  /// No description provided for @profileMediaSearchHistory.
  ///
  /// In zh, this message translates to:
  /// **'搜索观看记录'**
  String get profileMediaSearchHistory;

  /// No description provided for @profileMediaFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get profileMediaFilterAll;

  /// No description provided for @profileMediaFilterPublished.
  ///
  /// In zh, this message translates to:
  /// **'已发布'**
  String get profileMediaFilterPublished;

  /// No description provided for @profileMediaFilterDraft.
  ///
  /// In zh, this message translates to:
  /// **'草稿'**
  String get profileMediaFilterDraft;

  /// No description provided for @profileMediaFilterVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get profileMediaFilterVideo;

  /// No description provided for @profileMediaFilterImage.
  ///
  /// In zh, this message translates to:
  /// **'图文'**
  String get profileMediaFilterImage;

  /// No description provided for @profileMediaPublish.
  ///
  /// In zh, this message translates to:
  /// **'发布'**
  String get profileMediaPublish;

  /// No description provided for @profileMediaEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get profileMediaEdit;

  /// No description provided for @profileMediaClear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get profileMediaClear;

  /// No description provided for @profileMediaEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无内容'**
  String get profileMediaEmpty;

  /// No description provided for @profileNotificationsAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get profileNotificationsAll;

  /// No description provided for @profileNotificationsUnread.
  ///
  /// In zh, this message translates to:
  /// **'未读'**
  String get profileNotificationsUnread;

  /// No description provided for @profileNotificationsMarkAllRead.
  ///
  /// In zh, this message translates to:
  /// **'全部已读'**
  String get profileNotificationsMarkAllRead;

  /// No description provided for @profileNotificationsHint.
  ///
  /// In zh, this message translates to:
  /// **'你有 {count} 条未读消息'**
  String profileNotificationsHint(int count);

  /// No description provided for @profileNotificationSystemTitle.
  ///
  /// In zh, this message translates to:
  /// **'系统通知'**
  String get profileNotificationSystemTitle;

  /// No description provided for @profileNotificationSystemBody.
  ///
  /// In zh, this message translates to:
  /// **'你的作品《周末vlog》已通过审核'**
  String get profileNotificationSystemBody;

  /// No description provided for @profileNotificationInteractionTitle.
  ///
  /// In zh, this message translates to:
  /// **'互动提醒'**
  String get profileNotificationInteractionTitle;

  /// No description provided for @profileNotificationInteractionBody.
  ///
  /// In zh, this message translates to:
  /// **'用户小明赞了你的作品'**
  String get profileNotificationInteractionBody;

  /// No description provided for @profileNotificationMemberTitle.
  ///
  /// In zh, this message translates to:
  /// **'会员权益'**
  String get profileNotificationMemberTitle;

  /// No description provided for @profileNotificationMemberBody.
  ///
  /// In zh, this message translates to:
  /// **'你的会员权益已升级'**
  String get profileNotificationMemberBody;

  /// No description provided for @profileNotificationActivityTitle.
  ///
  /// In zh, this message translates to:
  /// **'活动提醒'**
  String get profileNotificationActivityTitle;

  /// No description provided for @profileNotificationActivityBody.
  ///
  /// In zh, this message translates to:
  /// **'创作挑战赛开始报名啦'**
  String get profileNotificationActivityBody;

  /// No description provided for @profileNotificationTimeJustNow.
  ///
  /// In zh, this message translates to:
  /// **'刚刚'**
  String get profileNotificationTimeJustNow;

  /// No description provided for @profileNotificationTimeMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{count}分钟前'**
  String profileNotificationTimeMinutes(int count);

  /// No description provided for @profileNotificationTimeYesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天'**
  String get profileNotificationTimeYesterday;

  /// No description provided for @profileNotificationTimeMonday.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get profileNotificationTimeMonday;

  /// No description provided for @profileNotificationsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无消息'**
  String get profileNotificationsEmpty;

  /// No description provided for @settingsAccount.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get settingsAccount;

  /// No description provided for @settingsAccountName.
  ///
  /// In zh, this message translates to:
  /// **'ikun 用户'**
  String get settingsAccountName;

  /// No description provided for @settingsAccountId.
  ///
  /// In zh, this message translates to:
  /// **'ID:{id}'**
  String settingsAccountId(String id);

  /// No description provided for @settingsPreferences.
  ///
  /// In zh, this message translates to:
  /// **'偏好设置'**
  String get settingsPreferences;

  /// No description provided for @settingsDarkMode.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get settingsDarkMode;

  /// No description provided for @settingsDarkModeOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get settingsDarkModeOff;

  /// No description provided for @settingsDarkModeOn.
  ///
  /// In zh, this message translates to:
  /// **'开启'**
  String get settingsDarkModeOn;

  /// No description provided for @settingsNotifications.
  ///
  /// In zh, this message translates to:
  /// **'消息通知'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In zh, this message translates to:
  /// **'已开启'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationsOff.
  ///
  /// In zh, this message translates to:
  /// **'已关闭'**
  String get settingsNotificationsOff;

  /// No description provided for @settingsLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageValue.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get settingsLanguageValue;

  /// No description provided for @settingsAccountSecurity.
  ///
  /// In zh, this message translates to:
  /// **'账号与安全'**
  String get settingsAccountSecurity;

  /// No description provided for @settingsAccountBinding.
  ///
  /// In zh, this message translates to:
  /// **'账号绑定'**
  String get settingsAccountBinding;

  /// No description provided for @settingsAccountBindingValue.
  ///
  /// In zh, this message translates to:
  /// **'手机号 / 邮箱'**
  String get settingsAccountBindingValue;

  /// No description provided for @settingsPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'隐私设置'**
  String get settingsPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get settingsAbout;

  /// No description provided for @settingsHelp.
  ///
  /// In zh, this message translates to:
  /// **'帮助中心'**
  String get settingsHelp;

  /// No description provided for @settingsAboutUs.
  ///
  /// In zh, this message translates to:
  /// **'关于我们'**
  String get settingsAboutUs;

  /// No description provided for @settingsVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本 1.0'**
  String get settingsVersion;

  /// No description provided for @settingsLogout.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get settingsLogout;

  /// No description provided for @settingsComingSoon.
  ///
  /// In zh, this message translates to:
  /// **'功能即将开放'**
  String get settingsComingSoon;

  /// No description provided for @gameCenterTitle.
  ///
  /// In zh, this message translates to:
  /// **'游戏中心'**
  String get gameCenterTitle;

  /// No description provided for @gameCenterSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选一个模式，开始挑战'**
  String get gameCenterSubtitle;

  /// No description provided for @gameModeMathTitle.
  ///
  /// In zh, this message translates to:
  /// **'算术对决'**
  String get gameModeMathTitle;

  /// No description provided for @gameModeMathDesc.
  ///
  /// In zh, this message translates to:
  /// **'手画 > < 比大小，10 题抢速度'**
  String get gameModeMathDesc;

  /// No description provided for @gameModeMathBadge.
  ///
  /// In zh, this message translates to:
  /// **'NEW'**
  String get gameModeMathBadge;

  /// No description provided for @gameModeWhackTitle.
  ///
  /// In zh, this message translates to:
  /// **'快乐打地鼠'**
  String get gameModeWhackTitle;

  /// No description provided for @gameModeWhackDesc.
  ///
  /// In zh, this message translates to:
  /// **'60 秒限时，连击加倍冲高分'**
  String get gameModeWhackDesc;

  /// No description provided for @gameModeAiRace.
  ///
  /// In zh, this message translates to:
  /// **'智能对手竞速'**
  String get gameModeAiRace;

  /// No description provided for @gameModeAsyncPk.
  ///
  /// In zh, this message translates to:
  /// **'榜单异步 PK'**
  String get gameModeAsyncPk;

  /// No description provided for @gameStartDuel.
  ///
  /// In zh, this message translates to:
  /// **'开始对决'**
  String get gameStartDuel;

  /// No description provided for @gameStartWhack.
  ///
  /// In zh, this message translates to:
  /// **'开始游戏'**
  String get gameStartWhack;

  /// No description provided for @gameLeaderboardEntry.
  ///
  /// In zh, this message translates to:
  /// **'算术对决排行榜'**
  String get gameLeaderboardEntry;

  /// No description provided for @gameLeaderboardEntrySub.
  ///
  /// In zh, this message translates to:
  /// **'最快 {time} · 去看看谁能挑战'**
  String gameLeaderboardEntrySub(String time);

  /// No description provided for @gameStatToday.
  ///
  /// In zh, this message translates to:
  /// **'今日场次'**
  String get gameStatToday;

  /// No description provided for @gameStatStreak.
  ///
  /// In zh, this message translates to:
  /// **'最高连胜'**
  String get gameStatStreak;

  /// No description provided for @gameStatRank.
  ///
  /// In zh, this message translates to:
  /// **'排名'**
  String get gameStatRank;

  /// No description provided for @mathLeftFormula.
  ///
  /// In zh, this message translates to:
  /// **'左侧算式'**
  String get mathLeftFormula;

  /// No description provided for @mathRightFormula.
  ///
  /// In zh, this message translates to:
  /// **'右侧算式'**
  String get mathRightFormula;

  /// No description provided for @mathDrawPrompt.
  ///
  /// In zh, this message translates to:
  /// **'在下方手画符号判断大小'**
  String get mathDrawPrompt;

  /// No description provided for @mathDrawHint.
  ///
  /// In zh, this message translates to:
  /// **'手画  >   <  二选一'**
  String get mathDrawHint;

  /// No description provided for @mathRecognized.
  ///
  /// In zh, this message translates to:
  /// **'识别: {symbol}'**
  String mathRecognized(String symbol);

  /// No description provided for @mathQuestionProgress.
  ///
  /// In zh, this message translates to:
  /// **'第 {current} / {total} 题'**
  String mathQuestionProgress(int current, int total);

  /// No description provided for @mathCorrectProgress.
  ///
  /// In zh, this message translates to:
  /// **'答对 {count} / {total}'**
  String mathCorrectProgress(int count, int total);

  /// No description provided for @mathTimeLimit.
  ///
  /// In zh, this message translates to:
  /// **'本题限时'**
  String get mathTimeLimit;

  /// No description provided for @mathSecondsUnit.
  ///
  /// In zh, this message translates to:
  /// **'秒'**
  String get mathSecondsUnit;

  /// No description provided for @mathMe.
  ///
  /// In zh, this message translates to:
  /// **'我'**
  String get mathMe;

  /// No description provided for @mathAiOpponent.
  ///
  /// In zh, this message translates to:
  /// **'智能对手'**
  String get mathAiOpponent;

  /// No description provided for @mathCorrectBanner.
  ///
  /// In zh, this message translates to:
  /// **'答对了！'**
  String get mathCorrectBanner;

  /// No description provided for @mathTimeoutBanner.
  ///
  /// In zh, this message translates to:
  /// **'超时，换一题'**
  String get mathTimeoutBanner;

  /// No description provided for @mathWrongBanner.
  ///
  /// In zh, this message translates to:
  /// **'画错了，换一题'**
  String get mathWrongBanner;

  /// No description provided for @mathFeedbackDetail.
  ///
  /// In zh, this message translates to:
  /// **'识别为 {symbol} · 用时 {seconds}s'**
  String mathFeedbackDetail(String symbol, String seconds);

  /// No description provided for @mathFeedbackTimeout.
  ///
  /// In zh, this message translates to:
  /// **'本题超时 · 自动换一题'**
  String get mathFeedbackTimeout;

  /// No description provided for @mathFeedbackWrong.
  ///
  /// In zh, this message translates to:
  /// **'{expected} 才是正确答案 · 自动换一题'**
  String mathFeedbackWrong(String expected);

  /// No description provided for @mathNextQuestion.
  ///
  /// In zh, this message translates to:
  /// **'即将进入下一题…'**
  String get mathNextQuestion;

  /// No description provided for @mathRuleTitle.
  ///
  /// In zh, this message translates to:
  /// **'手画识别规则'**
  String get mathRuleTitle;

  /// No description provided for @mathRuleWrong.
  ///
  /// In zh, this message translates to:
  /// **'· 画错或超时：本题不计入，自动换一题'**
  String get mathRuleWrong;

  /// No description provided for @mathRuleNoButton.
  ///
  /// In zh, this message translates to:
  /// **'· 纯手画判定，无按钮辅助'**
  String get mathRuleNoButton;

  /// No description provided for @mathRuleBank.
  ///
  /// In zh, this message translates to:
  /// **'· 题库 100 题随机抽题，不重复'**
  String get mathRuleBank;

  /// No description provided for @mathWinTitle.
  ///
  /// In zh, this message translates to:
  /// **'你赢了！'**
  String get mathWinTitle;

  /// No description provided for @mathLoseTitle.
  ///
  /// In zh, this message translates to:
  /// **'再接再厉！'**
  String get mathLoseTitle;

  /// No description provided for @mathWinSubAi.
  ///
  /// In zh, this message translates to:
  /// **'比智能对手快 {seconds}s'**
  String mathWinSubAi(String seconds);

  /// No description provided for @mathLoseSubAi.
  ///
  /// In zh, this message translates to:
  /// **'智能对手快了 {seconds}s'**
  String mathLoseSubAi(String seconds);

  /// No description provided for @mathWinSubAsync.
  ///
  /// In zh, this message translates to:
  /// **'比 {seconds}s 更快完成'**
  String mathWinSubAsync(String seconds);

  /// No description provided for @mathLoseSubAsync.
  ///
  /// In zh, this message translates to:
  /// **'比目标慢 {seconds}s'**
  String mathLoseSubAsync(String seconds);

  /// No description provided for @mathCompareTitle.
  ///
  /// In zh, this message translates to:
  /// **'完成用时对比'**
  String get mathCompareTitle;

  /// No description provided for @mathTimeSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{seconds}s'**
  String mathTimeSeconds(String seconds);

  /// No description provided for @mathAccuracy.
  ///
  /// In zh, this message translates to:
  /// **'答对 {count} 题 · 正确率 {rate}%'**
  String mathAccuracy(int count, int rate);

  /// No description provided for @mathScoreConvert.
  ///
  /// In zh, this message translates to:
  /// **'折算榜单成绩'**
  String get mathScoreConvert;

  /// No description provided for @mathScorePoints.
  ///
  /// In zh, this message translates to:
  /// **'{score} 分'**
  String mathScorePoints(int score);

  /// No description provided for @mathCanChallenge.
  ///
  /// In zh, this message translates to:
  /// **'已可挑战榜单'**
  String get mathCanChallenge;

  /// No description provided for @mathViewLeaderboard.
  ///
  /// In zh, this message translates to:
  /// **'查看排行榜 / 挑战 TA'**
  String get mathViewLeaderboard;

  /// No description provided for @mathLeaderboardTitle.
  ///
  /// In zh, this message translates to:
  /// **'算术对决榜'**
  String get mathLeaderboardTitle;

  /// No description provided for @mathLeaderboardSub.
  ///
  /// In zh, this message translates to:
  /// **'选择一位玩家发起异步 PK，比谁更快'**
  String get mathLeaderboardSub;

  /// No description provided for @mathFastestRank.
  ///
  /// In zh, this message translates to:
  /// **'最快用时排行'**
  String get mathFastestRank;

  /// No description provided for @mathChallenge.
  ///
  /// In zh, this message translates to:
  /// **'挑战 TA'**
  String get mathChallenge;

  /// No description provided for @mathStartMyChallenge.
  ///
  /// In zh, this message translates to:
  /// **'开始我的挑战'**
  String get mathStartMyChallenge;

  /// No description provided for @mathPkHeader.
  ///
  /// In zh, this message translates to:
  /// **'发起异步 PK'**
  String get mathPkHeader;

  /// No description provided for @mathPkGoal.
  ///
  /// In zh, this message translates to:
  /// **'击败 {seconds} 即可反超'**
  String mathPkGoal(String seconds);

  /// No description provided for @mathPkGoalSub.
  ///
  /// In zh, this message translates to:
  /// **'同一套 10 题，用时更短者获胜'**
  String get mathPkGoalSub;

  /// No description provided for @mathRulesTitle.
  ///
  /// In zh, this message translates to:
  /// **'玩法规则'**
  String get mathRulesTitle;

  /// No description provided for @mathRule1.
  ///
  /// In zh, this message translates to:
  /// **'1. 每题随机出左右两个四则混合算式'**
  String get mathRule1;

  /// No description provided for @mathRule2.
  ///
  /// In zh, this message translates to:
  /// **'2. 手画 > < 判断两边大小'**
  String get mathRule2;

  /// No description provided for @mathRule3.
  ///
  /// In zh, this message translates to:
  /// **'3. 每题限时 10 秒，答对 10 题完成'**
  String get mathRule3;

  /// No description provided for @mathRule4.
  ///
  /// In zh, this message translates to:
  /// **'4. 题库 100 题随机抽题，用时越短越强'**
  String get mathRule4;

  /// No description provided for @mathRule5.
  ///
  /// In zh, this message translates to:
  /// **'5. 成绩折算分数，计入总排行榜'**
  String get mathRule5;

  /// No description provided for @mathAiModeNote.
  ///
  /// In zh, this message translates to:
  /// **'也可选「智能对手竞速」实时对战'**
  String get mathAiModeNote;

  /// No description provided for @mathAiModeNoteSub.
  ///
  /// In zh, this message translates to:
  /// **'两个模式成绩均计入同一榜单'**
  String get mathAiModeNoteSub;

  /// No description provided for @mathStartChallenge.
  ///
  /// In zh, this message translates to:
  /// **'开始挑战'**
  String get mathStartChallenge;

  /// No description provided for @mathMyTime.
  ///
  /// In zh, this message translates to:
  /// **'最快用时 {seconds}'**
  String mathMyTime(String seconds);

  /// No description provided for @mathIncompleteAi.
  ///
  /// In zh, this message translates to:
  /// **'智能对手先完成了 10 题，下次加油'**
  String get mathIncompleteAi;

  /// No description provided for @mathIncompleteTarget.
  ///
  /// In zh, this message translates to:
  /// **'未能在目标用时内答对 10 题'**
  String get mathIncompleteTarget;

  /// No description provided for @authBrandMark.
  ///
  /// In zh, this message translates to:
  /// **'IK'**
  String get authBrandMark;

  /// No description provided for @chatHomeGreeting.
  ///
  /// In zh, this message translates to:
  /// **'嗨，{name}'**
  String chatHomeGreeting(String name);

  /// No description provided for @chatHomeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'今天想和谁聊聊？'**
  String get chatHomeSubtitle;

  /// No description provided for @chatFeaturedGroupsTitle.
  ///
  /// In zh, this message translates to:
  /// **'发现同好圈子'**
  String get chatFeaturedGroupsTitle;

  /// No description provided for @chatRecentChatsTitle.
  ///
  /// In zh, this message translates to:
  /// **'最近会话'**
  String get chatRecentChatsTitle;

  /// No description provided for @gameHeroTag.
  ///
  /// In zh, this message translates to:
  /// **'热门玩法'**
  String get gameHeroTag;

  /// No description provided for @gameFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get gameFilterAll;

  /// No description provided for @gameFilterDuel.
  ///
  /// In zh, this message translates to:
  /// **'竞技对战'**
  String get gameFilterDuel;

  /// No description provided for @gameFilterCasual.
  ///
  /// In zh, this message translates to:
  /// **'休闲益智'**
  String get gameFilterCasual;

  /// No description provided for @gamePopularModesTitle.
  ///
  /// In zh, this message translates to:
  /// **'人气玩法'**
  String get gamePopularModesTitle;

  /// No description provided for @gameRankShortAction.
  ///
  /// In zh, this message translates to:
  /// **'去冲榜'**
  String get gameRankShortAction;

  /// No description provided for @videoFeaturedTag.
  ///
  /// In zh, this message translates to:
  /// **'精选 · 音乐现场'**
  String get videoFeaturedTag;

  /// No description provided for @videoGuessYouLike.
  ///
  /// In zh, this message translates to:
  /// **'猜你喜欢'**
  String get videoGuessYouLike;

  /// No description provided for @profileCheckInTitle.
  ///
  /// In zh, this message translates to:
  /// **'签到领金币，连签赢好礼'**
  String get profileCheckInTitle;

  /// No description provided for @profileCheckInSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'今日签到 +10 金币 · 连续签到赢好礼'**
  String get profileCheckInSubtitle;

  /// No description provided for @profileCheckInAction.
  ///
  /// In zh, this message translates to:
  /// **'去签到'**
  String get profileCheckInAction;

  /// No description provided for @chatDirectTag.
  ///
  /// In zh, this message translates to:
  /// **'好友'**
  String get chatDirectTag;

  /// No description provided for @chatViewAllAction.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get chatViewAllAction;

  /// No description provided for @chatStoryMyStatus.
  ///
  /// In zh, this message translates to:
  /// **'我的状态'**
  String get chatStoryMyStatus;

  /// No description provided for @chatInterestTribe.
  ///
  /// In zh, this message translates to:
  /// **'兴趣部落'**
  String get chatInterestTribe;

  /// No description provided for @chatHotChattingLabel.
  ///
  /// In zh, this message translates to:
  /// **'{count} 人热聊中'**
  String chatHotChattingLabel(String count);

  /// No description provided for @chatFeaturedDemoTitle.
  ///
  /// In zh, this message translates to:
  /// **'音乐节现场 · 摇滚与浪漫'**
  String get chatFeaturedDemoTitle;

  /// No description provided for @chatFeaturedDemoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'今晚 20:00 线上听歌房 · 126 人在线'**
  String get chatFeaturedDemoSubtitle;

  /// No description provided for @chatHotNowTitle.
  ///
  /// In zh, this message translates to:
  /// **'正在热聊'**
  String get chatHotNowTitle;

  /// No description provided for @chatSwitchBatchAction.
  ///
  /// In zh, this message translates to:
  /// **'换一批'**
  String get chatSwitchBatchAction;

  /// No description provided for @gameSeasonStatusTag.
  ///
  /// In zh, this message translates to:
  /// **'S8 赛季进行中'**
  String get gameSeasonStatusTag;

  /// No description provided for @gameWeeklyTopTag.
  ///
  /// In zh, this message translates to:
  /// **'本周热度 TOP 1'**
  String get gameWeeklyTopTag;

  /// No description provided for @gameHeroShowcaseTitle.
  ///
  /// In zh, this message translates to:
  /// **'霓虹街机：极限对决'**
  String get gameHeroShowcaseTitle;

  /// No description provided for @gameHeroShowcaseSub.
  ///
  /// In zh, this message translates to:
  /// **'万人同服竞技 · 好友组队开黑'**
  String get gameHeroShowcaseSub;

  /// No description provided for @gameBenefitDailyText.
  ///
  /// In zh, this message translates to:
  /// **'每日首胜送金币'**
  String get gameBenefitDailyText;

  /// No description provided for @gameBoostStatusText.
  ///
  /// In zh, this message translates to:
  /// **'加速已开启'**
  String get gameBoostStatusText;

  /// No description provided for @gameClaimBenefitAction.
  ///
  /// In zh, this message translates to:
  /// **'领福利'**
  String get gameClaimBenefitAction;

  /// No description provided for @gameHotGamesTitle.
  ///
  /// In zh, this message translates to:
  /// **'热门游戏'**
  String get gameHotGamesTitle;

  /// No description provided for @gameRankShortLink.
  ///
  /// In zh, this message translates to:
  /// **'排行榜'**
  String get gameRankShortLink;

  /// No description provided for @gameTagHot.
  ///
  /// In zh, this message translates to:
  /// **'热门'**
  String get gameTagHot;

  /// No description provided for @gameTagNew.
  ///
  /// In zh, this message translates to:
  /// **'新品'**
  String get gameTagNew;

  /// No description provided for @gameFilterRole.
  ///
  /// In zh, this message translates to:
  /// **'角色扮演'**
  String get gameFilterRole;

  /// No description provided for @gameMoreAction.
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get gameMoreAction;

  /// No description provided for @gameMiniWhackTitle.
  ///
  /// In zh, this message translates to:
  /// **'疯狂打地鼠'**
  String get gameMiniWhackTitle;

  /// No description provided for @gameMiniWhackSub.
  ///
  /// In zh, this message translates to:
  /// **'最高赢 50 金币'**
  String get gameMiniWhackSub;

  /// No description provided for @gameMiniMathTitle.
  ///
  /// In zh, this message translates to:
  /// **'算术大对决'**
  String get gameMiniMathTitle;

  /// No description provided for @gameMiniMathSub.
  ///
  /// In zh, this message translates to:
  /// **'好友实时 PK'**
  String get gameMiniMathSub;

  /// No description provided for @gameSeasonRankTitle.
  ///
  /// In zh, this message translates to:
  /// **'巅峰赛季 · 冲击荣耀榜'**
  String get gameSeasonRankTitle;

  /// No description provided for @profileLevelBadge.
  ///
  /// In zh, this message translates to:
  /// **'Lv.{level} 闪耀'**
  String profileLevelBadge(String level);

  /// No description provided for @profileDailyBenefitTag.
  ///
  /// In zh, this message translates to:
  /// **'每日福利'**
  String get profileDailyBenefitTag;

  /// No description provided for @profileWalletLabel.
  ///
  /// In zh, this message translates to:
  /// **'我的钱包'**
  String get profileWalletLabel;

  /// No description provided for @profileMedalWallLabel.
  ///
  /// In zh, this message translates to:
  /// **'勋章墙'**
  String get profileMedalWallLabel;

  /// No description provided for @profileCreatorLabel.
  ///
  /// In zh, this message translates to:
  /// **'创作中心'**
  String get profileCreatorLabel;

  /// No description provided for @profileGameStatsLabel.
  ///
  /// In zh, this message translates to:
  /// **'游戏战绩'**
  String get profileGameStatsLabel;

  /// No description provided for @profileLitBadges.
  ///
  /// In zh, this message translates to:
  /// **'已点亮 {count} 枚成就徽章'**
  String profileLitBadges(String count);

  /// No description provided for @profileBadgeUnlockSub.
  ///
  /// In zh, this message translates to:
  /// **'集齐徽章解锁专属装扮'**
  String get profileBadgeUnlockSub;

  /// No description provided for @videoPlaysSuffix.
  ///
  /// In zh, this message translates to:
  /// **'· {count} 次播放'**
  String videoPlaysSuffix(String count);

  /// No description provided for @videoWaterfallLabel.
  ///
  /// In zh, this message translates to:
  /// **'瀑布流'**
  String get videoWaterfallLabel;

  /// No description provided for @chatMiniTagEsports.
  ///
  /// In zh, this message translates to:
  /// **'电竞开黑'**
  String get chatMiniTagEsports;

  /// No description provided for @chatMiniTagWeekend.
  ///
  /// In zh, this message translates to:
  /// **'周末生活'**
  String get chatMiniTagWeekend;

  /// No description provided for @chatMiniTagTravel.
  ///
  /// In zh, this message translates to:
  /// **'周边出行'**
  String get chatMiniTagTravel;

  /// No description provided for @chatMiniTitleEsports.
  ///
  /// In zh, this message translates to:
  /// **'峡谷开黑小分队'**
  String get chatMiniTitleEsports;

  /// No description provided for @chatMiniSubEsports.
  ///
  /// In zh, this message translates to:
  /// **'32 人组队中'**
  String get chatMiniSubEsports;

  /// No description provided for @chatMiniTitleCoffee.
  ///
  /// In zh, this message translates to:
  /// **'咖啡探店搭子群'**
  String get chatMiniTitleCoffee;

  /// No description provided for @chatMiniSubCoffee.
  ///
  /// In zh, this message translates to:
  /// **'86 条新消息'**
  String get chatMiniSubCoffee;

  /// No description provided for @chatMiniTitleTravel.
  ///
  /// In zh, this message translates to:
  /// **'周边徒步小分队'**
  String get chatMiniTitleTravel;

  /// No description provided for @chatMiniSubTravel.
  ///
  /// In zh, this message translates to:
  /// **'56 人想找搭子'**
  String get chatMiniSubTravel;

  /// No description provided for @gameMiniRoleTitle.
  ///
  /// In zh, this message translates to:
  /// **'星际远征'**
  String get gameMiniRoleTitle;

  /// No description provided for @gameMiniRoleSub.
  ///
  /// In zh, this message translates to:
  /// **'组队副本挑战'**
  String get gameMiniRoleSub;

  /// No description provided for @chatStoryDemoName1.
  ///
  /// In zh, this message translates to:
  /// **'小夏 · 在线'**
  String get chatStoryDemoName1;

  /// No description provided for @chatStoryDemoName2.
  ///
  /// In zh, this message translates to:
  /// **'阿杰'**
  String get chatStoryDemoName2;

  /// No description provided for @chatStoryDemoName3.
  ///
  /// In zh, this message translates to:
  /// **'Leo'**
  String get chatStoryDemoName3;

  /// No description provided for @chatStoryDemoName4.
  ///
  /// In zh, this message translates to:
  /// **'Momo'**
  String get chatStoryDemoName4;

  /// No description provided for @gameSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索玩法'**
  String get gameSearchHint;

  /// No description provided for @chatSayHiFallback.
  ///
  /// In zh, this message translates to:
  /// **'打个招呼，开启新对话吧'**
  String get chatSayHiFallback;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
