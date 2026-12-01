import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/i18n.dart';
import '../../core/role_home.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/feedback.dart';
import 'auth_field.dart';
import 'auth_shell.dart';
import 'register_identity_step.dart';

/// Pendaftaran dua tahap: data akun lebih dulu, lalu identitas dan foto KTP.
///
/// Akun baru dibuat setelah tahap kedua diisi, supaya data identitas ikut
/// terkirim dalam satu request registrasi. Foto KTP menyusul lewat request
/// multipart karena berkas tidak bisa dikirim sebagai JSON.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController(text: '+62');
  final _password = TextEditingController();
  bool _obscure = true;
  String _role = 'tenant';
  bool _stepTwo = false;

  /// Isian identitas terakhir, supaya tidak perlu diulang saat pengguna
  /// kembali ke tahap satu karena email sudah terpakai.
  RegisterIdentityValue? _identity;

  bool get _isTenant => _role == 'tenant';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Tahap pertama hanya memeriksa isian lalu pindah ke tahap identitas;
  /// akun baru dibuat setelah tahap kedua lengkap.
  Future<void> _toIdentity() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _stepTwo = true);
  }

  Future<void> _finish(RegisterIdentityValue identity) async {
    final auth = context.read<AuthProvider>();
    _identity = identity;

    // Akun baru dibuat di sini, bukan di tahap pertama, supaya data identitas
    // ikut terkirim dalam satu request registrasi.
    final registered = await auth.register(
      fullName: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      role: _role,
      phoneNumber: _phone.text.trim(),
      gender: identity.gender,
      occupation: identity.occupation,
      emergencyContactName: identity.emergencyName,
      emergencyContactRelation: identity.emergencyRelation,
      emergencyContactPhone: identity.emergencyPhone,
    );

    if (!mounted) return;
    if (!registered) {
      // Gagal membuat akun berarti kembali ke tahap pertama; pesan server
      // ditampilkan di bawah field yang bersangkutan.
      setState(() => _stepTwo = false);
      return;
    }

    final uploaded = await auth.uploadKtp(identity.ktp, identity.selfie);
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

    return AuthShell(
      title: I18n.t('auth.registerTitle'),
      subtitle: I18n.t('auth.registerSubtitle'),
      backTo: '/login',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthTabs(isRegister: true),
          const SizedBox(height: 12),
          if (_stepTwo)
            RegisterIdentity(
              isTenant: _isTenant,
              submitting: auth.isSubmitting,
              serverErrors: auth.fieldErrors,
              onSubmit: _finish,
              initial: _identity,
              onBack: () => setState(() => _stepTwo = false),
            )
          else
            _AccountForm(
              formKey: _formKey,
              name: _name,
              email: _email,
              phone: _phone,
              password: _password,
              obscure: _obscure,
              role: _role,
              submitting: auth.isSubmitting,
              serverErrors: auth.fieldErrors,
              generalError: auth.fieldErrors.isEmpty ? auth.error : null,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              onRoleChanged: (value) => setState(() => _role = value),
              onNext: _toIdentity,
            ),
        ],
      ),
    );
  }
}

/// Tahap pertama: data akun dasar.
class _AccountForm extends StatelessWidget {
  const _AccountForm({
    required this.formKey,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.obscure,
    required this.role,
    required this.submitting,
    required this.serverErrors,
    required this.onToggleObscure,
    required this.onRoleChanged,
    required this.onNext,
    this.generalError,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController phone;
  final TextEditingController password;
  final bool obscure;
  final String role;
  final bool submitting;
  final Map<String, String> serverErrors;
  final String? generalError;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onRoleChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RoleSelector(
            value: role,
            onChanged: onRoleChanged,
          ),
          if (serverErrors['role'] != null) ...[
            const SizedBox(height: 5),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                serverErrors['role']!,
                style: AppFonts.label(11, weight: FontWeight.w600, color: AppColors.dangerText),
              ),
            ),
          ],
          const SizedBox(height: 10),
          AuthField(
            controller: name,
            label: I18n.t('auth.fullName'),
            hint: I18n.t('auth.nameHint'),
            icon: Icons.person_outline,
            validator: Validators.fullName,
            serverError: serverErrors['full_name'],
            enabled: !submitting,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 8),
          AuthField(
            controller: email,
            label: I18n.t('auth.email'),
            hint: 'nama@email.com',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
            serverError: serverErrors['email'],
            enabled: !submitting,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 8),
          AuthField(
            controller: phone,
            label: I18n.t('auth.phone'),
            hint: '+6281234567890',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            maxLength: 15,
            validator: Validators.phoneNumberRequired,
            serverError: serverErrors['phone_number'],
            enabled: !submitting,
          ),
          const SizedBox(height: 8),
          AuthField(
            controller: password,
            label: I18n.t('auth.password'),
            hint: I18n.t('auth.passwordLongHint'),
            icon: Icons.lock_outline,
            obscureText: obscure,
            onToggleObscure: onToggleObscure,
            validator: Validators.password,
            serverError: serverErrors['password'],
            enabled: !submitting,
            textInputAction: TextInputAction.done,
            onSubmitted: onNext,
          ),
          if (generalError != null) ...[
            const SizedBox(height: 8),
            Text(
              generalError!,
              style: AppFonts.label(12, weight: FontWeight.w600, color: AppColors.dangerText),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: submitting ? null : onNext,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: Text(I18n.t('auth.next')),
          ),
        ],
      ),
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
