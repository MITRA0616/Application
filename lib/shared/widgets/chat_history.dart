import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mitra/core/theme/opencode_theme.dart';

class ChatHistory extends StatefulWidget {
  final Function(String) onChatSelected;

  const ChatHistory({super.key, required this.onChatSelected});

  @override
  State<ChatHistory> createState() => _ChatHistoryState();
}

class _ChatHistoryState extends State<ChatHistory> {
  List<String> chatHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      chatHistory = prefs.getStringList('chatHistory') ?? [];
    });
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('chatHistory', chatHistory);
  }

  void addChat(String title) {
    setState(() {
      chatHistory.insert(0, title);
    });
    _saveHistory();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        title: Text(
          "[+] CHAT HISTORY",
          style: GoogleFonts.jetBrainsMono(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        children: chatHistory.isNotEmpty
            ? chatHistory.map((historyItem) {
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? OpenCodeColors.surfaceDarkElevated : OpenCodeColors.surfaceCard,
                    borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                    border: Border.all(color: borderColor, width: 1.0),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Row(
                      children: [
                        Text(
                          '[x] ',
                          style: GoogleFonts.jetBrainsMono(
                            color: OpenCodeColors.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            historyItem,
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 13,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      widget.onChatSelected(historyItem);
                      Navigator.pop(context);
                    },
                  ),
                );
              }).toList()
            : [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    "[ No chat history yet ]",
                    style: GoogleFonts.jetBrainsMono(
                      color: OpenCodeColors.mute,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
      ),
    );
  }
}

