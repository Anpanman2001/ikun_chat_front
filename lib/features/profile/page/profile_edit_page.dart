import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_card.dart';
import '../controller/profile_edit_controller.dart';
import '../service/profile_repository.dart';
import '../widget/profile_secondary_scaffold.dart';

class ProfileEditPage extends StatelessWidget {
  const ProfileEditPage({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileEditController(
        userId: args.userId,
        userName: args.userName,
        auth: context.read<AuthController>(),
        repository: ProfileRepository(),
      )..initialize(),
      child: ProfileEditView(args: args),
    );
  }
}

class ProfileEditView extends StatefulWidget {
  const ProfileEditView({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  State<ProfileEditView> createState() => _ProfileEditViewState();
}

class _ProfileEditViewState extends State<ProfileEditView> {
  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final controller = context.read<ProfileEditController>();
    final saved = await controller.save();
    if (!mounted) return;
    if (!saved) {
      showFToast(
        context: context,
        variant: FToastVariant.destructive,
        title: Text(l10n.profileEditSaveFailed),
      );
      return;
    }
    showFToast(context: context, title: Text(l10n.profileEditSaved));
    Navigator.of(context).pop();
  }

  Future<void> _editField({
    required String title,
    required String value,
    required ValueChanged<String> onSaved,
  }) async {
    final l10n = AppLocalizations.of(context);
    var input = value;
    final result = await showFDialog<String>(
      context: context,
      builder: (ctx, style, animation) => FDialog(
        title: Text(title),
        body: SizedBox(
          width: double.maxFinite,
          child: FTextField(
            control: FTextFieldControl.managed(
              initial: TextEditingValue(text: value),
              onChange: (value) => input = value.text,
            ),
            hint: l10n.profileNicknameHint,
            maxLines: 1,
          ),
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            onPress: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FButton(
            onPress: () => Navigator.of(ctx).pop(input.trim()),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty && mounted) onSaved(result);
  }

  Future<void> _editAvatar() async {
    final l10n = AppLocalizations.of(context);
    final controller = context.read<ProfileEditController>();
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.profilePickFromGallery),
              onTap: () => Navigator.of(
                ctx,
              ).pop(_AvatarAction.pick(ImageSource.gallery)),
            ),
            ListTile(
              leading: const Icon(AppIcons.camera),
              title: Text(l10n.profileTakePhoto),
              onTap: () =>
                  Navigator.of(ctx).pop(_AvatarAction.pick(ImageSource.camera)),
            ),
            if (controller.avatarUrl != null)
              ListTile(
                leading: Icon(
                  Icons.delete,
                  color: context.appColor(AppColorSet.danger),
                ),
                title: Text(
                  l10n.profileRemoveAvatar,
                  style: context
                      .appTypography(AppFontSet.body)
                      .textStyle
                      .copyWith(color: context.appColor(AppColorSet.danger)),
                ),
                onTap: () => Navigator.of(ctx).pop(_AvatarAction.remove),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action.source != null) {
      final picked = await ImagePicker().pickImage(
        source: action.source!,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null && mounted) await controller.uploadAvatar(picked.path);
    } else {
      await controller.updateAvatar(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<ProfileEditController>();

    return ProfileSecondaryScaffold(
      title: l10n.profileEditTitle,
      args: widget.args,
      showBottomBar: false,
      actions: [
        FButton(
          variant: FButtonVariant.ghost,
          onPress: controller.saving ? null : _save,
          child: Text(
            l10n.profileEditSave,
            style: context
                .appTypography(AppFontSet.label)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.fillPrimary)),
          ),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _avatarCard(context, controller, l10n),
          const SizedBox(height: AppSpacing.md),
          _basicCard(context, controller, l10n),
          const SizedBox(height: AppSpacing.md),
          _detailCard(context, controller, l10n),
          const SizedBox(height: AppSpacing.md),
          _completenessCard(context, controller, l10n),
        ],
      ),
    );
  }

  Widget _avatarCard(
    BuildContext context,
    ProfileEditController controller,
    AppLocalizations l10n,
  ) {
    final name = controller.nickname.isEmpty
        ? widget.args.userName
        : controller.nickname;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          AppAvatar(
            initial: name.isEmpty ? 'I' : name.substring(0, 1),
            imageUrl: controller.avatarUrl,
            size: AppAvatarSize.large,
            onTap: _editAvatar,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: context
                      .appTypography(AppFontSet.titleSmall)
                      .textStyle
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xs / 2),
                Text(
                  l10n.profileEditUserId(widget.args.userId),
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textTertiary),
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                InkWell(
                  onTap: _editAvatar,
                  child: Text(
                    l10n.profileEditAvatar,
                    style: context
                        .appTypography(AppFontSet.labelSmall)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.fillPrimary),
                        ),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            AppIcons.chevronRight,
            size: AppSpacing.xl,
            color: context.appColor(AppColorSet.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _basicCard(
    BuildContext context,
    ProfileEditController controller,
    AppLocalizations l10n,
  ) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        children: [
          _editRow(
            context,
            label: l10n.profileNicknameLabel,
            value: controller.nickname,
            onTap: () => _editField(
              title: l10n.profileEditNicknameTitle,
              value: controller.nickname,
              onSaved: controller.setNickname,
            ),
          ),
          _divider(context),
          _editRow(
            context,
            label: l10n.profileEditGender,
            value: controller.gender,
            onTap: () => _editField(
              title: l10n.profileEditGender,
              value: controller.gender,
              onSaved: controller.setGender,
            ),
          ),
          _divider(context),
          _editRow(
            context,
            label: l10n.profileEditBirthday,
            value: controller.birthday,
            onTap: () => _editField(
              title: l10n.profileEditBirthday,
              value: controller.birthday,
              onSaved: controller.setBirthday,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard(
    BuildContext context,
    ProfileEditController controller,
    AppLocalizations l10n,
  ) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        children: [
          _editRow(
            context,
            label: l10n.profileEditRegion,
            value: controller.region,
            onTap: () => _editField(
              title: l10n.profileEditRegion,
              value: controller.region,
              onSaved: controller.setRegion,
            ),
          ),
          _divider(context),
          _editRow(
            context,
            label: l10n.profileEditSignatureLabel,
            value: controller.signature,
            onTap: () => _editField(
              title: l10n.profileEditSignatureLabel,
              value: controller.signature,
              onSaved: controller.setSignature,
            ),
          ),
          _divider(context),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + AppSpacing.xs / 2,
            ),
            child: Row(
              children: [
                Text(
                  l10n.profileEditTags,
                  style: context.appTypography(AppFontSet.body).textStyle,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      _tagChip(context, controller, l10n.profileEditTagGame),
                      _tagChip(context, controller, l10n.profileEditTagFood),
                      _tagChip(context, controller, l10n.profileEditTagMusic),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _completenessCard(
    BuildContext context,
    ProfileEditController controller,
    AppLocalizations l10n,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Text(
            l10n.profileEditCompleteness,
            style: context.appTypography(AppFontSet.bodySmall).textStyle,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                context.appShape(AppShapeSet.radiusPill),
              ),
              child: LinearProgressIndicator(
                value: controller.completeness / 100,
                minHeight: 4,
                backgroundColor: context.appColor(AppColorSet.fillNeutral),
                color: context.appColor(AppColorSet.fillPrimary),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${controller.completeness}%',
            style: context
                .appTypography(AppFontSet.labelSmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.fillPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _editRow(
    BuildContext context, {
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + AppSpacing.xs / 2,
        ),
        child: Row(
          children: [
            Text(
              label,
              style: context.appTypography(AppFontSet.body).textStyle,
            ),
            const Spacer(),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 168),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: context
                    .appTypography(AppFontSet.bodySmall)
                    .textStyle
                    .copyWith(
                      color: context.appColor(AppColorSet.textSecondary),
                    ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              AppIcons.chevronRight,
              size: AppSpacing.lg,
              color: context.appColor(AppColorSet.textTertiary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: AppSpacing.md,
    endIndent: AppSpacing.md,
    color: context.appColor(AppColorSet.divider),
  );

  Widget _tagChip(
    BuildContext context,
    ProfileEditController controller,
    String label,
  ) {
    final selected = controller.tags.contains(label);
    return InkWell(
      onTap: () => controller.toggleTag(label),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected
              ? context.appColor(AppColorSet.fillPrimarySubtle)
              : context.appColor(AppColorSet.fillNeutral),
          borderRadius: BorderRadius.circular(
            context.appShape(AppShapeSet.radiusPill),
          ),
        ),
        child: Text(
          label,
          style: context
              .appTypography(AppFontSet.labelSmall)
              .textStyle
              .copyWith(
                color: selected
                    ? context.appColor(AppColorSet.fillPrimary)
                    : context.appColor(AppColorSet.textSecondary),
              ),
        ),
      ),
    );
  }
}

class _AvatarAction {
  const _AvatarAction(this.source);

  final ImageSource? source;

  static const remove = _AvatarAction(null);

  static _AvatarAction pick(ImageSource source) => _AvatarAction(source);
}
