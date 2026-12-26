import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:mitra/core/theme/opencode_theme.dart';

class ChatTypingUI extends StatefulWidget {
  const ChatTypingUI({super.key});

  @override
  State<ChatTypingUI> createState() => _ChatTypingUIState();
}

class _ChatTypingUIState extends State<ChatTypingUI> {
  String animatedDots = '';
  Timer? dotTimer;
  int dotCount = 0;

  @override
  void initState() {
    super.initState();
    dotTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      setState(() {
        dotCount = (dotCount + 1) % 4;
        animatedDots = '.' * dotCount;
      });
    });
  }

  @override
  void dispose() {
    dotTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? OpenCodeColors.surfaceDarkElevated : OpenCodeColors.surfaceSoft;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
              border: Border.all(color: borderColor, width: 1.0),
            ),
            height: 48,
            child: Row(
              children: [
                Text(
                  '│ ',
                  style: GoogleFonts.jetBrainsMono(
                    color: OpenCodeColors.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Text(
                    'Ask anything$animatedDots',
                    style: GoogleFonts.jetBrainsMono(
                      color: textColor,
                      fontSize: 15,
                    ),
                  ),
                ),
                Text(
                  '[ ↵ ]',
                  style: GoogleFonts.jetBrainsMono(
                    color: OpenCodeColors.mute,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

