import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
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

  late final AnimationController _optionsController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _optionsController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _optionsController, curve: Curves.easeOutCubic));

    if (widget.isUser || !widget.animateBotText) {
      _showOptions = true;
      _optionsController.forward();
    }
  }

  void _onTypingComplete() {
    setState(() {
      _showOptions = true;
    });
    _optionsController.forward();
  }

  @override
  void dispose() {
    _optionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alignment = widget.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    // Apple Palette: Action Blue for User, Parchment / Near-Black for Assistant
    final userBg = OpenCodeColors.primary;
    const userText = Colors.white;

    final botBg = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment;
    final botBorder = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          // ── Bubble Container ─────────────────────────
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.82,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: widget.isUser ? userBg : botBg,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(widget.isUser ? 18 : 4),
                bottomRight: Radius.circular(widget.isUser ? 4 : 18),
              ),
              border: widget.isUser ? null : Border.all(color: botBorder, width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: widget.isUser
                ? Text(
                    widget.text,
                    style: GoogleFonts.inter(
                      color: userText,
                      fontSize: 15.5,
                      height: 1.4,
                      letterSpacing: -0.2,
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

          // ── Action Row (Apple Minimalist Icons) ───────
          if (!widget.isUser && _showOptions)
            FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _AppleActionIconButton(
                      icon: Icons.copy_rounded,
                      tooltip: 'Copy',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: widget.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Copied to clipboard',
                              style: GoogleFonts.inter(fontSize: 13),
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                    _AppleActionIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Regenerate',
                      onTap: () {
                        if (!_isRegenerating) {
                          widget.onRegenerate?.call();
                          setState(() => _isRegenerating = true);
                          Future.delayed(const Duration(milliseconds: 800), () {
                            if (mounted) setState(() => _isRegenerating = false);
                          });
                        }
                      },
                    ),
                    const SizedBox(width: 4),
                    _AppleActionIconButton(
                      icon: _isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                      color: _isLiked ? OpenCodeColors.primary : null,
                      tooltip: 'Helpful',
                      onTap: () {
                        setState(() {
                          _isLiked = !_isLiked;
                          if (_isLiked) _isDisliked = false;
                        });
                      },
                    ),
                    const SizedBox(width: 4),
                    _AppleActionIconButton(
                      icon: _isDisliked ? Icons.thumb_down_rounded : Icons.thumb_down_outlined,
                      color: _isDisliked ? OpenCodeColors.danger : null,
                      tooltip: 'Unhelpful',
                      onTap: () {
                        setState(() {
                          _isDisliked = !_isDisliked;
                          if (_isDisliked) _isLiked = false;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AppleActionIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? color;

  const _AppleActionIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = color ?? (isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute);

    return IconButton(
      icon: Icon(icon, size: 16, color: iconColor),
      onPressed: onTap,
      tooltip: tooltip,
      splashRadius: 16,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      padding: EdgeInsets.zero,
    );
  }
}
