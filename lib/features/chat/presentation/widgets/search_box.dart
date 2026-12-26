import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final containerBg = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final hintColor = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Status pill (listening / speaking) ─────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: isListening
              ? _AppleStatusPill(
                  key: const ValueKey('listen_pill'),
                  label: 'Listening...',
                  icon: Icons.mic_rounded,
                  color: OpenCodeColors.danger,
                )
              : isSpeaking
                  ? _AppleStatusPill(
                      key: const ValueKey('speak_pill'),
                      label: 'Mitra is speaking...',
                      icon: Icons.volume_up_rounded,
                      color: OpenCodeColors.success,
                    )
                  : const SizedBox.shrink(key: ValueKey('no_pill')),
        ),

        // ── Apple Pill Search Bar ──────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: containerBg,
              borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
              border: Border.all(
                color: isListening
                    ? OpenCodeColors.danger
                    : isVoiceMode
                        ? OpenCodeColors.primary
                        : borderColor,
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 8),
                // ── Text input field ─────────────────
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onSubmitted: (_) => onSend(),
                    enabled: !isListening,
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontSize: 15.5,
                      letterSpacing: -0.2,
                    ),
                    decoration: InputDecoration(
                      hintText: isListening
                          ? 'Listening...'
                          : isSpeaking
                              ? 'Speaking...'
                              : 'Ask Mitra anything...',
                      hintStyle: GoogleFonts.inter(
                        color: hintColor,
                        fontSize: 15,
                        letterSpacing: -0.2,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                // ── Stop typing button ───────────────
                if (isTyping)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: IconButton(
                      onPressed: onStopTyping,
                      icon: const Icon(Icons.stop_circle_rounded, color: OpenCodeColors.danger, size: 30),
                      tooltip: 'Stop',
                    ),
                  ),

                // ── Send button ──────────────────────
                if (showSendButton && !isListening)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: FadeTransition(
                      opacity: sendBtnOpacityAnimation,
                      child: ScaleTransition(
                        scale: sendBtnScaleAnimation,
                        child: InkWell(
                          onTap: onSend,
                          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedFull),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: OpenCodeColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Mic + Voice Mode buttons ─────────
                if (!showSendButton || isListening) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: MicButton(
                      isListening: isListening,
                      isSpeaking: isSpeaking,
                      onTap: onToggleVoiceInput,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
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
      ],
    );
  }
}

class _AppleStatusPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _AppleStatusPill({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              color: color,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceModeToggle extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _VoiceModeToggle({required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isActive
              ? OpenCodeColors.primary
              : (isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.canvas),
          shape: BoxShape.circle,
          border: Border.all(
            color: isActive ? OpenCodeColors.primary : (isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline),
            width: 0.8,
          ),
        ),
        child: Icon(
          Icons.record_voice_over_rounded,
          size: 18,
          color: isActive ? Colors.white : (isDark ? OpenCodeColors.onDark : OpenCodeColors.ink),
        ),
      ),
    );
  }
}
