import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';

/// 统一输入框：标签 + 44px 圆角输入框 + 前缀图标 + 可选密码显隐 + 错误提示。
///
/// 视觉规范对应设计系统「TextField 输入框」组件，区分默认/聚焦/密码/错误状态。
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.errorText,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.focusNode,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.obscure;

  OutlineInputBorder _outline(Color color, BorderRadius radius, double width) {
    return OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    const fieldHeight = AppSpacing.xxl + AppSpacing.md;
    final radius = BorderRadius.circular(
      context.appShape(AppShapeSet.radiusMd),
    );
    final borderWidth = context.appShape(AppShapeSet.borderWidth);
    final errorText = widget.errorText;
    final borderColor = errorText != null
        ? context.appColor(AppColorSet.fillDanger)
        : context.appColor(AppColorSet.border);
    final iconColor = context.appColor(AppColorSet.textTertiary);
    final hintStyle = context
        .appTypography(AppFontSet.bodySmall)
        .textStyle
        .copyWith(color: iconColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: context
              .appTypography(AppFontSet.labelSmall)
              .textStyle
              .copyWith(
                color: context.appColor(AppColorSet.textPrimary),
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Material(
          type: MaterialType.transparency,
          child: SizedBox(
            height: fieldHeight,
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              obscureText: widget.obscure && _obscured,
              textInputAction: widget.textInputAction,
              onSubmitted: widget.onSubmitted,
              onChanged: widget.onChanged,
              textAlignVertical: TextAlignVertical.center,
              style: context
                  .appTypography(AppFontSet.bodySmall)
                  .textStyle
                  .copyWith(color: context.appColor(AppColorSet.textPrimary)),
              cursorColor: context.appColor(AppColorSet.fillPrimary),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: hintStyle,
                filled: true,
                fillColor: context.appColor(AppColorSet.background),
                isDense: true,
                contentPadding: EdgeInsets.zero,
                prefixIcon: Icon(
                  widget.icon,
                  size: AppSpacing.lg,
                  color: iconColor,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: fieldHeight,
                  minHeight: fieldHeight,
                ),
                suffixIcon: widget.obscure
                    ? IconButton(
                        onPressed: () => setState(() => _obscured = !_obscured),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints.tightFor(
                          width: fieldHeight,
                          height: fieldHeight,
                        ),
                        splashRadius: AppSpacing.xl,
                        icon: Icon(
                          _obscured
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: AppSpacing.lg,
                          color: iconColor,
                        ),
                      )
                    : null,
                suffixIconConstraints: const BoxConstraints(
                  minWidth: fieldHeight,
                  minHeight: fieldHeight,
                ),
                border: _outline(borderColor, radius, borderWidth),
                enabledBorder: _outline(borderColor, radius, borderWidth),
                focusedBorder: _outline(
                  errorText != null
                      ? context.appColor(AppColorSet.fillDanger)
                      : context.appColor(AppColorSet.focus),
                  radius,
                  borderWidth,
                ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.fillDanger)),
          ),
        ],
      ],
    );
  }
}
