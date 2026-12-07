import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

import 'chat_insight.dart';

/// 聊天页完整状态。消息列表通过 copyWith 产生新实例，避免 Widget 持有可变引用。
class ChatState {
  const ChatState({
    this.messages = const [],
    this.initialized = false,
    this.connected = false,
    this.isUploading = false,
    this.aiSummary,
    this.sessions = const [],
    this.errorMessage,
    this.actionError,
  });

  final List<types.Message> messages;
  final bool initialized;
  final bool connected;
  final bool isUploading;
  final AiSummary? aiSummary;
  final List<ChatSessionSummary> sessions;

  /// 页面级加载失败，由 ErrorState 展示。
  final String? errorMessage;

  /// 一次性操作失败提示，由 view 展示后清除。
  final String? actionError;

  ChatState copyWith({
    List<types.Message>? messages,
    bool? initialized,
    bool? connected,
    bool? isUploading,
    AiSummary? aiSummary,
    List<ChatSessionSummary>? sessions,
    String? errorMessage,
    String? actionError,
    bool clearError = false,
    bool clearActionError = false,
    bool clearAiSummary = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      initialized: initialized ?? this.initialized,
      connected: connected ?? this.connected,
      isUploading: isUploading ?? this.isUploading,
      aiSummary: clearAiSummary ? null : (aiSummary ?? this.aiSummary),
      sessions: sessions ?? this.sessions,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }
}
