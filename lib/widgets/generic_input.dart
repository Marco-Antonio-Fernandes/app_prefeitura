import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class GenericInput extends StatefulWidget {
  const GenericInput({
    super.key,
    required this.label,
    required this.controller,
    this.placeholder,
    this.obscureText = false,
    this.error,
    this.isRequired = false,
    this.keyboardType,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final String? placeholder;
  final bool obscureText;
  final String? error;
  final bool isRequired;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<GenericInput> createState() => _GenericInputState();
}

class _GenericInputState extends State<GenericInput> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null && widget.error!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text.rich(
              TextSpan(
                text: widget.label,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                children: widget.isRequired
                    ? [
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(color: AppTheme.primary),
                        ),
                      ]
                    : [],
              ),
            ),
          ),
          TextField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            obscureText: widget.obscureText && !_visible,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
            ),
            cursorColor: AppTheme.primary,
            decoration: InputDecoration(
              hintText: widget.placeholder,
              errorText: hasError ? widget.error : null,
              errorStyle: const TextStyle(
                color: AppTheme.errorText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              hintStyle: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
              filled: true,
              fillColor: hasError
                  ? AppTheme.danger.withValues(alpha: 0.08)
                  : AppTheme.inputFill,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError
                      ? AppTheme.errorText
                      : AppTheme.primaryMuted.withValues(alpha: 0.4),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError
                      ? AppTheme.errorText
                      : AppTheme.primaryMuted.withValues(alpha: 0.4),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError ? AppTheme.errorText : AppTheme.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppTheme.errorText,
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppTheme.errorText,
                  width: 2,
                ),
              ),
              suffixIcon: widget.obscureText
                  ? IconButton(
                      icon: Icon(
                        _visible ? Icons.visibility : Icons.visibility_off,
                        color: AppTheme.textSecondary,
                      ),
                      onPressed: () => setState(() => _visible = !_visible),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
