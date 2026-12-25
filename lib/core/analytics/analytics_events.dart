/// 埋点事件名常量。火山引擎控制台按这些名称查看事件分析。
abstract final class AnalyticsEvents {
  static const appOpen = 'app_open';
  static const loginSuccess = 'login_success';
  static const loginFailure = 'login_failure';
  static const registerSuccess = 'register_success';
  static const registerFailure = 'register_failure';
  static const tabSwitch = 'tab_switch';
  static const chatSendText = 'chat_send_text';
  static const chatSendImage = 'chat_send_image';
  static const profileEditOpen = 'profile_edit_open';
  static const profileEditSave = 'profile_edit_save';
  static const videoPlay = 'video_play';
  static const welfareClaim = 'welfare_claim';
  static const gameStart = 'game_start';
  static const gameScoreSubmit = 'game_score_submit';
  static const mathDuelStart = 'math_duel_start';
  static const mathDuelFinish = 'math_duel_finish';
}
