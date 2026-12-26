import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:url_launcher/url_launcher.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
import 'package:mitra/main.dart';

class MarkdownWithCopy extends StatelessWidget {
  final String data;

  const MarkdownWithCopy({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final codeBg = isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.surfacePearl;

    return MarkdownBody(
      data: data,
      selectable: true,
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        p: GoogleFonts.inter(
          fontSize: 15.5,
          height: 1.45,
          letterSpacing: -0.2,
          color: textColor,
        ),
        h1: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: textColor,
        ),
        h2: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: textColor,
        ),
        h3: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: textColor,
        ),
        listBullet: GoogleFonts.inter(
          fontSize: 15,
          color: OpenCodeColors.primary,
        ),
        code: GoogleFonts.jetBrainsMono(
          fontSize: 13.5,
          color: isDark ? OpenCodeColors.primaryOnDark : OpenCodeColors.primary,
          backgroundColor: codeBg,
        ),
        codeblockPadding: const EdgeInsets.all(12),
        a: GoogleFonts.inter(
          color: OpenCodeColors.primary,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.underline,
        ),
        codeblockDecoration: BoxDecoration(
          color: codeBg,
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
          border: Border.all(
            color: isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline,
            width: 0.8,
          ),
        ),
      ),
      builders: {
        'code': CodeBlockBuilder(),
      },
      onTapLink: (text, href, title) async {
        if (href != null) {
          final uri = Uri.tryParse(href);
          if (uri != null) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
      },
    );
  }
}

class CodeBlockBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final codeText = element.children
        ?.map((child) => child is md.Text ? child.text : '')
        .join()
        .trim() ?? '';
    final lineCount = '\n'.allMatches(codeText).length + 1;
    final showCopyButton = lineCount > 1;

    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final codeBg = isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.surfacePearl;
      final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
      final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

      return Container(
        decoration: BoxDecoration(
          color: codeBg,
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
          border: Border.all(color: borderColor, width: 0.8),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: 14,
                right: 44,
                left: 14,
                bottom: 14,
              ),
              child: SelectableText(
                codeText,
                style: GoogleFonts.jetBrainsMono(
                  color: textColor,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ),
            if (showCopyButton)
              Positioned(
                top: 6,
                right: 6,
                child: InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: codeText)).then((_) {
                      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Code copied to clipboard',
                            style: GoogleFonts.inter(fontSize: 13),
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    });
                  },
                  borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment,
                      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                      border: Border.all(color: borderColor, width: 0.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.copy_rounded,
                          size: 13,
                          color: isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Copy',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}
