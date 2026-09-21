// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FormInputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ThemeData theme;
  final IconData icon;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? suffixText;
  final List<TextInputFormatter>? inputFormatters;
  final bool hasError;

  const FormInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.theme,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
    this.onTap,
    this.suffixText,
    this.inputFormatters,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: colors.surface.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasError
                ? colors.error.withOpacity(0.7)
                : Colors.black.withOpacity(0.06),
            width: hasError ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: hasError ? colors.error : colors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: keyboardType,
                textCapitalization: textCapitalization,
                readOnly: readOnly,
                onTap: onTap,
                inputFormatters: inputFormatters,
                decoration: InputDecoration(
                  labelText: label,
                  suffixText: suffixText,
                  suffixStyle: TextStyle(
                    color: colors.onSurface.withOpacity(0.5),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  labelStyle: TextStyle(
                    color: hasError
                        ? colors.error
                        : theme.textTheme.bodyMedium?.color,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
