import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
import 'package:mitra/core/theme/theme_provider.dart';
import 'package:mitra/features/settings/presentation/screens/setting_page.dart';
import 'package:mitra/core/database/database_helper.dart';
import 'package:mitra/core/services/tts_service.dart';
import 'package:mitra/core/services/voice_service.dart';
import 'package:mitra/core/services/api_service.dart' show LLMService;
import 'package:mitra/features/chat/data/memory/memory_manager.dart';
import 'package:mitra/features/chat/presentation/controllers/voice_mode_controller.dart';
import 'package:mitra/features/memory_inspector/presentation/screens/memory_inspector_screen.dart';
import 'package:mitra/features/chat/data/models/chat_message.dart';

import 'package:mitra/features/chat/presentation/widgets/chat_bubble.dart';
import 'package:mitra/features/chat/presentation/widgets/search_box.dart';
import 'package:mitra/features/chat/presentation/widgets/logo_button.dart';
import 'package:mitra/features/chat/presentation/widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  // ─────────────────────────────────────────────
  // Core UI State
  // ─────────────────────────────────────────────
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  bool isTyping = false;
  bool stopTypingRequested = false;
  bool _showScrollToBottomBtn = false;
  bool _showSendButton = false;

  String _selectedModel = "GPT";

  // ─────────────────────────────────────────────
  // Animation (send button)
  // ─────────────────────────────────────────────
  late AnimationController _sendBtnAnimationController;
  late Animation<double> _sendBtnScaleAnimation;
  late Animation<double> _sendBtnOpacityAnimation;

  // ─────────────────────────────────────────────
  // Memory & Chat session
  // ─────────────────────────────────────────────
  final MemoryManager _memoryManager = MemoryManager();
  int? _currentChatId;
  List<Map<String, dynamic>> _sessions = [];

  // ─────────────────────────────────────────────
  // Voice Services
  // ─────────────────────────────────────────────
  late final VoiceService _voiceService;
  late final TTSService _ttsService;
  late final VoiceModeController _voiceController;

  // ─────────────────────────────────────────────
  // Init
  // ─────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    // -- Voice services --
    _voiceService = VoiceService();
    _ttsService = TTSService();
    _voiceController = VoiceModeController(
      voiceService: _voiceService,
      ttsService: _ttsService,
    );

    // Wire voice controller → send recognized speech to AI
    _voiceController.onSendMessage = (text) {
      _controller.text = text;
      _handleSend();
    };

    // Listen for voice errors and show snackbar
    _voiceService.errorMessage.addListener(_onVoiceError);

    // Initialize async
    _voiceController; // eagerly created above
    _initVoice();

    // -- Chat --
    _memoryManager.cleanupOldMemories();
    _initializeChat();

    // -- Send button animation --
    _sendBtnAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _sendBtnScaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _sendBtnAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _sendBtnOpacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _sendBtnAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _showSendButton) {
        setState(() => _showSendButton = hasText);
        if (hasText) {
          _sendBtnAnimationController.forward();
        } else {
          _sendBtnAnimationController.reverse();
        }
      }
    });

    _scrollController.addListener(() {
      if (_scrollController.offset > 200 && !_showScrollToBottomBtn) {
        setState(() => _showScrollToBottomBtn = true);
      } else if (_scrollController.offset <= 200 && _showScrollToBottomBtn) {
        setState(() => _showScrollToBottomBtn = false);
      }
    });

    // Rebuild UI when voice state changes
    _voiceController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  Future<void> _initVoice() async {
    await _voiceService.init();
    await _ttsService.init();
    debugPrint('🎙 Voice services ready.');
  }

  // ─────────────────────────────────────────────
  // Voice error handler
  // ─────────────────────────────────────────────

  void _onVoiceError() {
    final err = _voiceController.consumeError();
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.mic_off_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(err)),
            ],
          ),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // ─────────────────────────────────────────────
  // Session Management
  // ─────────────────────────────────────────────

  Future<void> _initializeChat() async {
    await _loadSessions();
    if (!mounted) return;
    if (_sessions.isEmpty) {
      await _createNewChat();
    } else {
      if (_currentChatId == null && _sessions.isNotEmpty) {
        setState(() => _currentChatId = _sessions.first['id']);
      }
      _loadMessages();
    }
  }

  Future<void> _loadSessions() async {
    final sessions = await DatabaseHelper().getSessions();
    if (!mounted) return;
    setState(() => _sessions = sessions);
  }

  Future<void> _createNewChat() async {
    final id = await DatabaseHelper().createSession(
      "New Chat ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}",
    );
    if (!mounted) return;
    setState(() => _currentChatId = id);
    await _loadSessions();
    if (!mounted) return;
    _loadMessages();
  }

  Future<void> _switchChat(int chatId) async {
    // Stop voice activity when switching chats
    await _voiceController.stopAll();
    if (!mounted) return;

    setState(() => _currentChatId = chatId);
    _loadMessages();
  }

  void _loadMessages() async {
    if (_currentChatId == null) return;
    final data = await DatabaseHelper().getMessages(_currentChatId!);
    if (!mounted) return;
    setState(() {
      _messages.clear();
      _messages.addAll(
        data
            .map(
              (e) =>
                  ChatMessage(text: e['message'], isUser: e['role'] == 'user'),
            )
            .toList(),
      );
    });
  }

  // ─────────────────────────────────────────────
  // Send message
  // ─────────────────────────────────────────────

  void _handleRegenerate() async {
    if (_messages.isEmpty || isTyping || _currentChatId == null) return;

    // Find the last bot message and its index
    int lastBotIndex = -1;
    for (int i = 0; i < _messages.length; i++) {
      if (!_messages[i].isUser && !_messages[i].isTyping) {
        lastBotIndex = i;
        break;
      }
    }

    if (lastBotIndex == -1) return;

    // Find the user message that preceded this bot message
    // Usually it's at lastBotIndex + 1 in our reversed list
    String userText = "";
    for (int i = lastBotIndex + 1; i < _messages.length; i++) {
      if (_messages[i].isUser) {
        userText = _messages[i].text;
        break;
      }
    }

    if (userText.isEmpty) return;

    setState(() {
      isTyping = true;
      // Replace the old bot message with a typing indicator
      _messages.removeAt(lastBotIndex);
      _messages.insert(
        lastBotIndex,
        ChatMessage(text: "", isUser: false, isTyping: true),
      );
    });

    final prompt = await _constructPrompt(userText);
    final activeChatId = _currentChatId;

    sendMessageToMitra(prompt)
        .then((botReply) async {
          if (!mounted || _currentChatId != activeChatId) return;

          setState(() {
            isTyping = false;
            _messages.removeAt(lastBotIndex);
            _messages.insert(
              lastBotIndex,
              ChatMessage(text: botReply, isUser: false),
            );
          });

          await DatabaseHelper().insertMessage(activeChatId!, 'bot', botReply);
          _scrollToBottom();
          await _voiceController.speakReply(botReply);
        })
        .catchError((error) {
          if (!mounted) return;
          setState(() {
            isTyping = false;
            _messages.removeAt(lastBotIndex);
            _messages.insert(
              lastBotIndex,
              ChatMessage(text: "❌ Error: $error", isUser: false),
            );
          });
        });
  }

  void _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    if (_currentChatId == null) return;

    // Stop listening immediately when sending
    if (_voiceController.isListening) {
      await _voiceService.stopListening();
    }

    isTyping = true;

    setState(() {
      _messages.insert(0, ChatMessage(text: text, isUser: true));
      _messages.insert(0, ChatMessage(text: "", isUser: false, isTyping: true));
    });

    await DatabaseHelper().insertMessage(_currentChatId!, 'user', text);

    // Auto-title if default
    final currentSession = _sessions.firstWhere(
      (s) => s['id'] == _currentChatId,
      orElse: () => {'title': ''},
    );
    if (currentSession['title'].toString().startsWith("New Chat")) {
      final words = text.split(' ');
      final newTitle = words.take(4).join(' ');
      await DatabaseHelper().updateSessionTitle(_currentChatId!, newTitle);
      await _loadSessions();
    }

    // Memory processing
    await _memoryManager.processMessage(text);

    // Build context-aware prompt
    final prompt = await _constructPrompt(text);

    _controller.clear();
    _scrollToBottom();

    final activeChatIdWhenSending = _currentChatId;

    sendMessageToMitra(prompt)
        .then((botReply) async {
          if (!mounted) return;

          // Ghost reply check
          if (_currentChatId != activeChatIdWhenSending) {
            debugPrint("🙈 Ghost reply avoided. User switched chats.");
            await DatabaseHelper().insertMessage(
              activeChatIdWhenSending!,
              'bot',
              botReply,
            );
            return;
          }

          setState(() {
            _messages.removeAt(0);
            _messages.insert(0, ChatMessage(text: botReply, isUser: false));
          });

          await DatabaseHelper().insertMessage(
            _currentChatId!,
            'bot',
            botReply,
          );
          _scrollToBottom();
          await DatabaseHelper().pruneMessages(_currentChatId!);

          // ── VOICE: Speak the AI reply ──────────────────────
          await _voiceController.speakReply(botReply);
          // VoiceModeController handles re-listening if voice mode is ON
        })
        .catchError((error) {
          setState(() {
            _messages.removeAt(0);
            _messages.insert(
              0,
              ChatMessage(text: "❌ Error: $error", isUser: false),
            );
          });
          _scrollToBottom();
        });
  }

  // ─────────────────────────────────────────────
  // Prompt Construction
  // ─────────────────────────────────────────────

  Future<String> _constructPrompt(String userMessage) async {
    final memories = await _memoryManager.getRelevantMemories();
    String memoryContext = memories.isNotEmpty
        ? "\nMEMORY:\n${memories.map((m) => "- $m").join("\n")}\n"
        : "";

    final historyCount = _messages.length > 6 ? 5 : _messages.length - 1;
    String historyContext = "";

    if (historyCount > 0) {
      final historyList = _messages.skip(1).take(5).toList().reversed.toList();
      historyContext =
          "\nCHAT:\n${historyList.map((m) => "${m.isUser ? "User" : "Assistant"}: ${m.text}").join("\n")}\n";
    }

    final fullPrompt =
        """SYSTEM:
You are Mitra (Multifunctional Intelligent Tactful Responsive Assistant).
You are a final year project developed by Students of Bharat College of Engineering.
You were created by a group of students lead by Yash Pal, including Ganesh Sharma, Pranav Patil, and Harshad Bhutal.
Be concise, helpful, and professional.
$memoryContext$historyContext
USER:
$userMessage""";

    debugPrint("📝 FULL PROMPT:\n$fullPrompt");
    return fullPrompt;
  }

  // ─────────────────────────────────────────────
  // API call
  // ─────────────────────────────────────────────

  Future<String> sendMessageToMitra(String userMessage) async {
    stopTypingRequested = false;
    isTyping = true;

    debugPrint("🚀 Sending to $_selectedModel API");

    try {
      final response = await LLMService.sendMessage(
        userMessage,
        _selectedModel,
      );

      if (stopTypingRequested) return "⏹️ Response stopped.";

      isTyping = false;

      return response;
    } on SocketException {
      isTyping = false;
      if (mounted) _showError("Please check your internet connection.");
      return "📡 No internet connection.";
    } catch (e) {
      isTyping = false;
      if (mounted) _showError("Error: $e");
      return "⚠️ Unexpected error occurred.";
    }
  }

  // ─────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  // ─────────────────────────────────────────────
  // Dispose
  // ─────────────────────────────────────────────

  @override
  void dispose() {
    // Stop all voice activity on dispose
    _voiceController.stopAll();
    _voiceService.errorMessage.removeListener(_onVoiceError);
    _voiceController.dispose();
    _voiceService.dispose();
    _ttsService.dispose();

    _sendBtnAnimationController.dispose();
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isListening = _voiceController.isListening;
    final isSpeaking = _voiceController.isSpeaking;
    final isVoiceMode = _voiceController.isVoiceMode;

    return Scaffold(
      backgroundColor: isDark ? OpenCodeColors.surfaceDark : OpenCodeColors.canvas,
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              'Mitra',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                letterSpacing: -0.4,
              ),
            ),
            if (isVoiceMode) ...[
              const SizedBox(width: 8),
              _VoiceModeBadge(),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle Theme',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 20,
              color: isDark ? OpenCodeColors.onDark : OpenCodeColors.ink,
            ),
            onPressed: () {
              final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
              themeProvider.toggleTheme();
            },
          ),
          LogoButton(
            onModelSelected: (selectedModel) async {
              setState(() => _selectedModel = selectedModel);
              debugPrint("✅ Model changed to $_selectedModel");
            },
            onLongPress: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MemoryInspectorScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // ── Messages ─────────────────────────
                Expanded(
                  child: _messages.isEmpty
                      ? _EmptyState(
                          isVoiceMode: isVoiceMode,
                          onSelectPrompt: (prompt) {
                            _controller.text = prompt;
                            _handleSend();
                          },
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            if (message.isTyping) {
                              return const Align(
                                alignment: Alignment.centerLeft,
                                child: TypingIndicator(),
                              );
                            }
                            final isLastBotMessage =
                                !message.isUser && index == 0;
                            return ChatBubble(
                              text: message.text,
                              isUser: message.isUser,
                              animateBotText: isLastBotMessage,
                              onRegenerate: () => _handleRegenerate(),
                            );
                          },
                        ),
                ),

                // ── Search/Input bar ──────────────────
                SearchBox(
                  controller: _controller,
                  focusNode: _focusNode,
                  isTyping: isTyping,
                  showSendButton: _showSendButton,
                  isListening: isListening,
                  isSpeaking: isSpeaking,
                  isVoiceMode: isVoiceMode,
                  sendBtnScaleAnimation: _sendBtnScaleAnimation,
                  sendBtnOpacityAnimation: _sendBtnOpacityAnimation,
                  onSend: () => _handleSend(),
                  onStopTyping: () {
                    setState(() {
                      stopTypingRequested = true;
                      isTyping = false;
                    });
                  },
                  onToggleVoiceInput: () => _voiceController.toggleListening(),
                  onToggleVoiceMode: () => _voiceController.toggleVoiceMode(),
                ),
              ],
            ),

            // ── Scroll to bottom button ─────────────
            if (_showScrollToBottomBtn)
              Positioned(
                bottom: 84,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _scrollToBottom,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment,
                        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                        border: Border.all(
                          color: isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline,
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_downward_rounded,
                            size: 15,
                            color: isDark ? OpenCodeColors.onDark : OpenCodeColors.ink,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Jump to Latest',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? OpenCodeColors.onDark : OpenCodeColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      drawer: _buildDrawer(),
    );
  }

  // ─────────────────────────────────────────────
  // Drawer (Apple Sidebar Design)
  // ─────────────────────────────────────────────

  Widget _buildDrawer() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final drawerBg = isDark ? OpenCodeColors.surfaceDark : OpenCodeColors.canvas;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final muteColor = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    return Drawer(
      backgroundColor: drawerBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // ── Header ───────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              left: 20,
              right: 20,
              bottom: 18,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: borderColor, width: 0.8),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mitra Intelligence',
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Conversations & History',
                  style: GoogleFonts.inter(
                    color: muteColor,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // ── New chat pill button ───────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _createNewChat();
                },
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(
                  'New Chat',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: OpenCodeColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'RECENT SESSIONS',
              style: GoogleFonts.inter(
                color: muteColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),

          // ── Session list ───────────────────────────
          Expanded(
            child: _sessions.isEmpty
                ? Center(
                    child: Text(
                      "No saved chats",
                      style: GoogleFonts.inter(
                        color: muteColor,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: _sessions.length,
                    itemBuilder: (context, index) {
                      final session = _sessions[index];
                      final isSelected = session['id'] == _currentChatId;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
                          border: isSelected
                              ? Border.all(color: isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline, width: 0.8)
                              : null,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            leading: Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 17,
                              color: isSelected ? OpenCodeColors.primary : muteColor,
                            ),
                            title: Text(
                              session['title'] ?? 'Chat',
                              style: GoogleFonts.inter(
                                color: isSelected ? (isDark ? OpenCodeColors.onDark : OpenCodeColors.ink) : muteColor,
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              _switchChat(session['id']);
                            },
                            trailing: IconButton(
                              icon: const Icon(Icons.close_rounded, size: 16),
                              color: muteColor,
                              onPressed: () async {
                                await DatabaseHelper().deleteSession(session['id']);
                                await _loadSessions();
                                if (_currentChatId == session['id']) {
                                  if (_sessions.isNotEmpty) {
                                    _switchChat(_sessions.first['id']);
                                  } else {
                                    await _createNewChat();
                                  }
                                }
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          Divider(color: borderColor, height: 1),

          // ── Bottom actions ─────────────────────────
          _DrawerTile(
            icon: Icons.palette_outlined,
            label: 'Appearance: ${Provider.of<ThemeProvider>(context).themeMode == ThemeMode.light ? 'Light' : Provider.of<ThemeProvider>(context).themeMode == ThemeMode.dark ? 'Dark' : 'Auto'}',
            onTap: () {
              final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
              if (themeProvider.themeMode == ThemeMode.light) {
                themeProvider.setThemeMode(ThemeMode.dark);
              } else if (themeProvider.themeMode == ThemeMode.dark) {
                themeProvider.setThemeMode(ThemeMode.system);
              } else {
                themeProvider.setThemeMode(ThemeMode.light);
              }
            },
          ),
          _DrawerTile(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
          _DrawerTile(
            icon: Icons.delete_outline_rounded,
            label: 'Clear All Memories',
            color: OpenCodeColors.danger,
            onTap: () async {
              Navigator.pop(context);
              final messenger = ScaffoldMessenger.of(context);
              await _memoryManager.clearAllMemories();
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    "All memories cleared.",
                    style: GoogleFonts.inter(),
                  ),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                  ),
                  backgroundColor: OpenCodeColors.surfaceDark,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = color ?? (isDark ? OpenCodeColors.onDark : OpenCodeColors.ink);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                color: color ?? OpenCodeColors.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: textColor,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceModeBadge extends StatefulWidget {
  @override
  State<_VoiceModeBadge> createState() => _VoiceModeBadgeState();
}

class _VoiceModeBadgeState extends State<_VoiceModeBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _fade = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: OpenCodeColors.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
          border: Border.all(color: OpenCodeColors.primary, width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: OpenCodeColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'LIVE',
              style: GoogleFonts.inter(
                color: OpenCodeColors.primary,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isVoiceMode;
  final Function(String) onSelectPrompt;

  const _EmptyState({
    required this.isVoiceMode,
    required this.onSelectPrompt,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final muteColor = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: OpenCodeColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: OpenCodeColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'How can I help you today?',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: textColor,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ask a question, brainstorm ideas, analyze data, or speak hands-free.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: muteColor,
                fontSize: 14.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            // Prompt suggestion pills
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _PromptChip(
                  label: 'Explain quantum computing',
                  onTap: () => onSelectPrompt('Explain quantum computing simply'),
                ),
                _PromptChip(
                  label: 'Write clean Python code',
                  onTap: () => onSelectPrompt('Write a clean Python script for async data fetching'),
                ),
                _PromptChip(
                  label: 'Brainstorm product names',
                  onTap: () => onSelectPrompt('Brainstorm innovative product names for an AI productivity app'),
                ),
              ],
            ),

            if (isVoiceMode) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: OpenCodeColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                  border: Border.all(color: OpenCodeColors.primary, width: 0.8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.mic_rounded, color: OpenCodeColors.primary, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Voice Mode active — speak now or type below',
                      style: GoogleFonts.inter(
                        color: OpenCodeColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PromptChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PromptChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipBg = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: chipBg,
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
          border: Border.all(color: borderColor, width: 0.8),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}


