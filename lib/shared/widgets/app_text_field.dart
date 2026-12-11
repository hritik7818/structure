import 'package:flutter/material.dart';
import 'package:stucture/core/utils/validators.dart';

enum _AppTextFieldKind { plain, email, password, phone }

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
  }) : _kind = _AppTextFieldKind.plain;

  const AppTextField.email({
    super.key,
    this.controller,
    this.label = 'Email',
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.autofillHints = const [AutofillHints.email],
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    this.readOnly = false,
  }) : _kind = _AppTextFieldKind.email,
       keyboardType = TextInputType.emailAddress,
       maxLines = 1;

  const AppTextField.password({
    super.key,
    this.controller,
    this.label = 'Password',
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.textInputAction = TextInputAction.done,
    this.autofillHints = const [AutofillHints.password],
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    this.readOnly = false,
  }) : _kind = _AppTextFieldKind.password,
       keyboardType = TextInputType.visiblePassword,
       maxLines = 1;

  const AppTextField.phone({
    super.key,
    this.controller,
    this.label = 'Phone Number',
    this.hintText = '+919876543210',
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.autofillHints = const [AutofillHints.telephoneNumber],
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    this.readOnly = false,
  }) : _kind = _AppTextFieldKind.phone,
       keyboardType = TextInputType.phone,
       maxLines = 1;

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final _AppTextFieldKind _kind;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText = widget._kind == _AppTextFieldKind.password;

  String? Function(String?)? get _effectiveValidator {
    if (widget.validator != null) return widget.validator;
    return switch (widget._kind) {
      _AppTextFieldKind.email => Validators.email,
      _AppTextFieldKind.password => (value) => Validators.minLength(value, 6),
      _AppTextFieldKind.phone => Validators.phoneNumber,
      _AppTextFieldKind.plain => null,
    };
  }

  Widget? get _effectiveSuffixIcon {
    if (widget.suffixIcon != null) return widget.suffixIcon;
    if (widget._kind != _AppTextFieldKind.password) return null;

    return IconButton(
      onPressed: () => setState(() => _obscureText = !_obscureText),
      tooltip: _obscureText ? 'Show password' : 'Hide password',
      icon: Icon(
        _obscureText
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      obscureText: _obscureText,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: _obscureText ? 1 : widget.maxLines,
      validator: _effectiveValidator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon != null ? Icon(widget.prefixIcon) : null,
        suffixIcon: _effectiveSuffixIcon,
      ),
    );
  }
}
