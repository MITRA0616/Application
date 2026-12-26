import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';

class GlassPill extends StatelessWidget {
  final String modelName;
  final String? iconPath;
  final VoidCallback onTap;

  const GlassPill({
    super.key,
    required this.modelName,
    required this.iconPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? OpenCodeColors.surfaceDarkElevated : OpenCodeColors.surfaceSoft;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
          border: Border.all(color: borderColor, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconPath != null)
              Image.asset(
                iconPath!,
                height: 18,
                width: 18,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.memory,
                  size: 16,
                  color: textColor,
                ),
              ),
            if (iconPath != null) const SizedBox(width: 8),
            Text(
              '[ $modelName ]',
              style: GoogleFonts.jetBrainsMono(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
