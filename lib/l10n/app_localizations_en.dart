// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ikun';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'OK';

  @override
  String get commonClose => 'Close';

  @override
  String get commonNoData => 'No data';

  @override
  String get commonPasswordLabel => 'Password';

  @override
  String get commonPasswordHint => 'Enter your password';

  @override
  String get commonUsernameLabel => 'Username';

  @override
  String get commonConfirmPasswordHint => 'Re-enter your password';

  @override
  String get commonPasswordRequired => 'Password is required';

  @override
  String get commonUsernameRequired => 'Username is required';

  @override
  String get commonConfirmPasswordRequired => 'Please confirm your password';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String errorRequestFailedDetail(String error) {
    return 'Request failed: $error';
  }

  @override
  String get errorRequestFailed => 'Request failed';

  @override
  String get errorConnectionTimeout =>
      'Connection timed out. Check your network.';

  @override
  String get errorServerTimeout => 'The server took too long to respond';

  @override
  String get errorNetworkUnavailable =>
      'Network unavailable. Check your connection.';

  @override
  String get errorRetryLater => 'Request failed. Please try again later.';

  @override
  String get notificationChannelName => 'Chat messages';

  @override
  String get notificationChannelDesc => 'Notifications for new chat messages';

  @override
  String get loginBrand => 'IKUN';

  @override
  String get loginSubtitle => 'For true IKUN fans only';

  @override
  String get loginUsernameLabel => 'Username';

  @override
  String get loginUsernameHint => 'Enter your username (English only)';

  @override
  String get loginSubmit => 'SIGN IN';

  @override
  String get loginNoAccount => 'No account yet?';

  @override
  String get loginGoRegister => 'Sign up';

  @override
  String get loginFailed => 'Sign-in failed';

  @override
  String loginFailedDetail(String error) {
    return 'Sign-in failed: $error';
  }

  @override
  String get loginUsernameRequired => 'Enter your username';

  @override
  String get loginUsernameTooShort => 'Username must be at least 2 characters';

  @override
  String get registerSuccessToast => 'Registered successfully. Please sign in.';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerCreateTitle => 'Create a new account';

  @override
  String get registerUsernameHint => '2-32 characters';

  @override
  String get registerPasswordHint => 'At least 6 characters';

  @override
  String get registerConfirmLabel => 'Confirm password';

  @override
  String get registerSubmit => 'SIGN UP';

  @override
  String get registerHasAccount => 'Already have an account?';

  @override
  String get registerBackToLogin => 'Back to sign in';

  @override
  String get registerFailed => 'Registration failed';

  @override
  String registerFailedDetail(String error) {
    return 'Registration failed: $error';
  }

  @override
  String get registerUsernameTooShort =>
      'Username must be at least 2 characters';

  @override
  String get registerUsernameTooLong =>
      'Username must be at most 32 characters';

  @override
  String get registerPasswordTooShort =>
      'Password must be at least 6 characters';

  @override
  String get registerPasswordMismatch => 'Passwords do not match';

  @override
  String get chatTitle => 'Chat room';

  @override
  String get chatInputHint => 'Type a message...';

  @override
  String get chatLoadError =>
      'Cannot connect to the server. Check your network.';

  @override
  String get chatImagePlaceholder => '[Image]';

  @override
  String get chatUnknownUser => 'Unknown user';

  @override
  String get chatImageSendFailed => 'Failed to send image. Please try again.';

  @override
  String get chatSendFailed => 'Failed to send. Please try again.';

  @override
  String get chatConnectionConnected => 'Connected';

  @override
  String get chatConnectionDisconnected => 'Disconnected';

  @override
  String get chatQuickHello => 'Hi';

  @override
  String get chatQuickEmoji => 'Haha';

  @override
  String get chatQuickThanks => 'Thanks';

  @override
  String get chatAiSummaryTitle => 'Quick Summary';

  @override
  String get chatSessionsTitle => 'Sessions';

  @override
  String get chatInsightUnavailable =>
      'Temporarily unavailable. Please try again later.';

  @override
  String chatAiSummaryFailed(String error) {
    return 'Failed to load summary: $error';
  }

  @override
  String get chatFilterAll => 'All';

  @override
  String get chatFilterUnread => 'Unread';

  @override
  String get chatFilterGroup => 'Groups';

  @override
  String get chatNoSessions => 'No chats yet';

  @override
  String get chatSearchHint => 'Search friends, groups or topics';

  @override
  String get chatSearchNoResults => 'No matching chats';

  @override
  String chatSessionsFailed(String error) {
    return 'Failed to load sessions: $error';
  }

  @override
  String get gameTitle => 'Whack-a-Mole';

  @override
  String get gameOverTitle => 'Game over!';

  @override
  String gameScoreCurrent(int score) {
    return 'Score: $score';
  }

  @override
  String gameScoreBest(int score) {
    return 'Best: $score';
  }

  @override
  String gameBestScore(int score) {
    return 'Best score: $score';
  }

  @override
  String get gameSubmitScore => 'Submit score';

  @override
  String get gameViewLeaderboard => 'Leaderboard';

  @override
  String get gamePlayAgain => 'Play again';

  @override
  String get gameStart => 'Start game';

  @override
  String gameScorePopup(int score) {
    return '+$score';
  }

  @override
  String gameCombo(int count) {
    return 'Combo x$count';
  }

  @override
  String get gameSubmitSuccess => 'Score submitted!';

  @override
  String get gameSubmitFailed => 'Failed to submit score';

  @override
  String gameSubmitFailedDetail(String error) {
    return 'Submit failed: $error';
  }

  @override
  String gameHeaderScore(int score) {
    return 'Score: $score';
  }

  @override
  String gameHeaderTime(int seconds) {
    return 'Time: ${seconds}s';
  }

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String leaderboardMyRank(String rank, String score) {
    return 'My rank: #$rank   Score $score';
  }

  @override
  String get leaderboardLoadFailed => 'Failed to load leaderboard';

  @override
  String get myRankLoadFailed => 'Failed to load my rank';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEditNicknameTitle => 'Edit nickname';

  @override
  String get profileNicknameHint => '2-20 characters';

  @override
  String get profileNicknameLengthError => 'Nickname must be 2-20 characters';

  @override
  String get profilePickFromGallery => 'Choose from gallery';

  @override
  String get profileTakePhoto => 'Take photo';

  @override
  String get profileRemoveAvatar => 'Remove avatar';

  @override
  String get profileLogoutTitle => 'Sign out';

  @override
  String get profileLogoutConfirm => 'Are you sure you want to sign out?';

  @override
  String get profileLogoutConfirmButton => 'Sign out';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileLoggingOut => 'Signing out...';

  @override
  String get profileAvatarHint => 'Tap to change avatar, long press to rotate';

  @override
  String get profileNicknameLabel => 'Nickname';

  @override
  String get profileUsernameLabel => 'Account';

  @override
  String get profileLoadError => 'Load failed. Pull down to retry.';

  @override
  String get profileNicknameUpdated => 'Nickname updated';

  @override
  String get profileAvatarUpdated => 'Avatar updated';

  @override
  String profileUpdateFailedDetail(String error) {
    return 'Update failed: $error';
  }

  @override
  String profileUploadFailedDetail(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get profileLoadFailed => 'Failed to load profile';

  @override
  String get profileNicknameUpdateFailed => 'Failed to update nickname';

  @override
  String get profileAvatarUpdateFailed => 'Failed to update avatar';

  @override
  String get profileAvatarUploadFailed => 'Failed to upload avatar';

  @override
  String get profileAchievementTitle => 'Achievements';

  @override
  String profileLevel(int level) {
    return 'Level $level';
  }

  @override
  String profileBestScore(int score) {
    return 'Best score $score';
  }

  @override
  String profileRank(int rank) {
    return 'Rank $rank';
  }

  @override
  String profileNotifications(int count) {
    return 'Notifications $count';
  }

  @override
  String get profileEditShort => 'Edit';

  @override
  String get profileUserId => 'ID: 10086';

  @override
  String get profileSignature => 'Keep loving, keep exploring';

  @override
  String get profileFollowers => 'Following';

  @override
  String get profileFans => 'Fans';

  @override
  String get profileLikes => 'Likes';

  @override
  String get profileWorks => 'My works';

  @override
  String get profileFavorites => 'Favorites';

  @override
  String get profileHistory => 'Watch history';

  @override
  String get profileMessages => 'Messages';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String profileEditUserId(String id) {
    return 'ID: $id';
  }

  @override
  String get profileEditSave => 'Save';

  @override
  String get profileEditAvatar => 'Edit avatar';

  @override
  String get profileEditGender => 'Gender';

  @override
  String get profileEditGenderMale => 'Male';

  @override
  String get profileEditGenderFemale => 'Female';

  @override
  String get profileEditBirthday => 'Birthday';

  @override
  String get profileEditBirthdayValue => '2000-01-01';

  @override
  String get profileEditRegion => 'Region';

  @override
  String get profileEditRegionValue => 'Beijing';

  @override
  String get profileEditSignatureLabel => 'Bio';

  @override
  String get profileEditSignatureValue => 'Loves games and good food';

  @override
  String get profileEditTags => 'My tags';

  @override
  String get profileEditTagGame => 'Games';

  @override
  String get profileEditTagFood => 'Food';

  @override
  String get profileEditTagMusic => 'Music';

  @override
  String get profileEditCompleteness => 'Profile completeness';

  @override
  String get profileEditSaved => 'Profile saved';

  @override
  String get profileEditSaveFailed => 'Failed to save. Please try again.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get tabChat => 'Chat';

  @override
  String get tabGame => 'Game';

  @override
  String get tabWelfare => 'Rewards';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabVideo => 'Video';

  @override
  String get videoSearchHint => 'Search videos';

  @override
  String get videoCategoryRecommend => 'For You';

  @override
  String get videoCategoryHot => 'Trending';

  @override
  String get videoCategoryGame => 'Gaming';

  @override
  String get videoCategoryLife => 'Life';

  @override
  String videoCategoryLabel(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'recommend': 'For You',
      'hot': 'Trending',
      'game': 'Gaming',
      'life': 'Life',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get videoPlayableStatus => 'Available to play';

  @override
  String videoPublishedAt(String date) {
    return 'Published $date';
  }

  @override
  String videoPlayCount(String count) {
    return '$count plays';
  }

  @override
  String videoDanmakuCount(String count) {
    return '$count danmaku';
  }

  @override
  String get videoLoadFailed => 'Failed to load videos';

  @override
  String get videoPlayerLoadFailed =>
      'Failed to play the video. Please try again later.';

  @override
  String get videoRetry => 'Retry';

  @override
  String get videoPlayerTitle => 'Video';

  @override
  String get videoPlay => 'Play';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoFullscreen => 'Fullscreen';

  @override
  String get videoExitFullscreen => 'Exit fullscreen';

  @override
  String videoStatsLine(String play, String danmaku, String like) {
    return 'Plays $play  Danmaku $danmaku  Likes $like';
  }

  @override
  String get videoActionShare => 'Share';

  @override
  String get videoRelatedTitle => 'Related videos';

  @override
  String get videoHdTag => 'HD';

  @override
  String get welfarePrizeListHint => 'You might win these prizes';

  @override
  String get welfareDailyChanceHint =>
      'One draw per day. See rules for details.';

  @override
  String get welfareActivityPeriod =>
      'Event period: Jul 1, 2026 - Dec 31, 2026';

  @override
  String get welfareShare => 'Share with friends';

  @override
  String get welfareCompletedTitle => 'Today\'s surprise delivered';

  @override
  String get welfareMoreChances => 'Get more draws';

  @override
  String welfareCongrats(String name) {
    return 'Congratulations, $name!';
  }

  @override
  String get welfareWatermark => 'ONVO';

  @override
  String get welfareScratchArea => 'SCRATCH HERE';

  @override
  String get welfareTasksTitle => 'Complete tasks for rewards';

  @override
  String get welfareHistoryTasks => 'Past tasks';

  @override
  String get welfareTaskShareL60 => 'Share the L60 120k deliveries poster';

  @override
  String get welfareTaskShareNov => 'Share the November deliveries poster';

  @override
  String get welfareRecordsTitle => 'Draw history';

  @override
  String get welfareLogoPrefix => 'Daily';

  @override
  String get welfareLogoAccent => 'Joy';

  @override
  String get welfareLogoSuffix => 'Delight';

  @override
  String get welfareTaskPointsHint => 'Earn points. Rules ›';

  @override
  String get welfareTaskDeadline => 'Complete before 2026/12/04 00:00';

  @override
  String get welfareClaimTask => 'Claim task';

  @override
  String get welfareTaskClaimed => 'Task claimed, points will arrive soon';

  @override
  String get welfareTaskClaimedShort => 'Claimed';

  @override
  String welfareTaskClaimFailedDetail(String error) {
    return 'Failed to claim task: $error';
  }

  @override
  String get welfareStreakCompleted =>
      '7-day streak complete! Bonus draw unlocked.';

  @override
  String get welfareCoinCaption => 'Blue Sky Coming';

  @override
  String get welfarePrizeWonTitle => 'You won';

  @override
  String get welfarePointsHint => 'Points can be redeemed in the rewards store';

  @override
  String get welfareViewPrizes => 'View prizes';

  @override
  String welfareStreakHint(int days) {
    return 'Draw $days more consecutive days for a bonus draw!';
  }

  @override
  String get welfareShareJoy => 'Share the joy';

  @override
  String get welfareSubsidyLabel => 'Charging credit';

  @override
  String welfarePrizeAmount(String amount) {
    return '¥$amount';
  }

  @override
  String get welfareNoRecords => 'No records yet. Scratch a card!';

  @override
  String get welfareTodayUsed => 'Today\'s draw used';

  @override
  String get welfareTodayAvailable => '1 standard card available today';

  @override
  String get welfarePageTitle => 'Daily check-in';

  @override
  String get welfareHeroTag => 'Daily rewards';

  @override
  String welfareHeroTitleLine1(int days) {
    return 'Draw $days more days in a row';
  }

  @override
  String get welfareHeroTitleLine2 => 'to get 1 extra draw!';

  @override
  String get welfareHeroTodayUsed => 'Today\'s chance used, come back tomorrow';

  @override
  String get welfareScratchHint => 'Scratch the cover to reveal today\'s prize';

  @override
  String get welfareSubsidyGlyph => '¥';

  @override
  String get welfareTaskSubtitle => 'Daily task · Earn points';

  @override
  String get welfareTaskGo => 'Go';

  @override
  String get welfarePosterTag => 'Login exclusive reward';

  @override
  String get welfarePosterCalendarGlyph => '✓';

  @override
  String get welfarePosterCoinAmount => '+10';

  @override
  String get welfarePosterSubtitle =>
      'Check in 7 days in a row for up to 30 coins';

  @override
  String get welfarePosterEntryHint =>
      'Tap to go to the daily check-in page and unlock rewards';

  @override
  String get welfarePosterEntryAction => 'Check in ›';

  @override
  String get welfareResetSuccess =>
      'Today\'s scratch card and check-in data reset';

  @override
  String welfareResetFailedDetail(String error) {
    return 'Reset failed: $error';
  }

  @override
  String welfareSaveRecordFailedDetail(String error) {
    return 'Failed to save record: $error';
  }

  @override
  String welfarePrizeSubsidy(String amount) {
    return '$amount charging credit';
  }

  @override
  String welfarePrizePoints(String points) {
    return '$points bonus points';
  }

  @override
  String get welfarePrizeTryAgain => 'Thanks for playing. Come back tomorrow!';

  @override
  String get profileMediaWork1Title => 'Weekend vlog: sunset by the sea';

  @override
  String get profileMediaWork2Title => '3 steps to better outfit colors';

  @override
  String get profileMediaWork3Title => 'Late night radio EP.03';

  @override
  String get profileMediaWork4Title => 'City walk in 4K';

  @override
  String get profileMediaFavorite1Title => 'Eat well even when alone';

  @override
  String get profileMediaFavorite2Title => 'Fall and winter style guide 2026';

  @override
  String get profileMediaFavorite3Title => '5 habits that boost productivity';

  @override
  String get profileMediaFavorite4Title => 'City night timelapse';

  @override
  String profileMediaAuthor(String author) {
    return 'By $author';
  }

  @override
  String profileMediaStats(String play, String like) {
    return 'Plays $play · Likes $like';
  }

  @override
  String get profileMediaTagPublic => 'Public';

  @override
  String get profileMediaTagDraft => 'Draft';

  @override
  String get profileMediaToday => 'Today';

  @override
  String get profileMediaYesterday => 'Yesterday';

  @override
  String profileMediaProgress(int percent) {
    return 'Progress $percent%';
  }

  @override
  String get profileMediaSearchWorks => 'Search my works';

  @override
  String get profileMediaSearchFavorites => 'Search favorites';

  @override
  String get profileMediaSearchHistory => 'Search watch history';

  @override
  String get profileMediaFilterAll => 'All';

  @override
  String get profileMediaFilterPublished => 'Published';

  @override
  String get profileMediaFilterDraft => 'Draft';

  @override
  String get profileMediaFilterVideo => 'Video';

  @override
  String get profileMediaFilterImage => 'Image';

  @override
  String get profileMediaPublish => 'Publish';

  @override
  String get profileMediaEdit => 'Edit';

  @override
  String get profileMediaClear => 'Clear';

  @override
  String get profileMediaEmpty => 'Nothing here yet';

  @override
  String get profileNotificationsAll => 'All';

  @override
  String get profileNotificationsUnread => 'Unread';

  @override
  String get profileNotificationsMarkAllRead => 'Mark all read';

  @override
  String profileNotificationsHint(int count) {
    return 'You have $count unread messages';
  }

  @override
  String get profileNotificationSystemTitle => 'System';

  @override
  String get profileNotificationSystemBody =>
      'Your work Weekend vlog has been approved';

  @override
  String get profileNotificationInteractionTitle => 'Interaction';

  @override
  String get profileNotificationInteractionBody => 'Xiaoming liked your work';

  @override
  String get profileNotificationMemberTitle => 'Membership';

  @override
  String get profileNotificationMemberBody =>
      'Your membership benefits have been upgraded';

  @override
  String get profileNotificationActivityTitle => 'Activity';

  @override
  String get profileNotificationActivityBody =>
      'The creator challenge is open for sign-up';

  @override
  String get profileNotificationTimeJustNow => 'Just now';

  @override
  String profileNotificationTimeMinutes(int count) {
    return '$count min ago';
  }

  @override
  String get profileNotificationTimeYesterday => 'Yesterday';

  @override
  String get profileNotificationTimeMonday => 'Monday';

  @override
  String get profileNotificationsEmpty => 'No messages';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAccountName => 'ikun user';

  @override
  String settingsAccountId(String id) {
    return 'ID:$id';
  }

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsDarkModeOff => 'Off';

  @override
  String get settingsDarkModeOn => 'On';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsOn => 'Enabled';

  @override
  String get settingsNotificationsOff => 'Disabled';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageValue => 'Simplified Chinese';

  @override
  String get settingsAccountSecurity => 'Account & security';

  @override
  String get settingsAccountBinding => 'Linked accounts';

  @override
  String get settingsAccountBindingValue => 'Phone / email';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsHelp => 'Help center';

  @override
  String get settingsAboutUs => 'About us';

  @override
  String get settingsVersion => 'Version 1.0';

  @override
  String get settingsLogout => 'Sign out';

  @override
  String get settingsComingSoon => 'Coming soon';

  @override
  String get gameCenterTitle => 'Game Center';

  @override
  String get gameCenterSubtitle => 'Pick a mode and start challenging';

  @override
  String get gameModeMathTitle => 'Math Duel';

  @override
  String get gameModeMathDesc => 'Draw > < to compare, race 10 questions';

  @override
  String get gameModeMathBadge => 'NEW';

  @override
  String get gameModeWhackTitle => 'Whack-a-Mole';

  @override
  String get gameModeWhackDesc => '60 seconds, combo multiplier for high score';

  @override
  String get gameModeAiRace => 'AI Opponent Race';

  @override
  String get gameModeAsyncPk => 'Async Leaderboard PK';

  @override
  String get gameStartDuel => 'Start Duel';

  @override
  String get gameStartWhack => 'Start Game';

  @override
  String get gameLeaderboardEntry => 'Math Duel Leaderboard';

  @override
  String gameLeaderboardEntrySub(String time) {
    return 'Fastest $time · see who you can challenge';
  }

  @override
  String get gameStatToday => 'Today';

  @override
  String get gameStatStreak => 'Best Streak';

  @override
  String get gameStatRank => 'Rank';

  @override
  String get mathLeftFormula => 'Left';

  @override
  String get mathRightFormula => 'Right';

  @override
  String get mathDrawPrompt => 'Draw a symbol below to compare';

  @override
  String get mathDrawHint => 'Draw  >   <';

  @override
  String mathRecognized(String symbol) {
    return 'Detected: $symbol';
  }

  @override
  String mathQuestionProgress(int current, int total) {
    return 'Question $current / $total';
  }

  @override
  String mathCorrectProgress(int count, int total) {
    return 'Correct $count / $total';
  }

  @override
  String get mathTimeLimit => 'Time left';

  @override
  String get mathSecondsUnit => 's';

  @override
  String get mathMe => 'Me';

  @override
  String get mathAiOpponent => 'AI Opponent';

  @override
  String get mathCorrectBanner => 'Correct!';

  @override
  String get mathTimeoutBanner => 'Time out, next question';

  @override
  String get mathWrongBanner => 'Wrong, next question';

  @override
  String mathFeedbackDetail(String symbol, String seconds) {
    return 'Detected $symbol · ${seconds}s';
  }

  @override
  String get mathFeedbackTimeout => 'Timed out · switching question';

  @override
  String mathFeedbackWrong(String expected) {
    return '$expected was correct · switching question';
  }

  @override
  String get mathNextQuestion => 'Next question…';

  @override
  String get mathRuleTitle => 'Gesture rules';

  @override
  String get mathRuleWrong => '· Wrong or timeout: skip and draw a new one';

  @override
  String get mathRuleNoButton => '· Hand-drawn only, no button fallback';

  @override
  String get mathRuleBank => '· 100 questions, random non-repeating draw';

  @override
  String get mathWinTitle => 'You win!';

  @override
  String get mathLoseTitle => 'Try again!';

  @override
  String mathWinSubAi(String seconds) {
    return '${seconds}s faster than AI';
  }

  @override
  String mathLoseSubAi(String seconds) {
    return 'AI was faster by ${seconds}s';
  }

  @override
  String mathWinSubAsync(String seconds) {
    return 'Finished faster than ${seconds}s';
  }

  @override
  String mathLoseSubAsync(String seconds) {
    return '${seconds}s behind the target';
  }

  @override
  String get mathCompareTitle => 'Finish time';

  @override
  String mathTimeSeconds(String seconds) {
    return '${seconds}s';
  }

  @override
  String mathAccuracy(int count, int rate) {
    return '$count correct · $rate% accuracy';
  }

  @override
  String get mathScoreConvert => 'Leaderboard score';

  @override
  String mathScorePoints(int score) {
    return '$score pts';
  }

  @override
  String get mathCanChallenge => 'Ready to challenge';

  @override
  String get mathViewLeaderboard => 'Leaderboard / Challenge';

  @override
  String get mathLeaderboardTitle => 'Math Duel Ranking';

  @override
  String get mathLeaderboardSub => 'Pick a player for async PK, fastest wins';

  @override
  String get mathFastestRank => 'Fastest times';

  @override
  String get mathChallenge => 'Challenge';

  @override
  String get mathStartMyChallenge => 'Start my challenge';

  @override
  String get mathPkHeader => 'Start Async PK';

  @override
  String mathPkGoal(String seconds) {
    return 'Beat $seconds to take the lead';
  }

  @override
  String get mathPkGoalSub => 'Same 10 questions, fastest wins';

  @override
  String get mathRulesTitle => 'How to play';

  @override
  String get mathRule1 => '1. Two random arithmetic expressions per question';

  @override
  String get mathRule2 => '2. Hand-draw > < to compare';

  @override
  String get mathRule3 => '3. 10s per question, 10 correct to finish';

  @override
  String get mathRule4 => '4. 100-question bank, random non-repeating draw';

  @override
  String get mathRule5 => '5. Score converts to the overall leaderboard';

  @override
  String get mathAiModeNote => 'Or choose AI Opponent Race for live play';

  @override
  String get mathAiModeNoteSub => 'Both modes count toward the same board';

  @override
  String get mathStartChallenge => 'Start Challenge';

  @override
  String mathMyTime(String seconds) {
    return 'Best time $seconds';
  }

  @override
  String get mathIncompleteAi => 'AI finished 10 questions first, try again';

  @override
  String get mathIncompleteTarget => 'Did not finish 10 within the target time';

  @override
  String get authBrandMark => 'IK';

  @override
  String chatHomeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get chatHomeSubtitle => 'Who would you like to chat with today?';

  @override
  String get chatFeaturedGroupsTitle => 'Discover groups';

  @override
  String get chatRecentChatsTitle => 'Recent chats';

  @override
  String get gameHeroTag => 'Popular games';

  @override
  String get gameFilterAll => 'All';

  @override
  String get gameFilterDuel => 'Duel';

  @override
  String get gameFilterCasual => 'Casual';

  @override
  String get gamePopularModesTitle => 'Popular modes';

  @override
  String get gameRankShortAction => 'Ranks';

  @override
  String get videoFeaturedTag => 'Featured · Music live';

  @override
  String get videoGuessYouLike => 'You may like';

  @override
  String get profileCheckInTitle => 'Check in for coin rewards';

  @override
  String get profileCheckInSubtitle =>
      '+10 coins today · Keep checking in for perks';

  @override
  String get profileCheckInAction => 'Check in';

  @override
  String get chatDirectTag => 'Friend';

  @override
  String get chatViewAllAction => 'All';

  @override
  String get chatStoryMyStatus => 'My status';

  @override
  String get chatInterestTribe => 'Interest';

  @override
  String chatHotChattingLabel(String count) {
    return '$count chatting';
  }

  @override
  String get chatFeaturedDemoTitle => 'Music Festival Live · Rock & Romance';

  @override
  String get chatFeaturedDemoSubtitle =>
      'Live room at 20:00 tonight · 126 online';

  @override
  String get chatHotNowTitle => 'Happening now';

  @override
  String get chatSwitchBatchAction => 'Refresh';

  @override
  String get gameSeasonStatusTag => 'S8 Season live';

  @override
  String get gameWeeklyTopTag => 'Weekly #1';

  @override
  String get gameHeroShowcaseTitle => 'Neon Arcade: Showdown';

  @override
  String get gameHeroShowcaseSub =>
      'Mass online battles · Team up with friends';

  @override
  String get gameBenefitDailyText => 'Daily first-win coins';

  @override
  String get gameBoostStatusText => 'Boost active';

  @override
  String get gameClaimBenefitAction => 'Claim';

  @override
  String get gameHotGamesTitle => 'Hot games';

  @override
  String get gameRankShortLink => 'Ranks';

  @override
  String get gameTagHot => 'Hot';

  @override
  String get gameTagNew => 'New';

  @override
  String get gameFilterRole => 'RPG';

  @override
  String get gameMoreAction => 'More';

  @override
  String get gameMiniWhackTitle => 'Crazy Whack';

  @override
  String get gameMiniWhackSub => 'Win up to 50 coins';

  @override
  String get gameMiniMathTitle => 'Math Showdown';

  @override
  String get gameMiniMathSub => 'Live PK with friends';

  @override
  String get gameSeasonRankTitle => 'Peak season · Climb the ranks';

  @override
  String profileLevelBadge(String level) {
    return 'Lv.$level Shine';
  }

  @override
  String get profileDailyBenefitTag => 'Daily perks';

  @override
  String get profileWalletLabel => 'Wallet';

  @override
  String get profileMedalWallLabel => 'Medals';

  @override
  String get profileCreatorLabel => 'Creator hub';

  @override
  String get profileGameStatsLabel => 'Game stats';

  @override
  String profileLitBadges(String count) {
    return '$count badges unlocked';
  }

  @override
  String get profileBadgeUnlockSub =>
      'Collect badges to unlock exclusive outfits';

  @override
  String videoPlaysSuffix(String count) {
    return '· $count plays';
  }

  @override
  String get videoWaterfallLabel => 'Waterfall';

  @override
  String get chatMiniTagEsports => 'Esports';

  @override
  String get chatMiniTagWeekend => 'Weekend';

  @override
  String get chatMiniTagTravel => 'Getaway';

  @override
  String get chatMiniTitleEsports => 'Canyon Squad';

  @override
  String get chatMiniSubEsports => '32 teaming up';

  @override
  String get chatMiniTitleCoffee => 'Coffee Explorers';

  @override
  String get chatMiniSubCoffee => '86 new messages';

  @override
  String get chatMiniTitleTravel => 'Weekend Hikers';

  @override
  String get chatMiniSubTravel => '56 looking for buddies';

  @override
  String get gameMiniRoleTitle => 'Star Expedition';

  @override
  String get gameMiniRoleSub => 'Co-op raid challenge';

  @override
  String get chatStoryDemoName1 => 'Xia · Online';

  @override
  String get chatStoryDemoName2 => 'Ajie';

  @override
  String get chatStoryDemoName3 => 'Leo';

  @override
  String get chatStoryDemoName4 => 'Momo';

  @override
  String get gameSearchHint => 'Search modes';

  @override
  String get chatSayHiFallback => 'Say hi to start chatting';
}
