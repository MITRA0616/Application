import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
import 'dart:math';

class SlideToStart extends StatefulWidget {
  final VoidCallback onSubmit;
  final String text;
  final Color baseColor;
  final Color iconColor;
  final Color textColor;
  final double height;
  final double width;

  const SlideToStart({
    super.key,
    required this.onSubmit,
    this.text = "[ Slide to Start ]",
    this.baseColor = OpenCodeColors.surfaceDark,
    this.iconColor = OpenCodeColors.onDark,
    this.textColor = OpenCodeColors.onDark,
    this.height = 48,
    this.width = 280,
  });

  @override
  State<SlideToStart> createState() => _SlideToStartState();
}

class _SlideToStartState extends State<SlideToStart>
    with SingleTickerProviderStateMixin {
  double _dragValue = 0.0;
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: OpenCodeColors.surfaceDark,
        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
        border: Border.all(color: OpenCodeColors.hairlineStrong, width: 1.0),
      ),
      child: Stack(
        children: [
          // Text and Shimmer
          Center(
            child: Opacity(
              opacity: max(0, 1 - (2 * _dragValue).clamp(0.0, 1.0)),
              child: Text(
                widget.text,
                style: GoogleFonts.jetBrainsMono(
                  color: widget.textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Draggable Thumb
          LayoutBuilder(
            builder: (context, constraints) {
              final maxDrag = constraints.maxWidth - widget.height;

              return GestureDetector(
                onHorizontalDragUpdate: (details) {
                  if (_submitted) return;

                  setState(() {
                    double dx = _dragValue * maxDrag + details.delta.dx;
                    _dragValue = (dx / maxDrag).clamp(0.0, 1.0);
                  });
                },
                onHorizontalDragEnd: (details) {
                  if (_submitted) return;

                  if (_dragValue > 0.8) {
                    setState(() {
                      _dragValue = 1.0;
                      _submitted = true;
                    });
                    widget.onSubmit();
                  } else {
                    setState(() {
                      _dragValue = 0.0;
                    });
                  }
                },
                child: Container(
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.only(left: _dragValue * maxDrag),
                  child: Container(
                    height: widget.height - 4,
                    width: widget.height - 4,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: OpenCodeColors.onDark,
                      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                    ),
                    child: const Center(
                      child: Text(
                        "→",
                        style: TextStyle(
                          color: OpenCodeColors.surfaceDark,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
