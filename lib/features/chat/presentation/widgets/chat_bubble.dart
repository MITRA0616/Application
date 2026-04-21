import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mitra/features/chat/presentation/widgets/markdown_with_copy.dart';
import 'package:mitra/features/chat/presentation/widgets/typewriter_markdown.dart';

class ChatBubble extends StatefulWidget {
  final String text;
  final bool isUser;
  final bool animateBotText;
  final bool stopTyping;
  final VoidCallback? onRegenerate;

  const ChatBubble({
    super.key,
    required this.text,
    required this.isUser,
    this.animateBotText = false,
    this.stopTyping = false,
    this.onRegenerate,
  });

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> with TickerProviderStateMixin {
  bool _showOptions = false;
  bool _isLiked = false;
  bool _isDisliked = false;
  bool _isRegenerating = false;

  late final AnimationController _spinController;
  late final AnimationController _optionsController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _optionsController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _optionsController, curve: Curves.easeOutCubic));

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _optionsController, curve: Curves.easeOutCubic));

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    if (widget.isUser || !widget.animateBotText) {
      _showOptions = true;
      _optionsController.forward();
    }
  }

  void _onTypingComplete() {
    setState(() {
      _showOptions = true;
    });
    _optionsController.forward(); // start animation
  }

  @override
  void dispose() {
    _optionsController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // Colors & Styles (Liquid Glass)
  // ─────────────────────────────────────────────

  Color get _bubbleBgColor {
    return widget.isUser
        ? Colors.deepPurpleAccent.withValues(alpha: 0.15)
        : Colors.white.withValues(alpha: 0.04);
  }

  Color get _bubbleBorderColor {
    return widget.isUser
        ? Colors.deepPurpleAccent.withValues(alpha: 0.3)
        : Colors.white.withValues(alpha: 0.08);
  }

  BorderRadius get _borderRadius {
    return BorderRadius.only(
      topLeft: const Radius.circular(24),
      topRight: const Radius.circular(24),
      bottomLeft: widget.isUser ? const Radius.circular(24) : const Radius.circular(6),
      bottomRight: widget.isUser ? const Radius.circular(6) : const Radius.circular(24),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alignment = widget.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          // ── Bubble ──────────────────────────────────
          ClipRRect(
            borderRadius: _borderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.88,
                ),
                padding: widget.isUser
                    ? const EdgeInsets.symmetric(horizontal: 18, vertical: 14)
                    : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _bubbleBgColor,
                  borderRadius: _borderRadius,
                  border: Border.all(color: _bubbleBorderColor, width: 1.2),
                ),
                child: widget.isUser
                    ? Text(
                        widget.text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          height: 1.4,
                        ),
                      )
                    : (widget.animateBotText
                        ? TypewriterMarkdown(
                            data: widget.text,
                            stopTyping: widget.stopTyping,
                            onFinished: _onTypingComplete,
                          )
                        : MarkdownWithCopy(data: widget.text)),
              ),
            ),
          ),

          // ── Action Row (Glass style) ────────────────
          if (!widget.isUser && _showOptions)
            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _GlassActionBtn(
                              icon: Icons.copy_rounded,
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: widget.text));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text("Copied!"),
                                    duration: const Duration(seconds: 2),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 16,
                                    ),
                                  ),
                                );
                              },
                            ),
                            AnimatedBuilder(
                              animation: _spinController,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _spinController.value * 2 * 3.1416,
                                  child: child,
                                );
                              },
                              child: _GlassActionBtn(
                                icon: Icons.refresh_rounded,
                                onTap: () {
                                  if (!_isRegenerating) {
                                    _spinController.forward(from: 0);
                                    widget.onRegenerate?.call();
                                    setState(() => _isRegenerating = true);
                                    Future.delayed(
                                      const Duration(milliseconds: 800),
                                      () {
                                        if (mounted) {
                                          setState(() => _isRegenerating = false);
                                        }
                                      },
                                    );
                                  }
                                },
                              ),
                            ),
                            if (!_isDisliked)
                              _GlassActionBtn(
                                icon: _isLiked
                                    ? Icons.thumb_up_rounded
                                    : Icons.thumb_up_outlined,
                                color: _isLiked ? Colors.greenAccent : null,
                                onTap: () {
                                  setState(() {
                                    if (_isLiked) {
                                      _isLiked = false;
                                    } else {
                                      _isLiked = true;
                                      _isDisliked = false;
                                    }
                                  });
                                },
                              ),
                            if (!_isLiked)
                              _GlassActionBtn(
                                icon: _isDisliked
                                    ? Icons.thumb_down_rounded
                                    : Icons.thumb_down_outlined,
                                color: _isDisliked ? const Color(0xFFFF5252) : null,
                                onTap: () {
                                  setState(() {
                                    if (_isDisliked) {
                                      _isDisliked = false;
                                    } else {
                                      _isDisliked = true;
                                      _isLiked = false;
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassActionBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _GlassActionBtn({
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 18,
            color: color ?? Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
