import 'package:flutter/material.dart';

import '../tokens/tb_spacing.dart';
import '../tokens/tb_typography.dart';

/// Campo de texto com rótulo acima, no padrão dos formulários do app.
class TBTextField extends StatelessWidget {
  const TBTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.prefixIcon,
    this.onChanged,
    this.textInputAction,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType? keyboardType;
  final int maxLines;
  final IconData? prefixIcon;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TBTypography.subtitle.copyWith(fontSize: 14)),
        const SizedBox(height: TBSpacing.xxs),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscure,
          keyboardType: keyboardType,
          maxLines: obscure ? 1 : maxLines,
          onChanged: onChanged,
          textInputAction: textInputAction,
          style: TBTypography.bodyText,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
          ),
        ),
      ],
    );
  }
}
