import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/feedback.dart';
import '../../widgets/image_picker_field.dart';

/// Lembar unggah foto KTP dari halaman profil.
///
/// Ada karena unggahan KTP dilakukan setelah akun dibuat; kalau saat mendaftar
/// koneksi terputus, pengguna tetap bisa melengkapinya di sini.
Future<void> showIdentityUploadSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _IdentityUploadSheet(),
  );
}

class _IdentityUploadSheet extends StatefulWidget {
  const _IdentityUploadSheet();

  @override
  State<_IdentityUploadSheet> createState() => _IdentityUploadSheetState();
}

class _IdentityUploadSheetState extends State<_IdentityUploadSheet> {
  XFile? _ktp;
  XFile? _selfie;
  String? _error;

  Future<void> _save() async {
    final ktp = _ktp;
    final selfie = _selfie;
    if (ktp == null || selfie == null) {
      setState(() => _error = I18n.t('auth.ktpRequired'));
      return;
    }

    final auth = context.read<AuthProvider>();
    final saved = await auth.uploadKtp(ktp, selfie);
    if (!mounted) return;

    if (saved) {
      showSuccess(context, I18n.t('profile.identitySaved'));
      Navigator.of(context).pop();
    } else {
      setState(() => _error = auth.error ?? I18n.t('profile.identityFailed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(I18n.t('auth.ktpTitle'), style: AppFonts.title(18, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(I18n.t('auth.ktpHint'), style: AppFonts.label(12, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          ImagePickerField(
            label: I18n.t('auth.ktpPhoto'),
            enabled: !auth.isSubmitting,
            onPicked: (files) => setState(() {
              _ktp = files.isEmpty ? null : files.first;
              _error = null;
            }),
          ),
          const SizedBox(height: 10),
          ImagePickerField(
            label: I18n.t('auth.ktpSelfie'),
            enabled: !auth.isSubmitting,
            onPicked: (files) => setState(() {
              _selfie = files.isEmpty ? null : files.first;
              _error = null;
            }),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: AppFonts.label(12, weight: FontWeight.w600, color: AppColors.dangerText),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: auth.isSubmitting ? null : _save,
            child: auth.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                  )
                : Text(I18n.t('profile.save')),
          ),
        ],
      ),
    );
  }
}
