import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
import 'package:mitra/features/chat/data/models/selected_model.dart';

class LogoButton extends StatefulWidget {
  final List<String> models;
  final Function(String)? onModelSelected;
  final VoidCallback? onLongPress;

  const LogoButton({
    super.key,
    this.models = const ['Nemotron', 'GLM-4.5', 'GPT', 'Llama'],
    this.onModelSelected,
    this.onLongPress,
  });

  @override
  State<LogoButton> createState() => _LogoButtonState();
}

class _LogoButtonState extends State<LogoButton>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  String _currentModel = 'GPT';

  final Map<String, String> modelIcons = {
    'Nemotron': 'assets/icon/nvidia.png',
    'GLM-4.5': 'assets/icon/glm.png',
    'GPT': 'assets/icon/gpt.png',
    'Llama': 'assets/icon/meta.png',
  };

  final Map<String, String> modelUrls = {
    'Nemotron': "https://chat-api-g1zt.onrender.com/nemotron",
    'GLM-4.5': "https://chat-api-g1zt.onrender.com/glmair",
    'GPT': "https://chat-api-g1zt.onrender.com/chatgpt",
    'Llama': "https://chat-api-g1zt.onrender.com/llama",
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  void _toggleDropdown() {
    if (_overlayEntry == null) {
      _showOverlay();
      _controller.forward();
    } else {
      _controller.reverse().then((_) => _removeOverlay());
    }
  }

  void _showOverlay() {
    final overlay = Overlay.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvas;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) {
              _controller.reverse().then((_) => _removeOverlay());
            },
            child: Container(color: Colors.transparent),
          ),
          Positioned(
            width: 190,
            child: CompositedTransformFollower(
              link: _layerLink,
              offset: const Offset(-120, 44),
              showWhenUnlinked: false,
              child: Material(
                color: Colors.transparent,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
                      border: Border.all(color: borderColor, width: 0.8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: modelIcons.keys.map((model) {
                        final isSelected = model == _currentModel;
                        return InkWell(
                          onTap: () {
                            setState(() => _currentModel = model);
                            SelectedModel.setModelUrl(
                              modelUrls[model] ?? SelectedModel.baseUrl,
                            );
                            widget.onModelSelected?.call(model);
                            _toggleDropdown();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  size: 16,
                                  color: isSelected ? OpenCodeColors.primary : OpenCodeColors.mute,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    model,
                                    style: GoogleFonts.inter(
                                      color: isSelected
                                          ? OpenCodeColors.primary
                                          : (isDark ? OpenCodeColors.onDark : OpenCodeColors.ink),
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_rounded,
                                    color: OpenCodeColors.primary,
                                    size: 16,
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        onLongPress: widget.onLongPress,
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                child: Image.asset(
                  'assets/logo.png',
                  width: 18,
                  height: 18,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _currentModel,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _removeOverlay();
    super.dispose();
  }
}
