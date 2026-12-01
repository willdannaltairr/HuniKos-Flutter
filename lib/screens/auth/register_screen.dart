import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/i18n.dart';
import '../../core/role_home.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/feedback.dart';
import '../../widgets/image_picker_field.dart';
import 'auth_field.dart';
import 'auth_shell.dart';
import 'register_choice_row.dart';

/// Pendaftaran bertahap.
///
/// Satu halaman memuat paling banyak empat isian, lalu tombol berubah menjadi
/// "Lanjut" sampai halaman terakhir yang berisi tombol "Daftar". Akun baru
/// dibuat di halaman terakhir supaya seluruh data terkirim dalam satu request;
/// foto KTP menyusul lewat request multipart.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _pageKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController(text: '+62');
  final _password = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyRelation = TextEditingController();
  final _emergencyPhone = TextEditingController(text: '+62');

  bool _obscure = true;
  String _role = 'tenant';
  int _page = 0;

  String? _gender;
  String? _occupation;
  XFile? _ktp;
  XFile? _selfie;

  String? _choiceError;
  String? _photoError;

  bool get _isTenant => _role == 'tenant';

  /// Penyewa mengisi tiga halaman, pemilik dua: data akun lalu foto KTP.
  int get _pages => _isTenant ? 3 : 2;

  bool get _isLastPage => _page == _pages - 1;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _emergencyName.dispose();
    _emergencyRelation.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  /// Hanya isi halaman yang sedang tampil yang diperiksa, supaya pesan tidak
  /// muncul untuk kolom yang belum dibuka.
  bool _validatePage() {
    final formValid = _pageKey.currentState?.validate() ?? true;

    String? choiceError;
    if (_page == 1 && _isTenant) {
      if (_gender == null) {
        choiceError = I18n.t('auth.genderRequired');
      } else if (_occupation == null) {
        choiceError = I18n.t('auth.occupationRequired');
      }
    }

    String? photoError;
    if (_isLastPage && (_ktp == null || _selfie == null)) {
      photoError = I18n.t('auth.ktpRequired');
    }

    setState(() {
      _choiceError = choiceError;
      _photoError = photoError;
    });
    return formValid && choiceError == null && photoError == null;
  }

  Future<void> _next() async {
    if (!_validatePage()) return;
    if (!_isLastPage) {
      setState(() => _page++);
      return;
    }
    await _submit();
  }

  void _back() {
    if (_page == 0) return;
    setState(() {
      _page--;
      _choiceError = null;
      _photoError = null;
    });
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();

    final registered = await auth.register(
      fullName: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      role: _role,
      phoneNumber: _phone.text.trim(),
      gender: _gender,
      occupation: _occupation,
      emergencyContactName: _isTenant ? _emergencyName.text.trim() : null,
      emergencyContactRelation: _isTenant ? _emergencyRelation.text.trim() : null,
      emergencyContactPhone: _isTenant ? _emergencyPhone.text.trim() : null,
    );

    if (!mounted) return;
    if (!registered) {
      // Gagal membuat akun berarti kembali ke halaman pertama; pesan server
      // tampil di bawah field yang bersangkutan.
      setState(() => _page = 0);
      return;
    }

    final uploaded = await auth.uploadKtp(_ktp!, _selfie!);
    if (!mounted) return;

    if (uploaded) {
      showSuccess(context, I18n.t('auth.registerDone'));
    } else {
      showError(context, I18n.t('auth.verificationPending'));
    }

    final user = auth.user;
    if (user != null) context.go(homeForRole(user.role));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final errors = auth.fieldErrors;

    return AuthShell(
      title: I18n.t('auth.registerTitle'),
      subtitle: I18n.t('auth.registerSubtitle'),
      backTo: '/login',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthTabs(isRegister: true),
          const SizedBox(height: 14),
          _StepHeader(page: _page, total: _pages),
          const SizedBox(height: 14),
          Form(
            key: _pageKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _pageFields(auth, errors),
            ),
          ),
          if (errors.isEmpty && auth.error != null) ...[
            const SizedBox(height: 8),
            Text(
              auth.error!,
              style: AppFonts.label(12, weight: FontWeight.w600, color: AppColors.dangerText),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              if (_page > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: auth.isSubmitting ? null : _back,
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    child: Text(I18n.t('auth.backStep')),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: auth.isSubmitting ? null : _next,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: auth.isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : Text(
                          _isLastPage ? I18n.t('auth.tabRegister') : I18n.t('auth.next'),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Isi halaman aktif. Jumlah isian tiap halaman dijaga maksimal empat.
  List<Widget> _pageFields(AuthProvider auth, Map<String, String> errors) {
    if (_page == 0) return _accountFields(auth, errors);
    if (_isTenant && _page == 1) return _identityFields(auth, errors);
    return _photoFields(auth, errors);
  }

  List<Widget> _accountFields(AuthProvider auth, Map<String, String> errors) {
    return [
      _RoleSelector(
        value: _role,
        onChanged: (value) => setState(() => _role = value),
      ),
      if (errors['role'] != null) ...[
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            errors['role']!,
            style: AppFonts.label(11, weight: FontWeight.w600, color: AppColors.dangerText),
          ),
        ),
      ],
      const SizedBox(height: 10),
      AuthField(
        controller: _name,
        label: I18n.t('auth.fullName'),
        hint: I18n.t('auth.nameHint'),
        icon: Icons.person_outline,
        validator: Validators.fullName,
        serverError: errors['full_name'],
        enabled: !auth.isSubmitting,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 8),
      AuthField(
        controller: _email,
        label: I18n.t('auth.email'),
        hint: 'nama@email.com',
        icon: Icons.mail_outline,
        keyboardType: TextInputType.emailAddress,
        validator: Validators.email,
        serverError: errors['email'],
        enabled: !auth.isSubmitting,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 8),
      AuthField(
        controller: _phone,
        label: I18n.t('auth.phone'),
        hint: '+6281234567890',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
        maxLength: 15,
        validator: Validators.phoneNumberRequired,
        serverError: errors['phone_number'],
        enabled: !auth.isSubmitting,
        textInputAction: TextInputAction.done,
        onSubmitted: _next,
      ),
    ];
  }

  List<Widget> _identityFields(AuthProvider auth, Map<String, String> errors) {
    final enabled = !auth.isSubmitting;
    return [
      // Password pindah ke sini supaya halaman pertama tetap empat isian:
      // peran, nama, email, dan nomor telepon.
      AuthField(
        controller: _password,
        label: I18n.t('auth.password'),
        hint: I18n.t('auth.passwordLongHint'),
        icon: Icons.lock_outline,
        obscureText: _obscure,
        onToggleObscure: () => setState(() => _obscure = !_obscure),
        validator: Validators.password,
        serverError: errors['password'],
        enabled: enabled,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 12),
      ChoiceRow(
        label: I18n.t('auth.gender'),
        value: _gender,
        error: _choiceError != null && _gender == null ? _choiceError : errors['gender'],
        enabled: enabled,
        options: [
          ('pria', I18n.t('auth.genderMale')),
          ('wanita', I18n.t('auth.genderFemale')),
        ],
        onChanged: (value) => setState(() {
          _gender = value;
          _choiceError = null;
        }),
      ),
      const SizedBox(height: 12),
      ChoiceRow(
        label: I18n.t('auth.occupation'),
        value: _occupation,
        error: _choiceError != null && _gender != null ? _choiceError : errors['occupation'],
        enabled: enabled,
        options: [
          ('mahasiswa', I18n.t('auth.occupationStudent')),
          ('karyawan', I18n.t('auth.occupationEmployee')),
          ('wirausaha', I18n.t('auth.occupationEntrepreneur')),
        ],
        onChanged: (value) => setState(() {
          _occupation = value;
          _choiceError = null;
        }),
      ),
      const SizedBox(height: 16),
      Text(I18n.t('auth.emergencyTitle'), style: AppFonts.title(14, weight: FontWeight.w700)),
      const SizedBox(height: 8),
      AuthField(
        controller: _emergencyName,
        label: I18n.t('auth.emergencyName'),
        icon: Icons.family_restroom_outlined,
        validator: (value) =>
            Validators.textLength(value, I18n.t('auth.emergencyName'), min: 2, max: 100),
        serverError: errors['emergency_contact_name'],
        enabled: enabled,
        textInputAction: TextInputAction.done,
        onSubmitted: _next,
      ),
    ];
  }

  List<Widget> _photoFields(AuthProvider auth, Map<String, String> errors) {
    final enabled = !auth.isSubmitting;
    return [
      // Pemilik tidak melewati halaman identitas, jadi password-nya
      // ditampilkan di sini. Penyewa sudah mengisinya di halaman sebelumnya.
      if (!_isTenant) ...[
        AuthField(
          controller: _password,
          label: I18n.t('auth.password'),
          hint: I18n.t('auth.passwordLongHint'),
          icon: Icons.lock_outline,
          obscureText: _obscure,
          onToggleObscure: () => setState(() => _obscure = !_obscure),
          validator: Validators.password,
          serverError: errors['password'],
          enabled: enabled,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 14),
      ],
      if (_isTenant) ...[
        AuthField(
          controller: _emergencyRelation,
          label: I18n.t('auth.emergencyRelation'),
          hint: I18n.t('auth.emergencyRelationHint'),
          icon: Icons.people_outline,
          validator: (value) =>
              Validators.textLength(value, I18n.t('auth.emergencyRelation'), min: 2, max: 50),
          serverError: errors['emergency_contact_relation'],
          enabled: enabled,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 8),
        AuthField(
          controller: _emergencyPhone,
          label: I18n.t('auth.emergencyPhone'),
          hint: '+6281234567890',
          icon: Icons.phone_in_talk_outlined,
          keyboardType: TextInputType.phone,
          maxLength: 15,
          validator: Validators.phoneNumberRequired,
          serverError: errors['emergency_contact_phone'],
          enabled: enabled,
        ),
        const SizedBox(height: 16),
      ],
      Text(I18n.t('auth.ktpTitle'), style: AppFonts.title(14, weight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(I18n.t('auth.ktpHint'), style: AppFonts.label(11.5, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      ImagePickerField(
        label: I18n.t('auth.ktpPhoto'),
        enabled: enabled,
        onPicked: (files) => setState(() {
          _ktp = files.isEmpty ? null : files.first;
          _photoError = null;
        }),
      ),
      const SizedBox(height: 10),
      ImagePickerField(
        label: I18n.t('auth.ktpSelfie'),
        enabled: enabled,
        onPicked: (files) => setState(() {
          _selfie = files.isEmpty ? null : files.first;
          _photoError = null;
        }),
      ),
      if (_photoError != null) ...[
        const SizedBox(height: 6),
        Text(
          _photoError!,
          style: AppFonts.label(11, weight: FontWeight.w600, color: AppColors.dangerText),
        ),
      ],
    ];
  }
}

/// Penanda halaman: teks "Langkah X dari Y" dan batang kemajuan.
class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.page, required this.total});

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var index = 0; index < total; index++) ...[
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: index <= page ? AppColors.ink : AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              if (index != total - 1) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          I18n.t('auth.stepOf', {'current': '${page + 1}', 'total': '$total'}),
          style: AppFonts.label(11, weight: FontWeight.w600, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            I18n.t('auth.registerAs'),
            style: AppFonts.label(10.5, weight: FontWeight.w500, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _RoleOption(
                label: I18n.t('auth.tenant'),
                description: I18n.t('auth.tenantDesc'),
                icon: Icons.person_outline,
                selected: value == 'tenant',
                onTap: () => onChanged('tenant'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _RoleOption(
                label: I18n.t('auth.owner'),
                description: I18n.t('auth.ownerDesc'),
                icon: Icons.storefront_outlined,
                selected: value == 'owner',
                onTap: () => onChanged('owner'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.label,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.paperSoft : AppColors.paper,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? AppColors.ink : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.label(12, weight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.label(
                      10,
                      weight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
