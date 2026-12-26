import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:mitra/core/theme/opencode_theme.dart';
import 'package:mitra/core/theme/theme_provider.dart';
import 'package:mitra/shared/widgets/glass_tile.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers = [];
  late final List<Animation<Offset>> _offsetAnimations = [];

  final List<Map<String, dynamic>> _settings = [
    {'icon': Icons.account_circle_outlined, 'title': 'User Profile'},
    {'icon': Icons.email_outlined, 'title': 'Email Configuration'},
    {'icon': Icons.phone_iphone_rounded, 'title': 'Device & Phone Link'},
    {'icon': Icons.palette_outlined, 'title': 'Appearance & Theme'},
    {'icon': Icons.auto_awesome_rounded, 'title': 'Upgrade to Pro'},
    {'icon': Icons.shield_outlined, 'title': 'Security & Privacy'},
    {'icon': Icons.help_outline_rounded, 'title': 'Support & Docs'},
    {'icon': Icons.logout_rounded, 'title': 'Sign Out', 'color': OpenCodeColors.danger},
  ];

  @override
  void initState() {
    super.initState();

    for (int i = 0; i < _settings.length; i++) {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      );

      final animation = Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));

      _controllers.add(controller);
      _offsetAnimations.add(animation);

      Future.delayed(Duration(milliseconds: i * 40), () {
        if (mounted) controller.forward();
      });
    }
  }

  Future<void> _showThemeDialog() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvas;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final currentMode = themeProvider.themeMode;

            return AlertDialog(
              backgroundColor: dialogBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(OpenCodeTheme.roundedLg),
                side: BorderSide(color: borderColor, width: 0.8),
              ),
              title: Text(
                'Appearance & Theme',
                style: GoogleFonts.inter(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  letterSpacing: -0.3,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildThemeOption(
                    title: 'Light (Pure & Parchment)',
                    icon: Icons.light_mode_outlined,
                    mode: ThemeMode.light,
                    currentMode: currentMode,
                    onSelected: (mode) {
                      themeProvider.setThemeMode(mode);
                      setDialogState(() {});
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildThemeOption(
                    title: 'Dark (OLED Near-Black)',
                    icon: Icons.dark_mode_outlined,
                    mode: ThemeMode.dark,
                    currentMode: currentMode,
                    onSelected: (mode) {
                      themeProvider.setThemeMode(mode);
                      setDialogState(() {});
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildThemeOption(
                    title: 'System Automatic',
                    icon: Icons.brightness_auto_outlined,
                    mode: ThemeMode.system,
                    currentMode: currentMode,
                    onSelected: (mode) {
                      themeProvider.setThemeMode(mode);
                      setDialogState(() {});
                    },
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: OpenCodeColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Done',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildThemeOption({
    required String title,
    required IconData icon,
    required ThemeMode mode,
    required ThemeMode currentMode,
    required ValueChanged<ThemeMode> onSelected,
  }) {
    final isSelected = mode == currentMode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;

    return InkWell(
      onTap: () => onSelected(mode),
      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? OpenCodeColors.primary.withValues(alpha: 0.12)
              : (isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.canvasParchment),
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedMd),
          border: Border.all(
            color: isSelected ? OpenCodeColors.primary : borderColor,
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? OpenCodeColors.primary : (isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  color: isSelected ? OpenCodeColors.primary : textColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 14.5,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_rounded, color: OpenCodeColors.primary, size: 18),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSignOut() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.canvas;
    final textColor = isDark ? OpenCodeColors.onDark : OpenCodeColors.ink;
    final muteColor = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedLg),
          side: BorderSide(
            color: isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline,
            width: 0.8,
          ),
        ),
        title: Text(
          'Sign Out',
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: -0.3,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out of your account?',
          style: GoogleFonts.inter(
            color: muteColor,
            fontSize: 14.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: OpenCodeColors.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
              ),
              elevation: 0,
            ),
            child: Text(
              'Sign Out',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseAuth.instance.signOut();
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error signing out: $e',
                style: GoogleFonts.inter(),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? OpenCodeColors.surfaceDark : OpenCodeColors.canvas;
    final cardBg = isDark ? OpenCodeColors.surfaceDarkTile1 : OpenCodeColors.canvasParchment;
    final borderColor = isDark ? OpenCodeColors.hairlineDark : OpenCodeColors.hairline;
    final muteColor = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;

    final currentMode = themeProvider.themeMode;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 17,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // ── Apple Segmented Theme Switcher Card ─────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(OpenCodeTheme.roundedLg),
              border: Border.all(color: borderColor, width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'APPEARANCE',
                      style: GoogleFonts.inter(
                        color: muteColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: OpenCodeColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                      ),
                      child: Text(
                        currentMode == ThemeMode.light
                            ? 'Light'
                            : currentMode == ThemeMode.dark
                                ? 'Dark'
                                : 'Auto',
                        style: GoogleFonts.inter(
                          color: OpenCodeColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // iOS Segmented Pill Row
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? OpenCodeColors.surfaceDarkTile2 : OpenCodeColors.surfacePearl,
                    borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildThemeSegmentButton(
                          label: 'Light',
                          icon: Icons.light_mode_outlined,
                          isSelected: currentMode == ThemeMode.light,
                          onTap: () => themeProvider.setThemeMode(ThemeMode.light),
                        ),
                      ),
                      Expanded(
                        child: _buildThemeSegmentButton(
                          label: 'Dark',
                          icon: Icons.dark_mode_outlined,
                          isSelected: currentMode == ThemeMode.dark,
                          onTap: () => themeProvider.setThemeMode(ThemeMode.dark),
                        ),
                      ),
                      Expanded(
                        child: _buildThemeSegmentButton(
                          label: 'Auto',
                          icon: Icons.brightness_auto_outlined,
                          isSelected: currentMode == ThemeMode.system,
                          onTap: () => themeProvider.setThemeMode(ThemeMode.system),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(
              'GENERAL',
              style: GoogleFonts.inter(
                color: muteColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 6),

          // ── Settings Tiles ────────────────────────────
          for (int index = 0; index < _settings.length; index++) ...[
            SlideTransition(
              position: _offsetAnimations[index],
              child: FadeTransition(
                opacity: _controllers[index],
                child: GlassTile(
                  icon: _settings[index]['icon'],
                  title: _settings[index]['title'],
                  onTap: () {
                    final title = _settings[index]['title'];
                    if (title == 'Sign Out') {
                      _handleSignOut();
                    } else if (title == 'Appearance & Theme') {
                      _showThemeDialog();
                    } else {
                      debugPrint('Tapped: $title');
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildThemeSegmentButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? OpenCodeColors.surfaceDarkTile1 : Colors.white;
    final activeText = isDark ? Colors.white : OpenCodeColors.ink;
    final inactiveText = isDark ? OpenCodeColors.onDarkMute : OpenCodeColors.mute;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(OpenCodeTheme.roundedPill),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? OpenCodeColors.primary : inactiveText,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? activeText : inactiveText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
