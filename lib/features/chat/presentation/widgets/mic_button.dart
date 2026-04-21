import 'dart:ui';
import 'package:flutter/material.dart';

/// Animated microphone button with liquid glass effect.
///   - Idle: frosted glass circle, mic_none icon
///   - Listening: pulsing red aura with glass inner
///   - Speaking: breathing green aura with glass inner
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

class _MicButtonState extends State<MicButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseScale;
  late Animation<double> _pulseOpacity;

  late AnimationController _breathController;
  late Animation<double> _breathScale;

  @override
  void initState() {
    super.initState();

    // Pulse (listening)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.6).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic),
    );
    _pulseOpacity = Tween<double>(begin: 0.45, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic),
    );

    // Breath (speaking)
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _breathScale = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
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
    // Pulse
    if (widget.isListening) {
      _pulseController.repeat();
    } else {
      _pulseController.stop();
      _pulseController.reset();
    }
    // Breath
    if (widget.isSpeaking) {
      _breathController.repeat(reverse: true);
    } else {
      _breathController.stop();
      _breathController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _breathController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // Theme
  // ─────────────────────────────────────────────

  Color get _auraColor {
    if (widget.isListening) return const Color(0xFFFF5252);
    if (widget.isSpeaking) return const Color(0xFF69F0AE);
    return Colors.transparent;
  }

  Color get _glassTint {
    if (widget.isListening) return const Color(0xFFFF5252).withValues(alpha: 0.18);
    if (widget.isSpeaking) return const Color(0xFF69F0AE).withValues(alpha: 0.14);
    return Colors.white.withValues(alpha: 0.06);
  }

  Color get _borderColor {
    if (widget.isListening) return const Color(0xFFFF5252).withValues(alpha: 0.45);
    if (widget.isSpeaking) return const Color(0xFF69F0AE).withValues(alpha: 0.4);
    return Colors.white.withValues(alpha: 0.15);
  }

  IconData get _icon {
    if (widget.isSpeaking) return Icons.volume_up_rounded;
    if (widget.isListening) return Icons.mic_rounded;
    return Icons.mic_none_rounded;
  }

  Color get _iconColor {
    if (widget.isListening) return const Color(0xFFFF8A80);
    if (widget.isSpeaking) return const Color(0xFFB9F6CA);
    return Colors.white.withValues(alpha: 0.7);
  }

  // ─────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: 50,
        height: 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Outer pulse ring (listening) ──────────
            if (widget.isListening)
              AnimatedBuilder(
                animation: _pulseController,
                builder: (_, __) => Transform.scale(
                  scale: _pulseScale.value,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _auraColor.withValues(alpha: _pulseOpacity.value),
                    ),
                  ),
                ),
              ),

            // ── Breathing scale (speaking) ────────────
            AnimatedBuilder(
              animation: _breathController,
              builder: (_, child) => Transform.scale(
                scale: widget.isSpeaking ? _breathScale.value : 1.0,
                child: child,
              ),

              // ── Glass core ──────────────────────────
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _glassTint,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: _borderColor, width: 1.2),
                      boxShadow: (widget.isListening || widget.isSpeaking)
                          ? [
                              BoxShadow(
                                color: _auraColor.withValues(alpha: 0.25),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ]
                          : [],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: Icon(
                        _icon,
                        key: ValueKey(_icon),
                        color: _iconColor,
                        size: 20,
                      ),
                    ),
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
