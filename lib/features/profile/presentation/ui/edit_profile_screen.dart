import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_text_form_field.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/features/profile/domain/entities/user_profile.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/edit_profile/edit_profile_cubit.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfile userData;

  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _usernameController;
  File? _selectedImageFile;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: widget.userData.username ?? "",
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (image != null) {
      setState(() => _selectedImageFile = File(image.path));
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return "غير محدد";
    try {
      final date = DateTime.parse(dateString);
      return "${date.year}/${date.month}/${date.day}";
    } catch (_) {
      return "غير محدد";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsManager.secondaryBackground,
        body: SafeArea(
          child: Column(
            children: [
              const DetailHeader(title: "تعديل الملف الشخصي"),
              Expanded(
                child: BlocConsumer<EditProfileCubit, EditProfileState>(
                  listener: (context, state) {
                    if (state is EditProfileSuccess) {
                      showInfoSnackbar(context, "تم تحديث الملف الشخصي بنجاح");
                      Navigator.pop(context, state.updatedUser);
                    } else if (state is EditProfileFailure) {
                      showErrorSnackbar(
                        context,
                        "فشل التحديث: ${state.errorMessage}",
                      );
                    }
                  },
                  builder: (context, state) {
                    final saving = state is EditProfileLoading;
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.gutter.w,
                        AppSpacing.s6.h,
                        AppSpacing.gutter.w,
                        AppSpacing.s8.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AvatarSection(
                            selectedImageFile: _selectedImageFile,
                            avatarUrl: getAvatarUrl(widget.userData),
                            onPickImage: _pickImage,
                          ),
                          SizedBox(height: AppSpacing.s6.h),

                          UsernameSection(controller: _usernameController),
                          SizedBox(height: AppSpacing.s6.h),

                          InfoCard(
                            email: widget.userData.email,
                            createdAt: _formatDate(widget.userData.createdAt),
                            achievements:
                                widget.userData.weeklyAchievementCount ?? 0,
                          ),
                          SizedBox(height: AppSpacing.s8.h),

                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: Size.fromHeight(AppSizes.button.h),
                            ),
                            onPressed:
                                saving
                                    ? null
                                    : () {
                                      context
                                          .read<EditProfileCubit>()
                                          .updateProfile(
                                            username:
                                                _usernameController.text.trim(),
                                            avatarFile: _selectedImageFile,
                                          );
                                    },
                            child:
                                saving
                                    ? SizedBox.square(
                                      dimension: 20.r,
                                      child: CircularProgressIndicator(
                                        color: ColorsManager.primaryPurple,
                                        strokeWidth: 2,
                                      ),
                                    )
                                    : const Text("حفظ"),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getAvatarUrl(UserProfile? user) {
    const String defaultAvatar =
        "https://api.hadith-shareef.com/api/uploads/avatars/default-avatar.jpg";
    if (user == null) {
      return defaultAvatar;
    }

    final String? url = user.avatarUrl;

    if (url != null && url.isNotEmpty) {
      if (url.startsWith("http")) {
        return url;
      } else if (url.startsWith("/uploads/avatars")) {
        final String baseUrl = "https://api.hadith-shareef.com/";
        return '$baseUrl/api$url';
      }
    }

    return defaultAvatar;
  }
}

class AvatarSection extends StatelessWidget {
  final File? selectedImageFile;
  final String? avatarUrl;
  final Future<void> Function(ImageSource source) onPickImage;

  const AvatarSection({
    super.key,
    required this.selectedImageFile,
    required this.avatarUrl,
    required this.onPickImage,
  });

  void _openPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => AvatarPickerSheet(onPickImage: onPickImage),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    ImageProvider? imageProvider;
    if (selectedImageFile != null) {
      imageProvider = FileImage(selectedImageFile!);
    } else if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      imageProvider = NetworkImage(avatarUrl!);
    }

    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(2.r),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.border),
          ),
          child: CircleAvatar(
            radius: 48.r,
            backgroundImage: imageProvider,
            backgroundColor: palette.lightGray,
            child:
                imageProvider == null
                    ? Icon(Icons.person, size: 48.r, color: palette.gray)
                    : null,
          ),
        ),
        SizedBox(height: AppSpacing.s2.h),
        TextButton.icon(
          onPressed: () => _openPicker(context),
          icon: Icon(Icons.photo_camera_outlined, size: 20.r),
          label: const Text('تغيير الصورة'),
        ),
      ],
    );
  }
}

class AvatarPickerSheet extends StatelessWidget {
  final Future<void> Function(ImageSource source) onPickImage;

  const AvatarPickerSheet({super.key, required this.onPickImage});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s2.w,
          0,
          AppSpacing.s2.w,
          AppSpacing.s4.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOption(
              context,
              Icons.photo_camera_outlined,
              "التقاط صورة",
              () => onPickImage(ImageSource.camera),
            ),
            _buildOption(
              context,
              Icons.photo_library_outlined,
              "من المعرض",
              () => onPickImage(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    IconData icon,
    String text,
    VoidCallback onTap,
  ) {
    final palette = AppPaletteOverride.of(context);
    return ListTile(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      minTileHeight: 56.h,
      leading: Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(
          color: palette.primarySoft,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, size: 20.r, color: palette.purpleText),
      ),
      title: Text(text),
    );
  }
}

class UsernameSection extends StatelessWidget {
  final TextEditingController controller;

  const UsernameSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppTextFormField(
      controller: controller,
      label: "اسم المستخدم",
      hintText: "أدخل اسم المستخدم",
      validator: (_) => null,
    );
  }
}

class InfoCard extends StatelessWidget {
  final String? email;
  final String createdAt;
  final int achievements;

  const InfoCard({
    super.key,
    this.email,
    required this.createdAt,
    required this.achievements,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return DecoratedBox(
      decoration: AppSurfaces.card(
        palette,
        radius: AppRadius.lg.r,
        shadow: false,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4.w),
        child: Column(
          children: [
            _buildInfoRow(
              palette.secondaryText,
              palette.primaryText,
              "البريد الإلكتروني",
              email ?? "غير محدد",
              ltr: email != null,
            ),
            Divider(height: 1, color: palette.border),
            _buildInfoRow(
              palette.secondaryText,
              palette.primaryText,
              "تاريخ الإنشاء",
              toArabicDigits(createdAt),
            ),
            Divider(height: 1, color: palette.border),
            _buildInfoRow(
              palette.secondaryText,
              palette.primaryText,
              "الإنجازات الأسبوعية",
              toArabicDigits(achievements.toString()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    Color labelColor,
    Color valueColor,
    String title,
    String value, {
    bool ltr = false,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: 52.h),
      child: Row(
        children: [
          Text(title, style: TextStyles.bodyMedium.copyWith(color: labelColor)),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              textDirection: ltr ? TextDirection.ltr : null,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
