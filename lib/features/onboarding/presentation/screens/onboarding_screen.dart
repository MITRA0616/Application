import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
import 'package:mitra/features/auth/presentation/screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasColor = isDark ? OpenCodeColors.surfaceDark : OpenCodeColors.canvas;
    final cardColor = isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.canvasParchment;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final muteColor = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    return Scaffold(
      backgroundColor: canvasColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Apple Minimalist Top Bar ─────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mitra',
                    style: GoogleFonts.inter(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvasParchment,
                      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                      border: Border.all(color: borderColor, width: 0.8),
                    ),
                    child: Text(
                      'AI 2.0',
                      style: GoogleFonts.inter(
                        color: OpenCodeColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: borderColor, height: 1),

            // ── Scrollable Body ─────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    // Apple Hero Headline
                    Text(
                      'Intelligence.\nRedefined.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: textColor,
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        letterSpacing: -1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your personal, responsive assistant powered by multi-model AI, real-time voice, and persistent memory.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: muteColor,
                        fontSize: 16,
                        height: 1.45,
                        letterSpacing: -0.2,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Apple Hero Product Tile Card ─────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22.0),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedLg),
                        border: Border.all(color: borderColor, width: 1.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: OpenCodeColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: OpenCodeColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Multimodal Engine',
                                      style: GoogleFonts.inter(
                                        color: textColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'GPT-4o • Claude 3.5 • Gemini 2.0',
                                      style: GoogleFonts.inter(
                                        color: muteColor,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          // Simulated Interactive Query Bar
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvas,
                              borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                              border: Border.all(color: borderColor, width: 0.8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 16,
                                  color: OpenCodeColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'How can I help you today?',
                                    style: GoogleFonts.inter(
                                      color: muteColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: OpenCodeColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_upward_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildMiniBadge(Icons.mic_none_rounded, 'Voice Ready', OpenCodeColors.success, isDark),
                              _buildMiniBadge(Icons.psychology_outlined, 'Memory Inspector', OpenCodeColors.primary, isDark),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Apple Feature Rows ───────────────────
                    _buildFeatureCard(
                      icon: Icons.flash_on_rounded,
                      title: 'Ultra-Low Latency',
                      desc: 'Instant streaming responses tailored to your workflow.',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureCard(
                      icon: Icons.record_voice_over_rounded,
                      title: 'Natural Voice Mode',
                      desc: 'Full hands-free conversations with speech synthesis.',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureCard(
                      icon: Icons.shield_outlined,
                      title: 'Private & Secure',
                      desc: 'Contextual memory control with transparent storage.',
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),

            Divider(color: borderColor, height: 1),

            // ── Apple Action Button Bar ─────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _navigateToLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: OpenCodeColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Get Started',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniBadge(IconData icon, String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvas,
        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
        border: Border.all(
          color: isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? OpenCodeColors.onDark : OpenCodeColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String desc,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.canvasParchment,
        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
        border: Border.all(
          color: isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline,
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: OpenCodeColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(OpenCodeTheme.roundedSm),
            ),
            child: Icon(icon, color: OpenCodeColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? OpenCodeColors.onDark : OpenCodeColors.ink,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
