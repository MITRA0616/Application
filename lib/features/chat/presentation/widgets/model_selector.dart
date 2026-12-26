import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';

class ModelSelector extends StatefulWidget {
  final Function(String) onModelSelected;
  final String selectedModel;

  const ModelSelector({
    super.key,
    required this.onModelSelected,
    required this.selectedModel,
  });

  @override
  State<ModelSelector> createState() => _ModelSelectorState();
}

class _ModelSelectorState extends State<ModelSelector> {
  final List<String> models = ['GPT', 'Claude', 'Gemini', 'Nemotron', 'Llama'];
  late String _currentModel;

  @override
  void initState() {
    super.initState();
    _currentModel = widget.selectedModel;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
          border: Border.all(color: borderColor, width: 0.8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: models.contains(_currentModel) ? _currentModel : models.first,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute,
              size: 16,
            ),
            dropdownColor: isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvas,
            borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
            style: GoogleFonts.inter(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() => _currentModel = newValue);
                widget.onModelSelected(newValue);
              }
            },
            selectedItemBuilder: (BuildContext context) {
              return models.map((String model) {
                return Center(
                  child: Text(
                    'Model: $model',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                );
              }).toList();
            },
            items: models.map((String model) {
              final isSelected = model == _currentModel;
              return DropdownMenuItem<String>(
                value: model,
                child: Row(
                  children: [
                    Text(
                      model,
                      style: GoogleFonts.inter(
                        color: isSelected ? OpenCodeColors.primary : (isDark ? OpenCodeColors.onDark : OpenCodeColors.ink),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 13.5,
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      const Icon(Icons.check_rounded, color: OpenCodeColors.primary, size: 16),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
