import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../tokens/app_motion.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

/// Standard labeled text input with inline error & helper feedback.
class AppTextInput extends StatefulWidget {
  const AppTextInput({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.autofillHints,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  @override
  State<AppTextInput> createState() => _AppTextInputState();
}

class _AppTextInputState extends State<AppTextInput> {
  late FocusNode _focusNode;
  bool _ownsNode = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
    } else {
      _focusNode = FocusNode();
      _ownsNode = true;
    }
    _focused = _focusNode.hasFocus;
    _focusNode.addListener(_handleFocus);
  }

  @override
  void didUpdateWidget(covariant AppTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleFocus);
      if (_ownsNode) _focusNode.dispose();
      if (widget.focusNode != null) {
        _focusNode = widget.focusNode!;
        _ownsNode = false;
      } else {
        _focusNode = FocusNode();
        _ownsNode = true;
      }
      _focused = _focusNode.hasFocus;
      _focusNode.addListener(_handleFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocus);
    if (_ownsNode) _focusNode.dispose();
    super.dispose();
  }

  void _handleFocus() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final bool hasError =
        widget.errorText != null && widget.errorText!.trim().isNotEmpty;

    final Color borderColor = hasError
        ? c.error
        : (_focused ? c.primary : c.border);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          widget.label,
          style: t.labelStrong.copyWith(
            fontSize: 13,
            color: hasError ? c.error : c.primaryText,
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.micro),
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
          decoration: BoxDecoration(
            color: widget.enabled ? c.surface : c.background,
            borderRadius: AppRadius.inputRadius,
            border: Border.all(
              color: borderColor,
              width: (_focused || hasError) ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: <Widget>[
              if (widget.prefixIcon != null) ...<Widget>[
                ExcludeSemantics(
                  child: Icon(
                    widget.prefixIcon,
                    size: 19,
                    color: _focused ? c.primary : c.secondaryText,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  autofillHints: widget.autofillHints,
                  style: t.bodyLarge,
                  cursorColor: c.primary,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: widget.hintText,
                    hintStyle: t.bodyLarge.copyWith(color: c.mutedText),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s12,
                    ),
                  ),
                ),
              ),
              if (widget.suffix != null) widget.suffix!,
            ],
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(Icons.error_outline_rounded, size: 15, color: c.error),
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Text(
                  widget.errorText!,
                  style: t.supportingText.copyWith(color: c.error),
                ),
              ),
            ],
          ),
        ] else if (widget.helperText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Text(widget.helperText!, style: t.supportingText),
        ],
      ],
    );
  }
}

/// Password input with built-in visibility toggle.
class AppPasswordInput extends StatefulWidget {
  const AppPasswordInput({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.errorText,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPasswordInput> createState() => _AppPasswordInputState();
}

class _AppPasswordInputState extends State<AppPasswordInput> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppTextInput(
      label: widget.label,
      controller: widget.controller,
      hintText: widget.hintText,
      errorText: widget.errorText,
      obscureText: _obscure,
      prefixIcon: Icons.lock_outline_rounded,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      autofillHints: const <String>[AutofillHints.password],
      suffix: IconButton(
        tooltip: _obscure ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 20,
          color: c.secondaryText,
        ),
      ),
    );
  }
}

/// Clean search field with clear button.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;

    return Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.inputRadius,
        border: Border.all(color: c.border, width: 1),
      ),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: Icon(Icons.search_rounded, size: 20, color: c.secondaryText),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: t.bodyMedium.copyWith(color: c.primaryText),
              cursorColor: c.primary,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hintText,
                hintStyle: t.bodyMedium.copyWith(color: c.mutedText),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.s12,
                ),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              onPressed: () {
                controller.clear();
                onChanged('');
                onClear?.call();
              },
              icon: Icon(Icons.close_rounded, size: 18, color: c.secondaryText),
            ),
        ],
      ),
    );
  }
}
