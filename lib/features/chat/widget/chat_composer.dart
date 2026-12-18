import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 聊天输入区的展示数据，由 Controller 生成。
class ChatComposerData {
  const ChatComposerData({required this.isUploading, required this.hint});

  final bool isUploading;
  final String hint;
}

/// 纯展示组件：自行管理输入控制器，只向外抛出文本与附件事件。
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.data,
    required this.onSubmit,
    required this.onAttach,
  });

  final ChatComposerData data;
  final ValueChanged<String> onSubmit;
  final VoidCallback onAttach;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final TextEditingController _input = TextEditingController();

  void _submit() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit(text);
    _input.clear();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = context.appColor(AppColorSet.surface);
    final border = context.appColor(AppColorSet.border);
    final primary = context.appColor(AppColorSet.fillPrimary);
    final secondary = context.appColor(AppColorSet.textSecondary);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: surface,
        border: Border(
          top: BorderSide(
            color: border,
            width: context.appShape(AppShapeSet.borderWidthThin),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildQuickReplies(context, primary),
          Row(
            children: [
              IconButton(
                tooltip: widget.data.hint,
                icon: Icon(
                  AppIcons.image,
                  color: widget.data.isUploading ? secondary : primary,
                ),
                onPressed: widget.data.isUploading ? null : widget.onAttach,
              ),
              Expanded(
                child: TextField(
                  controller: _input,
                  maxLines: 1,
                  minLines: 1,
                  style: context
                      .appTypography(AppFontSet.body)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textPrimary),
                      ),
                  decoration: InputDecoration(
                    hintText: widget.data.hint,
                    hintStyle: context
                        .appTypography(AppFontSet.body)
                        .textStyle
                        .copyWith(color: secondary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              IconButton(
                tooltip: widget.data.hint,
                icon: Icon(Icons.send, color: primary),
                onPressed: _submit,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReplies(BuildContext context, Color primary) {
    final l10n = AppLocalizations.of(context);
    final replies = [
      l10n.chatQuickHello,
      l10n.chatQuickEmoji,
      l10n.chatQuickThanks,
    ];
    return SizedBox(
      height: AppSpacing.xl + AppSpacing.md,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: replies.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) => ActionChip(
          label: Text(
            replies[i],
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(color: primary),
          ),
          backgroundColor: context.appColor(AppColorSet.fillPrimarySubtle),
          side: BorderSide.none,
          onPressed: () => widget.onSubmit(replies[i]),
        ),
      ),
    );
  }
}
