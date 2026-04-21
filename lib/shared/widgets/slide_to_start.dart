import 'package:flutter/material.dart';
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
    this.text = "Slide to Start",
    this.baseColor = Colors.white,
    this.iconColor = const Color(0xFF0f3460),
    this.textColor = const Color(0xFF0f3460),
    this.height = 60,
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
        color: widget.baseColor.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(widget.height / 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Text and Shimmer
          Center(
            child: Opacity(
              opacity: max(0, 1 - (2 * _dragValue).clamp(0.0, 1.0)),
              child: Text(
                widget.text,
                style: TextStyle(
                  color: widget.textColor.withValues(alpha: 0.8),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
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
                    height: widget.height,
                    width: widget.height, // Circular thumb
                    decoration: BoxDecoration(
                      color: widget.iconColor,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.keyboard_arrow_right_rounded,
                        color: Colors.white,
                        size: 32,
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
