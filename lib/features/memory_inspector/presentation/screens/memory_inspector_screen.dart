import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
import 'package:mitra/features/chat/data/memory/memory_manager.dart';

class MemoryInspectorScreen extends StatefulWidget {
  const MemoryInspectorScreen({super.key});

  @override
  State<MemoryInspectorScreen> createState() => _MemoryInspectorScreenState();
}

class _MemoryInspectorScreenState extends State<MemoryInspectorScreen> {
  final MemoryManager _memoryManager = MemoryManager();
  List<Map<String, dynamic>> _memories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final data = await _memoryManager.getAllMemories();
    setState(() {
      _memories = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteMemory(int id) async {
    await _memoryManager.deleteMemory(id);
    await _loadMemories();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Memory entry deleted',
            style: GoogleFonts.inter(),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
          ),
          backgroundColor: OpenCodeColors.surfaceDark,
        ),
      );
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'identity':
        return OpenCodeColors.primary;
      case 'preference':
        return const Color(0xFFFF9500); // Apple Orange
      case 'goal':
        return OpenCodeColors.success;
      default:
        return const Color(0xFF8E8E93); // Apple Gray
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? OpenCodeColors.surfaceDark : OpenCodeColors.canvas;
    final cardBg = isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.canvasParchment;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final muteColor = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Memory Inspector',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 17,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(OpenCodeColors.primary),
              ),
            )
          : _memories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.psychology_outlined,
                        size: 48,
                        color: muteColor,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "No memories logged yet",
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Important preferences and facts will appear here.",
                        style: GoogleFonts.inter(
                          color: muteColor,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  itemCount: _memories.length,
                  itemBuilder: (context, index) {
                    final memory = _memories[index];
                    final typeStr = (memory['type'] ?? 'GENERAL').toString().toUpperCase();
                    final importance = (memory['importance'] ?? 0).toString();
                    final typeColor = _getTypeColor(typeStr);

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedLg),
                        border: Border.all(color: borderColor, width: 0.8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: typeColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: typeColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$typeStr • IMP $importance',
                                      style: GoogleFonts.inter(
                                        color: typeColor,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                color: OpenCodeColors.danger,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _deleteMemory(memory['id']),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            memory['content'] ?? '',
                            style: GoogleFonts.inter(
                              color: textColor,
                              fontSize: 15,
                              height: 1.45,
                              letterSpacing: -0.1,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Divider(color: borderColor, height: 1),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(Icons.access_time_rounded, size: 13, color: muteColor),
                              const SizedBox(width: 4),
                              Text(
                                memory['created_time']?.toString().substring(0, 16).replaceFirst('T', ' ') ?? '',
                                style: GoogleFonts.inter(
                                  color: muteColor,
                                  fontSize: 12,
                                ),
                              ),
                              if (memory['last_accessed'] != null) ...[
                                const Spacer(),
                                Icon(Icons.sync_rounded, size: 13, color: OpenCodeColors.success),
                                const SizedBox(width: 4),
                                Text(
                                  'Used: ${memory['last_accessed']?.toString().substring(0, 16).replaceFirst('T', ' ')}',
                                  style: GoogleFonts.inter(
                                    color: OpenCodeColors.success,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
