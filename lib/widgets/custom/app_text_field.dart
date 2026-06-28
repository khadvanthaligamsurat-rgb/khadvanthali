import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';

class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final bool isPassword;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool isEnabled;
  final int? maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.isPassword = false,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.isEnabled = true,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscureText = true;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            widget.label,
            style: AppTextStyles.eyebrow(context.clrInk3),
          ),
        ),
        Focus(
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppRadii.input,
              boxShadow: [
                if (_isFocused)
                  BoxShadow(
                    color: AppColors.saffron500.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: TextFormField(
              controller: widget.controller,
              obscureText: widget.isPassword ? _obscureText : false,
              validator: widget.validator,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              enabled: widget.isEnabled,
              maxLines: widget.maxLines,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              inputFormatters: widget.inputFormatters,
              style: AppTextStyles.bodyLarge(context.clrInk),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: AppTextStyles.bodyLarge(context.clrInk4),
                prefixIcon: widget.prefixIcon != null
                    ? Icon(widget.prefixIcon,
                        color: _isFocused ? AppColors.saffron500 : context.clrInk3,
                        size: 20)
                    : null,
                prefix: widget.prefix,
                suffix: widget.suffix,
                suffixIcon: widget.isPassword
                    ? IconButton(
                        icon: Icon(
                          _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: context.clrInk3,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscureText = !_obscureText),
                      )
                    : widget.suffixIcon,
                filled: true,
                fillColor: _isFocused ? context.clrPaper : context.clrSand50,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: BorderSide(color: context.clrBorder, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: const BorderSide(color: AppColors.saffron500, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: const BorderSide(color: AppColors.sindoor, width: 1.5),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: const BorderSide(color: AppColors.sindoor, width: 2),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
