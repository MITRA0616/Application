import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';

class GlassTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Animation<Offset>? slideAnimation;
  final Animation<double>? fadeAnimation;

  const GlassTile({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
    this.slideAnimation,
    this.fadeAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDestructive = title == 'Sign Out';
    final bgColor = isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.canvasParchment;
    final textColor = isDestructive
        ? OpenCodeColors.danger
        : (isDark ? OpenCodeColors.onDark : OpenCodeColors.ink);
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;
    final iconColor = isDestructive ? OpenCodeColors.danger : OpenCodeColors.primary;

    return SlideTransition(
      position: slideAnimation ?? const AlwaysStoppedAnimation(Offset.zero),
      child: FadeTransition(
        opacity: fadeAnimation ?? const AlwaysStoppedAnimation(1.0),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
              onTap: onTap,
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                      ),
                      child: Icon(
                        icon,
                        size: 18,
                        color: iconColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}