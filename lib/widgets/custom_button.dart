import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Varian gaya tombol yang tersedia pada aplikasi.
enum CustomButtonVariant { primary, secondary, danger }

/// Tombol reusable dengan dukungan status loading, disabled, dan animasi tekan halus.
class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  bool get _isInteractive => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (!_isInteractive || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.variant == CustomButtonVariant.secondary
                    ? AppTheme.primaryBlue
                    : AppTheme.surfaceWhite,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    final Widget button;
    switch (widget.variant) {
      case CustomButtonVariant.primary:
        button = ElevatedButton(
          onPressed: _isInteractive ? widget.onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: AppTheme.surfaceWhite,
            disabledBackgroundColor: AppTheme.neutralBg,
            disabledForegroundColor: AppTheme.textMuted,
            minimumSize: Size(widget.fullWidth ? double.infinity : 0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          child: child,
        );
      case CustomButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: _isInteractive ? widget.onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primaryBlue,
            disabledForegroundColor: AppTheme.textMuted,
            side: BorderSide(
              color: _isInteractive
                  ? AppTheme.primaryBlue
                  : AppTheme.borderColor,
            ),
            minimumSize: Size(widget.fullWidth ? double.infinity : 0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: child,
        );
      case CustomButtonVariant.danger:
        button = ElevatedButton(
          onPressed: _isInteractive ? widget.onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.dangerText,
            foregroundColor: AppTheme.surfaceWhite,
            disabledBackgroundColor: AppTheme.neutralBg,
            disabledForegroundColor: AppTheme.textMuted,
            minimumSize: Size(widget.fullWidth ? double.infinity : 0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          child: child,
        );
    }

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: button,
      ),
    );
  }
}
