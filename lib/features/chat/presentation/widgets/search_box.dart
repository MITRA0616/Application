import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mitra/features/chat/presentation/widgets/mic_button.dart';

class SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isTyping;
  final bool showSendButton;
  final bool isListening;
  final bool isSpeaking;
  final bool isVoiceMode;
  final Animation<double> sendBtnScaleAnimation;
  final Animation<double> sendBtnOpacityAnimation;
  final VoidCallback onSend;
  final VoidCallback onStopTyping;
  final VoidCallback onToggleVoiceInput;
  final VoidCallback onToggleVoiceMode;

  const SearchBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isTyping,
    required this.showSendButton,
    required this.isListening,
    required this.isSpeaking,
    required this.isVoiceMode,
    required this.sendBtnScaleAnimation,
    required this.sendBtnOpacityAnimation,
    required this.onSend,
    required this.onStopTyping,
    required this.onToggleVoiceInput,
    required this.onToggleVoiceMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Status pill (listening / speaking) ─────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          ),
          child: isListening
              ? _GlassPill(
                  key: const ValueKey('listen_pill'),
                  icon: Icons.mic_rounded,
                  color: const Color(0xFFFF5252),
                  child: const _AnimatedDots(label: 'Listening'),
                )
              : isSpeaking
                  ? _GlassPill(
                      key: const ValueKey('speak_pill'),
                      icon: Icons.volume_up_rounded,
                      color: const Color(0xFF69F0AE),
                      child: const Text(
                        'Mitra is speaking…',
                        style: TextStyle(
                          color: Color(0xFF69F0AE),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no_pill')),
        ),

        // ── Input bar ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isListening
                        ? [
                            const Color(0xFFFF5252).withValues(alpha: 0.10),
                            const Color(0xFFFF5252).withValues(alpha: 0.05),
                          ]
                        : isVoiceMode
                            ? [
                                Colors.deepPurpleAccent.withValues(alpha: 0.10),
                                Colors.deepPurpleAccent.withValues(alpha: 0.05),
                              ]
                            : [
                                Colors.white.withValues(alpha: 0.08),
                                Colors.white.withValues(alpha: 0.04),
                              ],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: isListening
                        ? const Color(0xFFFF5252).withValues(alpha: 0.35)
                        : isVoiceMode
                            ? Colors.deepPurpleAccent.withValues(alpha: 0.30)
                            : Colors.white.withValues(alpha: 0.12),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    // ── Text field ───────────────────────
                    Expanded(
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        onSubmitted: (_) => onSend(),
                        enabled: !isListening,
                        style: const TextStyle(color: Colors.white, fontSize: 15.5),
                        decoration: InputDecoration(
                          hintText: isListening
                              ? 'Listening…'
                              : isSpeaking
                                  ? 'Speaking…'
                                  : 'Ask anything',
                          hintStyle: TextStyle(
                            color: isListening
                                ? const Color(0xFFFF8A80)
                                : Colors.white.withValues(alpha: 0.4),
                            fontSize: 15.5,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),

                    // ── Stop typing button ───────────────
                    if (isTyping)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _GlassIconButton(
                          icon: Icons.stop_rounded,
                          color: Colors.white,
                          fillColor: Colors.white.withValues(alpha: 0.15),
                          onTap: onStopTyping,
                        ),
                      ),

                    // ── Send button ──────────────────────
                    if (showSendButton && !isListening)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FadeTransition(
                          opacity: sendBtnOpacityAnimation,
                          child: ScaleTransition(
                            scale: sendBtnScaleAnimation,
                            child: _GlassIconButton(
                              icon: Icons.arrow_upward_rounded,
                              color: Colors.black,
                              fillColor: Colors.white.withValues(alpha: 0.9),
                              onTap: onSend,
                            ),
                          ),
                        ),
                      ),

                    // ── Mic + Voice Mode buttons ─────────
                    if (!showSendButton || isListening) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 2, left: 4),
                        child: MicButton(
                          isListening: isListening,
                          isSpeaking: isSpeaking,
                          onTap: onToggleVoiceInput,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _VoiceModeToggle(
                          isActive: isVoiceMode,
                          onTap: onToggleVoiceMode,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// Glass sub-widgets
// ─────────────────────────────────────────────────────────

/// Frosted floating pill indicator (listening / speaking).
class _GlassPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Widget child;

  const _GlassPill({
    super.key,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 14),
                const SizedBox(width: 6),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated dots: "Listening.", "Listening..", "Listening..."
class _AnimatedDots extends StatefulWidget {
  final String label;
  const _AnimatedDots({required this.label});

  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _dots = 1;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          setState(() => _dots = (_dots % 3) + 1);
          _ctrl.forward(from: 0);
        }
      });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${widget.label}${'.' * _dots}',
      style: const TextStyle(
        color: Color(0xFFFF8A80),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// Small glass circle button (stop, send).
class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color fillColor;
  final VoidCallback onTap;

  const _GlassIconButton({
    required this.icon,
    required this.color,
    required this.fillColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Voice Mode toggle — frosted glass with purple aura.
class _VoiceModeToggle extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _VoiceModeToggle({required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.deepPurpleAccent.withValues(alpha: 0.25),
                        Colors.purpleAccent.withValues(alpha: 0.15),
                      ],
                    )
                  : null,
              color: isActive ? null : Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isActive
                    ? Colors.deepPurpleAccent.withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.10),
                width: 1.2,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: Colors.deepPurpleAccent.withValues(alpha: 0.25),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                isActive ? Icons.hearing_rounded : Icons.hearing_disabled_rounded,
                key: ValueKey(isActive),
                color: isActive
                    ? Colors.deepPurpleAccent
                    : Colors.white.withValues(alpha: 0.4),
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
