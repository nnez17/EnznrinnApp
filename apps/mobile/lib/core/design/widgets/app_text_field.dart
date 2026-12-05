import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';

/// Design-system text field built on [CupertinoTextField] so the native text
/// editing behaviour (selection handles, magnifier) is preserved.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.placeholder,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.autofocus = false,
    this.error,
    this.prefixIcon,
    this.suffix,
    this.textAlignVertical,
    this.enabled = true,
    this.formatThousands = false,
    this.semanticLabel,
  });

  final String? label;
  final String? placeholder;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final int? minLines;
  final bool autofocus;
  final String? error;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextAlignVertical? textAlignVertical;
  final bool enabled;

  /// Live thousand-separator formatting for rupiah inputs.
  final bool formatThousands;
  final String? semanticLabel;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController(text: widget.initialValue);
  final FocusNode _focus = FocusNode();
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    if (!widget.formatThousands) {
      widget.onChanged?.call(value);
      return;
    }
    final formatted = formatNumberInput(value);
    if (formatted != value) {
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    widget.onChanged?.call(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final hasError = widget.error != null;
    final focused = _focus.hasFocus;
    final borderColor = hasError
        ? colors.error
        : focused
            ? colors.primary
            : colors.border;

    final field = CupertinoTextField(
      controller: _controller,
      focusNode: _focus,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      textAlignVertical: widget.textAlignVertical ?? TextAlignVertical.center,
      onChanged: _handleChanged,
      placeholder: widget.placeholder,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: widget.maxLines > 1 ? AppSpacing.md : 14,
      ),
      cursorColor: colors.primary,
      style: AppTypography.body.copyWith(
        color: widget.enabled ? colors.textPrimary : colors.textSecondary,
      ),
      placeholderStyle: AppTypography.body.copyWith(
        color: colors.textTertiary,
      ),
      prefix: widget.prefixIcon == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md, right: 2),
              child: Icon(
                widget.prefixIcon,
                size: 20,
                color: hasError ? colors.error : colors.textTertiary,
              ),
            ),
      suffix: widget.suffix == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: widget.suffix,
            ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumAll,
        border: Border.all(
          color: borderColor,
          width: focused || hasError ? 1.4 : 1,
        ),
      ),
      inputFormatters: widget.formatThousands
          ? [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
            ]
          : null,
    );

    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      textField: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null) ...[
            Text(widget.label!, style: theme.label),
            const SizedBox(height: 6),
          ],
          field,
          if (widget.error != null) ...[
            const SizedBox(height: 5),
            Text(
              widget.error!,
              style: AppTypography.footnote.copyWith(color: colors.error),
            ),
          ],
        ],
      ),
    );
  }
}
