// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final bool obscure;
  final IconData? prefixIcon;
  final String? Function(String?)? validator;
  final bool autovalidate;
  final TextInputType? textInputType;
  final int maxLines;
  final bool readOnly;
  final Widget? suffixIcon;
  final int? maxLength;

  const CustomTextFormField({
    required this.controller,
    required this.labelText,
    required this.obscure,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.autovalidate = false,
    this.textInputType,
    this.hintText = "",
    this.maxLines = 1,
    this.readOnly = false,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseDecoration = Theme.of(context).inputDecorationTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          readOnly: readOnly,
          keyboardType: textInputType,
          autovalidateMode: autovalidate
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          obscureText: obscure,
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hintText.isEmpty ? null : hintText,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: scheme.primary.withOpacity(0.85))
                : null,
            suffixIcon: suffixIcon,
          ).applyDefaults(baseDecoration),
          validator: validator,
        ),
      ],
    );
  }
}
