// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'ikun';

  @override
  String get commonLoading => '加载中...';

  @override
  String get commonRetry => '重试';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonClose => '关闭';

  @override
  String get commonNoData => '暂无数据';

  @override
  String get commonPasswordLabel => '密码';

  @override
  String get commonPasswordHint => '请输入密码';

  @override
  String get commonUsernameLabel => '用户名';

  @override
  String get commonConfirmPasswordHint => '请再次输入密码';

  @override
  String get commonPasswordRequired => '请输入密码';

  @override
  String get commonUsernameRequired => '请输入用户名';

  @override
  String get commonConfirmPasswordRequired => '请再次输入密码';

  @override
  String get errorSessionExpired => '登录已过期，请重新登录';

  @override
  String errorRequestFailedDetail(String error) {
    return '请求失败：$error';
  }

  @override
  String get errorRequestFailed => '请求失败';

  @override
  String get errorConnectionTimeout => '连接超时，请检查网络';

  @override
  String get errorServerTimeout => '服务器响应超时';

  @override
  String get errorNetworkUnavailable => '网络连接失败，请检查网络';

  @override
  String get errorRetryLater => '请求失败，请稍后重试';

  @override
  String get notificationChannelName => '聊天消息';

  @override
  String get notificationChannelDesc => '收到新聊天消息时通知';

  @override
  String get loginBrand => 'IKUN';

  @override
  String get loginSubtitle => '黑子和陈老表不能用';

  @override
  String get loginUsernameLabel => '坤名';

  @override
  String get loginUsernameHint => '请输入坤名ID，要English';

  @override
  String get loginSubmit => '登 录';

  @override
  String get loginNoAccount => '还没有账号？';

  @override
  String get loginGoRegister => '立即注册';

  @override
  String get loginFailed => '登录失败';

  @override
  String loginFailedDetail(String error) {
    return '登录失败: $error';
  }

  @override
  String get loginUsernameRequired => '请输入坤名';

  @override
  String get loginUsernameTooShort => '用户名至少 2 个字符';

  @override
  String get registerSuccessToast => '注册成功，请登录';

  @override
  String get registerTitle => '注册账号';

  @override
  String get registerCreateTitle => '创建新账号';

  @override
  String get registerUsernameHint => '2-32 个字符';

  @override
  String get registerPasswordHint => '至少 6 位';

  @override
  String get registerConfirmLabel => '确认密码';

  @override
  String get registerSubmit => '注 册';

  @override
  String get registerHasAccount => '已有账号？';

  @override
  String get registerBackToLogin => '返回登录';

  @override
  String get registerFailed => '注册失败';

  @override
  String registerFailedDetail(String error) {
    return '注册失败: $error';
  }

  @override
  String get registerUsernameTooShort => '用户名至少 2 个字符';

  @override
  String get registerUsernameTooLong => '用户名最多 32 个字符';

  @override
  String get registerPasswordTooShort => '密码至少 6 位';

  @override
  String get registerPasswordMismatch => '两次密码输入不一致';

  @override
  String get chatTitle => '聊天室';

  @override
  String get chatInputHint => '输入消息...';

  @override
  String get chatLoadError => '无法连接到服务器，请检查网络';

  @override
  String get chatImagePlaceholder => '[图片]';

  @override
  String get chatUnknownUser => '未知用户';

  @override
  String get chatImageSendFailed => '图片发送失败，请重试';

  @override
  String get chatSendFailed => '发送失败，请重试';

  @override
  String get chatConnectionConnected => '连接正常';

  @override
  String get chatConnectionDisconnected => '连接已断开';

  @override
  String get chatQuickHello => '你好';

  @override
  String get chatQuickEmoji => '哈哈';

  @override
  String get chatQuickThanks => '谢谢';

  @override
  String get chatAiSummaryTitle => '消息速览';

  @override
  String get chatSessionsTitle => '会话列表';

  @override
  String get chatInsightUnavailable => '该功能暂不可用，请稍后再试';

  @override
  String chatAiSummaryFailed(String error) {
    return 'AI 摘要加载失败: $error';
  }

  @override
  String get chatFilterAll => '全部';

  @override
  String get chatFilterUnread => '未读';

  @override
  String get chatFilterGroup => '群聊';

  @override
  String get chatNoSessions => '暂无会话';

  @override
  String get chatSearchHint => '搜索好友、群聊或兴趣话题';

  @override
  String get chatSearchNoResults => '没有匹配的会话';

  @override
  String chatSessionsFailed(String error) {
    return '会话列表加载失败: $error';
  }

  @override
  String get gameTitle => '打地鼠';

  @override
  String get gameOverTitle => '游戏结束！';

  @override
  String gameScoreCurrent(int score) {
    return '本次得分：$score';
  }

  @override
  String gameScoreBest(int score) {
    return '历史最高：$score';
  }

  @override
  String gameBestScore(int score) {
    return '最高分: $score';
  }

  @override
  String get gameSubmitScore => '提交分数';

  @override
  String get gameViewLeaderboard => '查看排行榜';

  @override
  String get gamePlayAgain => '再来一局';

  @override
  String get gameStart => '开始游戏';

  @override
  String gameScorePopup(int score) {
    return '+$score';
  }

  @override
  String gameCombo(int count) {
    return 'Combo x$count';
  }

  @override
  String get gameSubmitSuccess => '分数提交成功！';

  @override
  String get gameSubmitFailed => '提交分数失败';

  @override
  String gameSubmitFailedDetail(String error) {
    return '提交失败: $error';
  }

  @override
  String gameHeaderScore(int score) {
    return '分数: $score';
  }

  @override
  String gameHeaderTime(int seconds) {
    return '时间: ${seconds}s';
  }

  @override
  String get leaderboardTitle => '排行榜';

  @override
  String leaderboardMyRank(String rank, String score) {
    return '我的排名：第$rank名  分数 $score';
  }

  @override
  String get leaderboardLoadFailed => '获取排行榜失败';

  @override
  String get myRankLoadFailed => '获取排名失败';

  @override
  String get profileTitle => '我的';

  @override
  String get profileEditNicknameTitle => '修改昵称';

  @override
  String get profileNicknameHint => '2-20 个字符';

  @override
  String get profileNicknameLengthError => '昵称长度需在 2-20 个字符之间';

  @override
  String get profilePickFromGallery => '从相册选择';

  @override
  String get profileTakePhoto => '拍照';

  @override
  String get profileRemoveAvatar => '移除头像';

  @override
  String get profileLogoutTitle => '退出登录';

  @override
  String get profileLogoutConfirm => '确定要退出登录吗？';

  @override
  String get profileLogoutConfirmButton => '确定退出';

  @override
  String get profileLogout => '退出登录';

  @override
  String get profileLoggingOut => '退出中...';

  @override
  String get profileAvatarHint => '点击修改头像，长按旋转';

  @override
  String get profileNicknameLabel => '昵称';

  @override
  String get profileUsernameLabel => '账号';

  @override
  String get profileLoadError => '加载失败，下拉刷新重试';

  @override
  String get profileNicknameUpdated => '昵称修改成功';

  @override
  String get profileAvatarUpdated => '头像修改成功';

  @override
  String profileUpdateFailedDetail(String error) {
    return '修改失败: $error';
  }

  @override
  String profileUploadFailedDetail(String error) {
    return '上传失败: $error';
  }

  @override
  String get profileLoadFailed => '获取用户信息失败';

  @override
  String get profileNicknameUpdateFailed => '修改昵称失败';

  @override
  String get profileAvatarUpdateFailed => '修改头像失败';

  @override
  String get profileAvatarUploadFailed => '上传头像失败';

  @override
  String get profileAchievementTitle => '我的成就';

  @override
  String profileLevel(int level) {
    return '等级 $level';
  }

  @override
  String profileBestScore(int score) {
    return '最高分 $score';
  }

  @override
  String profileRank(int rank) {
    return '排名 $rank';
  }

  @override
  String profileNotifications(int count) {
    return '通知 $count';
  }

  @override
  String get profileEditShort => '编辑';

  @override
  String get profileUserId => 'ID: 10086';

  @override
  String get profileSignature => '保持热爱，奔赴山海';

  @override
  String get profileFollowers => '关注';

  @override
  String get profileFans => '粉丝';

  @override
  String get profileLikes => '获赞';

  @override
  String get profileWorks => '我的作品';

  @override
  String get profileFavorites => '我的收藏';

  @override
  String get profileHistory => '观看历史';

  @override
  String get profileMessages => '消息中心';

  @override
  String get profileSettings => '设置';

  @override
  String get profileEditTitle => '编辑资料';

  @override
  String profileEditUserId(String id) {
    return 'ID: $id';
  }

  @override
  String get profileEditSave => '保存';

  @override
  String get profileEditAvatar => '编辑头像';

  @override
  String get profileEditGender => '性别';

  @override
  String get profileEditGenderMale => '男';

  @override
  String get profileEditGenderFemale => '女';

  @override
  String get profileEditBirthday => '生日';

  @override
  String get profileEditBirthdayValue => '2000-01-01';

  @override
  String get profileEditRegion => '地区';

  @override
  String get profileEditRegionValue => '北京';

  @override
  String get profileEditSignatureLabel => '个性签名';

  @override
  String get profileEditSignatureValue => '热爱游戏与美食的日常';

  @override
  String get profileEditTags => '我的标签';

  @override
  String get profileEditTagGame => '游戏';

  @override
  String get profileEditTagFood => '美食';

  @override
  String get profileEditTagMusic => '音乐';

  @override
  String get profileEditCompleteness => '资料完善度';

  @override
  String get profileEditSaved => '资料已保存';

  @override
  String get profileEditSaveFailed => '保存失败，请稍后重试';

  @override
  String get settingsTheme => '主题模式';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get tabChat => '聊天';

  @override
  String get tabGame => '游戏';

  @override
  String get tabWelfare => '福利';

  @override
  String get tabProfile => '我的';

  @override
  String get tabVideo => '视频';

  @override
  String get videoSearchHint => '搜索视频';

  @override
  String get videoCategoryRecommend => '推荐';

  @override
  String get videoCategoryHot => '热门';

  @override
  String get videoCategoryGame => '游戏';

  @override
  String get videoCategoryLife => '生活';

  @override
  String videoCategoryLabel(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'recommend': '推荐',
      'hot': '热门',
      'game': '游戏',
      'life': '生活',
      'other': '其他',
    });
    return '$_temp0';
  }

  @override
  String get videoPlayableStatus => '可播放';

  @override
  String videoPublishedAt(String date) {
    return '发布于 $date';
  }

  @override
  String videoPlayCount(String count) {
    return '$count播放';
  }

  @override
  String videoDanmakuCount(String count) {
    return '$count弹幕';
  }

  @override
  String get videoLoadFailed => '视频列表加载失败';

  @override
  String get videoPlayerLoadFailed => '视频播放失败，请稍后重试';

  @override
  String get videoRetry => '重试';

  @override
  String get videoPlayerTitle => '视频播放';

  @override
  String get videoPlay => '播放';

  @override
  String get videoPause => '暂停';

  @override
  String get videoFullscreen => '全屏';

  @override
  String get videoExitFullscreen => '退出全屏';

  @override
  String videoStatsLine(String play, String danmaku, String like) {
    return '播放 $play  弹幕 $danmaku  点赞 $like';
  }

  @override
  String get videoActionShare => '分享';

  @override
  String get videoRelatedTitle => '相关推荐';

  @override
  String get videoHdTag => '高清';

  @override
  String get welfarePrizeListHint => '有机会刮出以下奖品';

  @override
  String get welfareDailyChanceHint => '每日1次抽奖机会，详见活动规则';

  @override
  String get welfareActivityPeriod => '本次活动时间：2026年7月1日-2026年12月31日';

  @override
  String get welfareShare => '分享给好友';

  @override
  String get welfareCompletedTitle => '今日份快乐已送达';

  @override
  String get welfareMoreChances => '获得更多抽奖机会';

  @override
  String welfareCongrats(String name) {
    return '恭喜！$name';
  }

  @override
  String get welfareWatermark => 'ONVO';

  @override
  String get welfareScratchArea => '刮奖区';

  @override
  String get welfareTasksTitle => '做任务领福利';

  @override
  String get welfareHistoryTasks => '历史任务';

  @override
  String get welfareTaskShareL60 => '分享L60交付12万台海报';

  @override
  String get welfareTaskShareNov => '分享11月交付量海报';

  @override
  String get welfareRecordsTitle => '抽奖记录';

  @override
  String get welfareLogoPrefix => '每日';

  @override
  String get welfareLogoAccent => '乐';

  @override
  String get welfareLogoSuffix => '到';

  @override
  String get welfareTaskPointsHint => '得积分，规则详情 ›';

  @override
  String get welfareTaskDeadline => '需2026/12/04 00:00前完成';

  @override
  String get welfareClaimTask => '领取任务';

  @override
  String get welfareTaskClaimed => '任务已领取，积分稍后到账';

  @override
  String get welfareTaskClaimedShort => '已领取';

  @override
  String welfareTaskClaimFailedDetail(String error) {
    return '任务领取失败：$error';
  }

  @override
  String get welfareStreakCompleted => '已连续抽奖7天，额外抽奖机会已解锁！';

  @override
  String get welfareCoinCaption => 'Blue Sky Coming';

  @override
  String get welfarePrizeWonTitle => '恭喜你获得';

  @override
  String get welfarePointsHint => '积分可在惊喜商城兑换各类精品';

  @override
  String get welfareViewPrizes => '查看奖品';

  @override
  String welfareStreakHint(int days) {
    return '再连续抽奖 $days 天，得1次额外抽奖机会！';
  }

  @override
  String get welfareShareJoy => '分享喜悦';

  @override
  String get welfareSubsidyLabel => '加电补贴';

  @override
  String welfarePrizeAmount(String amount) {
    return '¥$amount';
  }

  @override
  String get welfareNoRecords => '暂无记录，快去刮一张吧';

  @override
  String get welfareTodayUsed => '今日机会已用完';

  @override
  String get welfareTodayAvailable => '今日可刮：1张普通通卡';

  @override
  String get welfarePageTitle => '每日签到';

  @override
  String get welfareHeroTag => '每日乐到';

  @override
  String welfareHeroTitleLine1(int days) {
    return '再连续抽奖 $days 天';
  }

  @override
  String get welfareHeroTitleLine2 => '得 1 次额外抽奖机会！';

  @override
  String get welfareHeroTodayUsed => '今日机会已用完，明天再来';

  @override
  String get welfareScratchHint => '手指涂抹刮开涂层，揭晓今日好礼';

  @override
  String get welfareSubsidyGlyph => '补';

  @override
  String get welfareTaskSubtitle => '每日任务 · 得积分';

  @override
  String get welfareTaskGo => '去完成';

  @override
  String get welfarePosterTag => '登录专属福利';

  @override
  String get welfarePosterCalendarGlyph => '签';

  @override
  String get welfarePosterCoinAmount => '+10';

  @override
  String get welfarePosterSubtitle => '连续签到 7 天，最高领 30 金币';

  @override
  String get welfarePosterEntryHint => '点击前往每日签到页，好礼等你解锁';

  @override
  String get welfarePosterEntryAction => '去签到 ›';

  @override
  String get welfareResetSuccess => '已重置今日刮卡与签到数据';

  @override
  String welfareResetFailedDetail(String error) {
    return '重置失败: $error';
  }

  @override
  String welfareSaveRecordFailedDetail(String error) {
    return '保存记录失败: $error';
  }

  @override
  String welfarePrizeSubsidy(String amount) {
    return '$amount 元加电补贴';
  }

  @override
  String welfarePrizePoints(String points) {
    return '$points幸运好礼积分';
  }

  @override
  String get welfarePrizeTryAgain => '谢谢参与，明天再来';

  @override
  String get profileMediaWork1Title => '周末vlog海边日落';

  @override
  String get profileMediaWork2Title => '三步搞定穿搭配色';

  @override
  String get profileMediaWork3Title => '深夜电台第三期';

  @override
  String get profileMediaWork4Title => '城市漫步4K';

  @override
  String get profileMediaFavorite1Title => '一个人也要好好吃饭';

  @override
  String get profileMediaFavorite2Title => '2026秋冬穿搭指南';

  @override
  String get profileMediaFavorite3Title => '效率提升的5个习惯';

  @override
  String get profileMediaFavorite4Title => '城市夜景延时摄影';

  @override
  String profileMediaAuthor(String author) {
    return '作者：$author';
  }

  @override
  String profileMediaStats(String play, String like) {
    return '播放 $play · 点赞 $like';
  }

  @override
  String get profileMediaTagPublic => '公开';

  @override
  String get profileMediaTagDraft => '草稿';

  @override
  String get profileMediaToday => '今天';

  @override
  String get profileMediaYesterday => '昨天';

  @override
  String profileMediaProgress(int percent) {
    return '进度 $percent%';
  }

  @override
  String get profileMediaSearchWorks => '搜索我的作品';

  @override
  String get profileMediaSearchFavorites => '搜索收藏内容';

  @override
  String get profileMediaSearchHistory => '搜索观看记录';

  @override
  String get profileMediaFilterAll => '全部';

  @override
  String get profileMediaFilterPublished => '已发布';

  @override
  String get profileMediaFilterDraft => '草稿';

  @override
  String get profileMediaFilterVideo => '视频';

  @override
  String get profileMediaFilterImage => '图文';

  @override
  String get profileMediaPublish => '发布';

  @override
  String get profileMediaEdit => '编辑';

  @override
  String get profileMediaClear => '清空';

  @override
  String get profileMediaEmpty => '暂无内容';

  @override
  String get profileNotificationsAll => '全部';

  @override
  String get profileNotificationsUnread => '未读';

  @override
  String get profileNotificationsMarkAllRead => '全部已读';

  @override
  String profileNotificationsHint(int count) {
    return '你有 $count 条未读消息';
  }

  @override
  String get profileNotificationSystemTitle => '系统通知';

  @override
  String get profileNotificationSystemBody => '你的作品《周末vlog》已通过审核';

  @override
  String get profileNotificationInteractionTitle => '互动提醒';

  @override
  String get profileNotificationInteractionBody => '用户小明赞了你的作品';

  @override
  String get profileNotificationMemberTitle => '会员权益';

  @override
  String get profileNotificationMemberBody => '你的会员权益已升级';

  @override
  String get profileNotificationActivityTitle => '活动提醒';

  @override
  String get profileNotificationActivityBody => '创作挑战赛开始报名啦';

  @override
  String get profileNotificationTimeJustNow => '刚刚';

  @override
  String profileNotificationTimeMinutes(int count) {
    return '$count分钟前';
  }

  @override
  String get profileNotificationTimeYesterday => '昨天';

  @override
  String get profileNotificationTimeMonday => '周一';

  @override
  String get profileNotificationsEmpty => '暂无消息';

  @override
  String get settingsAccount => '账号';

  @override
  String get settingsAccountName => 'ikun 用户';

  @override
  String settingsAccountId(String id) {
    return 'ID:$id';
  }

  @override
  String get settingsPreferences => '偏好设置';

  @override
  String get settingsDarkMode => '深色模式';

  @override
  String get settingsDarkModeOff => '关闭';

  @override
  String get settingsDarkModeOn => '开启';

  @override
  String get settingsNotifications => '消息通知';

  @override
  String get settingsNotificationsOn => '已开启';

  @override
  String get settingsNotificationsOff => '已关闭';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageValue => '简体中文';

  @override
  String get settingsAccountSecurity => '账号与安全';

  @override
  String get settingsAccountBinding => '账号绑定';

  @override
  String get settingsAccountBindingValue => '手机号 / 邮箱';

  @override
  String get settingsPrivacy => '隐私设置';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsHelp => '帮助中心';

  @override
  String get settingsAboutUs => '关于我们';

  @override
  String get settingsVersion => '版本 1.0';

  @override
  String get settingsLogout => '退出登录';

  @override
  String get settingsComingSoon => '功能即将开放';

  @override
  String get gameCenterTitle => '游戏中心';

  @override
  String get gameCenterSubtitle => '选一个模式，开始挑战';

  @override
  String get gameModeMathTitle => '算术对决';

  @override
  String get gameModeMathDesc => '手画 > < 比大小，10 题抢速度';

  @override
  String get gameModeMathBadge => 'NEW';

  @override
  String get gameModeWhackTitle => '快乐打地鼠';

  @override
  String get gameModeWhackDesc => '60 秒限时，连击加倍冲高分';

  @override
  String get gameModeAiRace => '智能对手竞速';

  @override
  String get gameModeAsyncPk => '榜单异步 PK';

  @override
  String get gameStartDuel => '开始对决';

  @override
  String get gameStartWhack => '开始游戏';

  @override
  String get gameLeaderboardEntry => '算术对决排行榜';

  @override
  String gameLeaderboardEntrySub(String time) {
    return '最快 $time · 去看看谁能挑战';
  }

  @override
  String get gameStatToday => '今日场次';

  @override
  String get gameStatStreak => '最高连胜';

  @override
  String get gameStatRank => '排名';

  @override
  String get mathLeftFormula => '左侧算式';

  @override
  String get mathRightFormula => '右侧算式';

  @override
  String get mathDrawPrompt => '在下方手画符号判断大小';

  @override
  String get mathDrawHint => '手画  >   <  二选一';

  @override
  String mathRecognized(String symbol) {
    return '识别: $symbol';
  }

  @override
  String mathQuestionProgress(int current, int total) {
    return '第 $current / $total 题';
  }

  @override
  String mathCorrectProgress(int count, int total) {
    return '答对 $count / $total';
  }

  @override
  String get mathTimeLimit => '本题限时';

  @override
  String get mathSecondsUnit => '秒';

  @override
  String get mathMe => '我';

  @override
  String get mathAiOpponent => '智能对手';

  @override
  String get mathCorrectBanner => '答对了！';

  @override
  String get mathTimeoutBanner => '超时，换一题';

  @override
  String get mathWrongBanner => '画错了，换一题';

  @override
  String mathFeedbackDetail(String symbol, String seconds) {
    return '识别为 $symbol · 用时 ${seconds}s';
  }

  @override
  String get mathFeedbackTimeout => '本题超时 · 自动换一题';

  @override
  String mathFeedbackWrong(String expected) {
    return '$expected 才是正确答案 · 自动换一题';
  }

  @override
  String get mathNextQuestion => '即将进入下一题…';

  @override
  String get mathRuleTitle => '手画识别规则';

  @override
  String get mathRuleWrong => '· 画错或超时：本题不计入，自动换一题';

  @override
  String get mathRuleNoButton => '· 纯手画判定，无按钮辅助';

  @override
  String get mathRuleBank => '· 题库 100 题随机抽题，不重复';

  @override
  String get mathWinTitle => '你赢了！';

  @override
  String get mathLoseTitle => '再接再厉！';

  @override
  String mathWinSubAi(String seconds) {
    return '比智能对手快 ${seconds}s';
  }

  @override
  String mathLoseSubAi(String seconds) {
    return '智能对手快了 ${seconds}s';
  }

  @override
  String mathWinSubAsync(String seconds) {
    return '比 ${seconds}s 更快完成';
  }

  @override
  String mathLoseSubAsync(String seconds) {
    return '比目标慢 ${seconds}s';
  }

  @override
  String get mathCompareTitle => '完成用时对比';

  @override
  String mathTimeSeconds(String seconds) {
    return '${seconds}s';
  }

  @override
  String mathAccuracy(int count, int rate) {
    return '答对 $count 题 · 正确率 $rate%';
  }

  @override
  String get mathScoreConvert => '折算榜单成绩';

  @override
  String mathScorePoints(int score) {
    return '$score 分';
  }

  @override
  String get mathCanChallenge => '已可挑战榜单';

  @override
  String get mathViewLeaderboard => '查看排行榜 / 挑战 TA';

  @override
  String get mathLeaderboardTitle => '算术对决榜';

  @override
  String get mathLeaderboardSub => '选择一位玩家发起异步 PK，比谁更快';

  @override
  String get mathFastestRank => '最快用时排行';

  @override
  String get mathChallenge => '挑战 TA';

  @override
  String get mathStartMyChallenge => '开始我的挑战';

  @override
  String get mathPkHeader => '发起异步 PK';

  @override
  String mathPkGoal(String seconds) {
    return '击败 $seconds 即可反超';
  }

  @override
  String get mathPkGoalSub => '同一套 10 题，用时更短者获胜';

  @override
  String get mathRulesTitle => '玩法规则';

  @override
  String get mathRule1 => '1. 每题随机出左右两个四则混合算式';

  @override
  String get mathRule2 => '2. 手画 > < 判断两边大小';

  @override
  String get mathRule3 => '3. 每题限时 10 秒，答对 10 题完成';

  @override
  String get mathRule4 => '4. 题库 100 题随机抽题，用时越短越强';

  @override
  String get mathRule5 => '5. 成绩折算分数，计入总排行榜';

  @override
  String get mathAiModeNote => '也可选「智能对手竞速」实时对战';

  @override
  String get mathAiModeNoteSub => '两个模式成绩均计入同一榜单';

  @override
  String get mathStartChallenge => '开始挑战';

  @override
  String mathMyTime(String seconds) {
    return '最快用时 $seconds';
  }

  @override
  String get mathIncompleteAi => '智能对手先完成了 10 题，下次加油';

  @override
  String get mathIncompleteTarget => '未能在目标用时内答对 10 题';

  @override
  String get authBrandMark => 'IK';

  @override
  String chatHomeGreeting(String name) {
    return '嗨，$name';
  }

  @override
  String get chatHomeSubtitle => '今天想和谁聊聊？';

  @override
  String get chatFeaturedGroupsTitle => '发现同好圈子';

  @override
  String get chatRecentChatsTitle => '最近会话';

  @override
  String get gameHeroTag => '热门玩法';

  @override
  String get gameFilterAll => '全部';

  @override
  String get gameFilterDuel => '竞技对战';

  @override
  String get gameFilterCasual => '休闲益智';

  @override
  String get gamePopularModesTitle => '人气玩法';

  @override
  String get gameRankShortAction => '去冲榜';

  @override
  String get videoFeaturedTag => '精选 · 音乐现场';

  @override
  String get videoGuessYouLike => '猜你喜欢';

  @override
  String get profileCheckInTitle => '签到领金币，连签赢好礼';

  @override
  String get profileCheckInSubtitle => '今日签到 +10 金币 · 连续签到赢好礼';

  @override
  String get profileCheckInAction => '去签到';

  @override
  String get chatDirectTag => '好友';

  @override
  String get chatViewAllAction => '全部';

  @override
  String get chatStoryMyStatus => '我的状态';

  @override
  String get chatInterestTribe => '兴趣部落';

  @override
  String chatHotChattingLabel(String count) {
    return '$count 人热聊中';
  }

  @override
  String get chatFeaturedDemoTitle => '音乐节现场 · 摇滚与浪漫';

  @override
  String get chatFeaturedDemoSubtitle => '今晚 20:00 线上听歌房 · 126 人在线';

  @override
  String get chatHotNowTitle => '正在热聊';

  @override
  String get chatSwitchBatchAction => '换一批';

  @override
  String get gameSeasonStatusTag => 'S8 赛季进行中';

  @override
  String get gameWeeklyTopTag => '本周热度 TOP 1';

  @override
  String get gameHeroShowcaseTitle => '霓虹街机：极限对决';

  @override
  String get gameHeroShowcaseSub => '万人同服竞技 · 好友组队开黑';

  @override
  String get gameBenefitDailyText => '每日首胜送金币';

  @override
  String get gameBoostStatusText => '加速已开启';

  @override
  String get gameClaimBenefitAction => '领福利';

  @override
  String get gameHotGamesTitle => '热门游戏';

  @override
  String get gameRankShortLink => '排行榜';

  @override
  String get gameTagHot => '热门';

  @override
  String get gameTagNew => '新品';

  @override
  String get gameFilterRole => '角色扮演';

  @override
  String get gameMoreAction => '更多';

  @override
  String get gameMiniWhackTitle => '疯狂打地鼠';

  @override
  String get gameMiniWhackSub => '最高赢 50 金币';

  @override
  String get gameMiniMathTitle => '算术大对决';

  @override
  String get gameMiniMathSub => '好友实时 PK';

  @override
  String get gameSeasonRankTitle => '巅峰赛季 · 冲击荣耀榜';

  @override
  String profileLevelBadge(String level) {
    return 'Lv.$level 闪耀';
  }

  @override
  String get profileDailyBenefitTag => '每日福利';

  @override
  String get profileWalletLabel => '我的钱包';

  @override
  String get profileMedalWallLabel => '勋章墙';

  @override
  String get profileCreatorLabel => '创作中心';

  @override
  String get profileGameStatsLabel => '游戏战绩';

  @override
  String profileLitBadges(String count) {
    return '已点亮 $count 枚成就徽章';
  }

  @override
  String get profileBadgeUnlockSub => '集齐徽章解锁专属装扮';

  @override
  String videoPlaysSuffix(String count) {
    return '· $count 次播放';
  }

  @override
  String get videoWaterfallLabel => '瀑布流';

  @override
  String get chatMiniTagEsports => '电竞开黑';

  @override
  String get chatMiniTagWeekend => '周末生活';

  @override
  String get chatMiniTagTravel => '周边出行';

  @override
  String get chatMiniTitleEsports => '峡谷开黑小分队';

  @override
  String get chatMiniSubEsports => '32 人组队中';

  @override
  String get chatMiniTitleCoffee => '咖啡探店搭子群';

  @override
  String get chatMiniSubCoffee => '86 条新消息';

  @override
  String get chatMiniTitleTravel => '周边徒步小分队';

  @override
  String get chatMiniSubTravel => '56 人想找搭子';

  @override
  String get gameMiniRoleTitle => '星际远征';

  @override
  String get gameMiniRoleSub => '组队副本挑战';

  @override
  String get chatStoryDemoName1 => '小夏 · 在线';

  @override
  String get chatStoryDemoName2 => '阿杰';

  @override
  String get chatStoryDemoName3 => 'Leo';

  @override
  String get chatStoryDemoName4 => 'Momo';

  @override
  String get gameSearchHint => '搜索玩法';

  @override
  String get chatSayHiFallback => '打个招呼，开启新对话吧';
}
