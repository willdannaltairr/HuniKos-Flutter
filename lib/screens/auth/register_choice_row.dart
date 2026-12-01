import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Baris pilihan tunggal bergaya chip untuk jenis kelamin dan pekerjaan.
///
/// Pesan kesalahan sengaja ditulis di luar kotak, sama seperti AuthField,
/// supaya kotak tidak ikut memanjang saat validasi muncul.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.error,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;
  final String? error;
  final bool enabled;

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
                  onTap: enabled ? () => onChanged(option.$1) : null,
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
