import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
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
    setState(() => _sessions = sessions);
  }

  Future<void> _createNewChat() async {
    final id = await DatabaseHelper().createSession(
      "New Chat ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}",
    );
    setState(() => _currentChatId = id);
    await _loadSessions();
    _loadMessages();
  }

  Future<void> _switchChat(int chatId) async {
    // Stop voice activity when switching chats
    await _voiceController.stopAll();

    setState(() => _currentChatId = chatId);
    _loadMessages();
  }

  void _loadMessages() async {
    if (_currentChatId == null) return;
    final data = await DatabaseHelper().getMessages(_currentChatId!);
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
    final isListening = _voiceController.isListening;
    final isSpeaking = _voiceController.isSpeaking;
    final isVoiceMode = _voiceController.isVoiceMode;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0F),
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: AppBar(
              backgroundColor: Colors.white.withValues(alpha: 0.04),
              elevation: 0,
              title: Row(
                children: [
                  const Text(
                    'Mitra AI',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (isVoiceMode) ...[
                    const SizedBox(width: 8),
                    _VoiceModeBadge(),
                  ],
                ],
              ),
              actions: [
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
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Space for the blurred AppBar
                SizedBox(height: MediaQuery.of(context).padding.top + 56),

                // ── Messages ─────────────────────────
                Expanded(
                  child: _messages.isEmpty
                      ? _EmptyState(isVoiceMode: isVoiceMode)
                      : ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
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

            // ── Scroll to bottom (glass) ─────────────
            if (_showScrollToBottomBtn)
              Positioned(
                bottom: 84,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _scrollToBottom,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white.withValues(alpha: 0.7),
                            size: 22,
                          ),
                        ),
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
  // Drawer
  // ─────────────────────────────────────────────

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF111114),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: <Widget>[
          // ── Glass header ───────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.06),
                  Colors.white.withValues(alpha: 0.02),
                ],
              ),
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mitra AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Multi-Chat • Voice Enabled',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45),
                    fontSize: 12,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),

          // ── New chat button ────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  Navigator.pop(context);
                  _createNewChat();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.greenAccent.withValues(alpha: 0.20),
                    ),
                    color: Colors.greenAccent.withValues(alpha: 0.06),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_circle_outline_rounded,
                        color: Colors.greenAccent.withValues(alpha: 0.8),
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'New Chat',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),

          // ── Session list ───────────────────────────
          Expanded(
            child: _sessions.isEmpty
                ? Center(
                    child: Text(
                      "No chats yet",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: _sessions.length,
                    itemBuilder: (context, index) {
                      final session = _sessions[index];
                      final isSelected = session['id'] == _currentChatId;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.pop(context);
                              _switchChat(session['id']);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.07)
                                    : Colors.transparent,
                                border: isSelected
                                    ? Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.10,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 18,
                                    color: isSelected
                                        ? Colors.greenAccent.withValues(
                                            alpha: 0.8,
                                          )
                                        : Colors.white.withValues(alpha: 0.4),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      session['title'] ?? 'Chat',
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.white.withValues(
                                                alpha: 0.6,
                                              ),
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      await DatabaseHelper().deleteSession(
                                        session['id'],
                                      );
                                      await _loadSessions();
                                      if (_currentChatId == session['id']) {
                                        if (_sessions.isNotEmpty) {
                                          _switchChat(_sessions.first['id']);
                                        } else {
                                          await _createNewChat();
                                        }
                                      }
                                    },
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),

          // ── Bottom actions ─────────────────────────
          _DrawerTile(
            icon: Icons.settings_rounded,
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
            icon: Icons.memory_rounded,
            label: 'Clear Memories',
            color: const Color(0xFFFF5252),
            onTap: () async {
              Navigator.pop(context);
              final messenger = ScaffoldMessenger.of(context);
              await _memoryManager.clearAllMemories();
              messenger.showSnackBar(
                SnackBar(
                  content: const Text("All memories cleared."),
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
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

// ─────────────────────────────────────────────────────────
// Helper sub-widgets
// ─────────────────────────────────────────────────────────

/// Drawer list tile with glass styling.
class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    this.color = Colors.white70,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 14),
                Text(label, style: TextStyle(color: color, fontSize: 14.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulsing "VOICE MODE" glass badge in the AppBar.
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
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _fade = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurpleAccent.withValues(alpha: 0.15),
                  Colors.purpleAccent.withValues(alpha: 0.10),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.deepPurpleAccent.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.hearing_rounded,
                  color: Colors.deepPurpleAccent,
                  size: 11,
                ),
                SizedBox(width: 4),
                Text(
                  'VOICE',
                  style: TextStyle(
                    color: Colors.deepPurpleAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty state with glass card.
class _EmptyState extends StatelessWidget {
  final bool isVoiceMode;
  const _EmptyState({required this.isVoiceMode});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Hi, I’m Mitra 👋",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Ask me anything, automate tasks, or just explore I'm here for you.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
            if (isVoiceMode) ...[
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.deepPurpleAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.deepPurpleAccent.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.mic_none_rounded,
                      color: Colors.deepPurpleAccent.withValues(alpha: 0.8),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Voice Mode Active",
                      style: TextStyle(
                        color: Colors.deepPurpleAccent,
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
