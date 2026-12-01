import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../widgets/image_picker_field.dart';
import 'auth_field.dart';

/// Data yang dikumpulkan pada tahap identitas registrasi.
class RegisterIdentityValue {
  const RegisterIdentityValue({
    required this.ktp,
    required this.selfie,
    this.gender,
    this.occupation,
    this.emergencyName,
    this.emergencyRelation,
    this.emergencyPhone,
  });

  final XFile ktp;
  final XFile selfie;
  final String? gender;
  final String? occupation;
  final String? emergencyName;
  final String? emergencyRelation;
  final String? emergencyPhone;
}

/// Tahap kedua registrasi: identitas penyewa dan foto KTP.
///
/// Pemilik hanya perlu foto KTP; jenis kelamin, pekerjaan, dan kontak darurat
/// hanya diminta untuk penyewa karena dipakai saat check-in.
class RegisterIdentity extends StatefulWidget {
  const RegisterIdentity({
    super.key,
    required this.isTenant,
    required this.submitting,
    required this.serverErrors,
    required this.onSubmit,
    required this.onBack,
    this.initial,
  });

  final bool isTenant;
  final bool submitting;
  final Map<String, String> serverErrors;
  final ValueChanged<RegisterIdentityValue> onSubmit;
  final VoidCallback onBack;

  /// Isian sebelumnya, dipakai lagi bila tahap pertama harus diulang
  /// (misalnya email sudah terpakai) supaya foto tidak perlu dipilih ulang.
  final RegisterIdentityValue? initial;

  @override
  State<RegisterIdentity> createState() => _RegisterIdentityState();
}

class _RegisterIdentityState extends State<RegisterIdentity> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emergencyName;
  late final TextEditingController _emergencyRelation;
  late final TextEditingController _emergencyPhone;

  String? _gender;
  String? _occupation;
  XFile? _ktp;
  XFile? _selfie;
  String? _choiceError;
  String? _ktpError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _emergencyName = TextEditingController(text: initial?.emergencyName ?? '');
    _emergencyRelation = TextEditingController(text: initial?.emergencyRelation ?? '');
    _emergencyPhone = TextEditingController(text: initial?.emergencyPhone ?? '+62');
    _gender = initial?.gender;
    _occupation = initial?.occupation;
    _ktp = initial?.ktp;
    _selfie = initial?.selfie;
  }

  @override
  void dispose() {
    _emergencyName.dispose();
    _emergencyRelation.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  void _submit() {
    final formValid = _formKey.currentState?.validate() ?? false;

    String? choiceError;
    if (widget.isTenant) {
      if (_gender == null) {
        choiceError = I18n.t('auth.genderRequired');
      } else if (_occupation == null) {
        choiceError = I18n.t('auth.occupationRequired');
      }
    }
    final photosMissing = _ktp == null || _selfie == null;

    setState(() {
      _choiceError = choiceError;
      _ktpError = photosMissing ? I18n.t('auth.ktpRequired') : null;
    });
    if (!formValid || choiceError != null || photosMissing) return;

    widget.onSubmit(
      RegisterIdentityValue(
        ktp: _ktp!,
        selfie: _selfie!,
        gender: _gender,
        occupation: _occupation,
        emergencyName: _emergencyName.text.trim(),
        emergencyRelation: _emergencyRelation.text.trim(),
        emergencyPhone: _emergencyPhone.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errors = widget.serverErrors;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            I18n.t('auth.stepVerify'),
            style: AppFonts.label(11, weight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          if (widget.isTenant) ...[
            _ChoiceRow(
              label: I18n.t('auth.gender'),
              value: _gender,
              error: _choiceError != null && _gender == null ? _choiceError : errors['gender'],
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
            _ChoiceRow(
              label: I18n.t('auth.occupation'),
              value: _occupation,
              error: _choiceError != null && _gender != null
                  ? _choiceError
                  : errors['occupation'],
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
            const SizedBox(height: 18),
            Text(
              I18n.t('auth.emergencyTitle'),
              style: AppFonts.title(14, weight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              I18n.t('auth.emergencyDesc'),
              style: AppFonts.label(11.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            AuthField(
              controller: _emergencyName,
              label: I18n.t('auth.emergencyName'),
              icon: Icons.family_restroom_outlined,
              validator: (value) =>
                  Validators.textLength(value, I18n.t('auth.emergencyName'), min: 2, max: 100),
              serverError: errors['emergency_contact_name'],
              enabled: !widget.submitting,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 8),
            AuthField(
              controller: _emergencyRelation,
              label: I18n.t('auth.emergencyRelation'),
              hint: I18n.t('auth.emergencyRelationHint'),
              icon: Icons.people_outline,
              validator: (value) =>
                  Validators.textLength(value, I18n.t('auth.emergencyRelation'), min: 2, max: 50),
              serverError: errors['emergency_contact_relation'],
              enabled: !widget.submitting,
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
              enabled: !widget.submitting,
            ),
          ],
          const SizedBox(height: 18),
          Text(I18n.t('auth.ktpTitle'), style: AppFonts.title(14, weight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            I18n.t('auth.ktpHint'),
            style: AppFonts.label(11.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          ImagePickerField(
            label: I18n.t('auth.ktpPhoto'),
            enabled: !widget.submitting,
            onPicked: (files) => setState(() {
              _ktp = files.isEmpty ? null : files.first;
              _ktpError = null;
            }),
          ),
          const SizedBox(height: 10),
          ImagePickerField(
            label: I18n.t('auth.ktpSelfie'),
            enabled: !widget.submitting,
            onPicked: (files) => setState(() {
              _selfie = files.isEmpty ? null : files.first;
              _ktpError = null;
            }),
          ),
          if (_ktpError != null) ...[
            const SizedBox(height: 5),
            Text(
              _ktpError!,
              style: AppFonts.label(11, weight: FontWeight.w600, color: AppColors.dangerText),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.submitting ? null : widget.onBack,
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: Text(I18n.t('auth.backStep')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: widget.submitting ? null : _submit,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: widget.submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : Text(I18n.t('auth.tabRegister')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Baris pilihan tunggal bergaya chip, dipakai untuk jenis kelamin dan
/// pekerjaan. Pesan kesalahan ditulis di luar kotak seperti AuthField.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.error,
  });

  final String label;
  final String? value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            label,
            style: AppFonts.label(10.5, weight: FontWeight.w500, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final option in options) ...[
              Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(option.$1),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: value == option.$1 ? AppColors.paperSoft : AppColors.paper,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: value == option.$1 ? AppColors.ink : AppColors.border,
                        width: value == option.$1 ? 1.6 : 1,
                      ),
                    ),
                    child: Text(
                      option.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.label(
                        12,
                        weight: value == option.$1 ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              if (option != options.last) const SizedBox(width: 8),
            ],
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 5, 4, 0),
            child: Text(
              error!,
              style: AppFonts.label(11, weight: FontWeight.w500, color: AppColors.dangerText),
            ),
          ),
      ],
    );
  }
}
