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
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: widget.placeholder,
              filled: true,
              fillColor: AppTheme.background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError
                      ? AppTheme.danger.withValues(alpha: 0.6)
                      : AppTheme.primaryMuted.withValues(alpha: 0.4),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError
                      ? AppTheme.danger.withValues(alpha: 0.6)
                      : AppTheme.primaryMuted.withValues(alpha: 0.4),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError ? AppTheme.danger : AppTheme.primary,
                  width: 2,
                ),
              ),
              suffixIcon: widget.obscureText
                  ? IconButton(
                      icon: Icon(
                        _visible ? Icons.visibility : Icons.visibility_off,
                        color: AppTheme.textMuted,
                      ),
                      onPressed: () => setState(() => _visible = !_visible),
                    )
                  : null,
            ),
          ),
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 6),
              child: Text(
                widget.error!,
                style: TextStyle(
                  color: AppTheme.danger.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
