import 'package:flutter/material.dart';
import 'package:mitra/core/theme/opencode_theme.dart';

class MicButton extends StatefulWidget {
  final bool isListening;
  final bool isSpeaking;
  final VoidCallback onTap;

  const MicButton({
    super.key,
    required this.isListening,
    required this.isSpeaking,
    required this.onTap,
  });

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseOpacity;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseOpacity = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _syncAnimations();
  }

  @override
  void didUpdateWidget(MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening != oldWidget.isListening ||
        widget.isSpeaking != oldWidget.isSpeaking) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    if (widget.isListening || widget.isSpeaking) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = widget.isListening
        ? OpenCodeColors.danger
        : widget.isSpeaking
            ? OpenCodeColors.success
            : isDark
                ? OpenCodeColors.surfaceDarkTile2
                : OpenCodeColors.canvasParchment;

    final iconColor = widget.isListening || widget.isSpeaking
        ? Colors.white
        : isDark
            ? OpenCodeColors.onDark
            : OpenCodeColors.ink;

    final borderColor = widget.isListening
        ? OpenCodeColors.danger
        : widget.isSpeaking
            ? OpenCodeColors.success
            : isDark
                ? OpenCodeColors.hairlineDark
                : OpenCodeColors.hairline;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Opacity(
            opacity: (widget.isListening || widget.isSpeaking) ? _pulseOpacity.value : 1.0,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 0.8),
              ),
              child: Icon(
                widget.isListening
                    ? Icons.mic_rounded
                    : widget.isSpeaking
                        ? Icons.volume_up_rounded
                        : Icons.mic_none_rounded,
                size: 20,
                color: iconColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
