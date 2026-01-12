import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeSet {
  final ThemeData light;
  final ThemeData dark;
  ThemeSet({required this.light, required this.dark});
}

class AppTheme {
  static const String classicLight = 'Classic Light';
  static const String midnightDark = 'Midnight Dark';
  static const String forestGreen = 'Forest Green';
  static const String oceanBlue = 'Ocean Blue';
  static const String sunsetOrange = 'Sunset Orange';
  static const String royalPurple = 'Royal Purple';
  static const String rosePink = 'Rose Pink';
  static const String solarYellow = 'Solar Yellow';
  static const String slateGrey = 'Slate Grey';
  static const String tealMint = 'Teal Mint';
  static const String cyberNeon = 'Cyber Neon';
  static const String ios26 = 'iOS 26';

  static final Map<String, ThemeSet> themes = {
    classicLight: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF3B82F6),
        secondary: const Color(0xFF60A5FA),
        background: const Color(0xFFF8FAFC),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF1E293B),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFF3B82F6),
        secondary: const Color(0xFF60A5FA),
        background: const Color(0xFF0F172A),
        card: const Color(0xFF1E293B),
        text: const Color(0xFFF8FAFC),
        isDark: true,
      ),
    ),
    midnightDark: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF8B5CF6),
        secondary: const Color(0xFFA78BFA),
        background: const Color(0xFFFAF5FF),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF581C87),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFF8B5CF6),
        secondary: const Color(0xFFA78BFA),
        background: const Color(0xFF0F172A),
        card: const Color(0xFF1E293B),
        text: const Color(0xFFF8FAFC),
        isDark: true,
      ),
    ),
    forestGreen: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF15803D),
        secondary: const Color(0xFF22C55E),
        background: const Color(0xFFF0FDF4),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF14532D),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFF22C55E),
        secondary: const Color(0xFF4ADE80),
        background: const Color(0xFF052e16),
        card: const Color(0xFF14532D),
        text: const Color(0xFFDCFCE7),
        isDark: true,
      ),
    ),
    oceanBlue: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF0EA5E9),
        secondary: const Color(0xFF38BDF8),
        background: const Color(0xFFF0F9FF),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF0C4A6E),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFF38BDF8),
        secondary: const Color(0xFF7DD3FC),
        background: const Color(0xFF082f49),
        card: const Color(0xFF0C4A6E),
        text: const Color(0xFFE0F2FE),
        isDark: true,
      ),
    ),
    sunsetOrange: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFFEA580C),
        secondary: const Color(0xFFFB923C),
        background: const Color(0xFFFFF7ED),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF7C2D12),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFFFB923C),
        secondary: const Color(0xFFFDBA74),
        background: const Color(0xFF2d1209),
        card: const Color(0xFF7C2D12),
        text: const Color(0xFFFFEDD5),
        isDark: true,
      ),
    ),
    royalPurple: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF9333EA),
        secondary: const Color(0xFFC084FC),
        background: const Color(0xFFFAF5FF),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF581C87),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFFC084FC),
        secondary: const Color(0xFFD8B4FE),
        background: const Color(0xFF2e1065),
        card: const Color(0xFF581C87),
        text: const Color(0xFFF3E8FF),
        isDark: true,
      ),
    ),
    rosePink: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFFE11D48),
        secondary: const Color(0xFFFB7185),
        background: const Color(0xFFFFF1F2),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF881337),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFFFB7185),
        secondary: const Color(0xFFFDA4AF),
        background: const Color(0xFF4c0519),
        card: const Color(0xFF881337),
        text: const Color(0xFFFFE4E6),
        isDark: true,
      ),
    ),
    solarYellow: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFFEAB308),
        secondary: const Color(0xFFFACC15),
        background: const Color(0xFFFEFCE8),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF422006),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFFFACC15),
        secondary: const Color(0xFFFDE047),
        background: const Color(0xFF422006),
        card: const Color(0xFF713F12),
        text: const Color(0xFFFEF9C3),
        isDark: true,
      ),
    ),
    slateGrey: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF475569),
        secondary: const Color(0xFF94A3B8),
        background: const Color(0xFFF8FAFC),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF0F172A),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFF94A3B8),
        secondary: const Color(0xFFCBD5E1),
        background: const Color(0xFF0F172A),
        card: const Color(0xFF1E293B),
        text: const Color(0xFFF1F5F9),
        isDark: true,
      ),
    ),
    tealMint: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF0D9488),
        secondary: const Color(0xFF2DD4BF),
        background: const Color(0xFFF0FDFA),
        card: const Color(0xFFFFFFFF),
        text: const Color(0xFF134E4A),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFF2DD4BF),
        secondary: const Color(0xFF5EEAD4),
        background: const Color(0xFF042f2e),
        card: const Color(0xFF134E4A),
        text: const Color(0xFFCCFBF1),
        isDark: true,
      ),
    ),
    cyberNeon: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF39FF14), // Neon Green
        secondary: const Color(0xFFCCFF00),
        background: const Color(0xFFFFFFFF),
        card: const Color(0xFFF5F5F5),
        text: const Color(0xFF000000),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFFCCFF00), // Neon Lime
        secondary: const Color(0xFF00FFCC), // Neon Cyan
        background: const Color(0xFF000000), // Pure Black
        card: const Color(0xFF111111), // Dark Grey
        text: const Color(0xFFCCFF00),
        isDark: true,
      ),
    ),
    ios26: ThemeSet(
      light: _buildTheme(
        primary: const Color(0xFF007AFF), // iOS Blue
        secondary: const Color(0xFF5AC8FA), // iOS Azure
        background: const Color(0xFFF2F2F7), // iOS System Background
        card: Colors.white, 
        text: const Color(0xFF1C1C1E),
        isDark: false,
      ),
      dark: _buildTheme(
        primary: const Color(0xFF0A84FF), // iOS Light Blue
        secondary: const Color(0xFF64D2FF), // iOS Light Azure
        background: const Color(0xFF000000), // Pure Black
        card: const Color(0xFF1C1C1E),
        text: Colors.white,
        isDark: true,
      ),
    ),
  };

  static ThemeData _buildTheme({
    required Color primary,
    required Color secondary,
    required Color background,
    required Color card,
    required Color text,
    required bool isDark,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: primary,
      secondary: secondary,
      surface: isDark ? Color.alphaBlend(Colors.white.withOpacity(0.05), card) : background,
      onSurface: text,
      onPrimary: isDark ? Colors.black : Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? card.withOpacity(0.95) : card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: GoogleFonts.poppins(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: GoogleFonts.poppins(
          color: text.withOpacity(0.8),
          fontSize: 16,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? card : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: text),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: isDark ? Colors.black : Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary, width: 1.5),
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.05) : card.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        hintStyle: TextStyle(color: text.withOpacity(0.4)),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: isDark ? const BorderSide(color: Colors.white10) : BorderSide.none,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: text.withOpacity(0.1),
        thickness: 1,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ).apply(
        bodyColor: text,
        displayColor: text,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: secondary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent, // Usually wrapped in Glass
        indicatorColor: secondary.withOpacity(0.2),
        labelTextStyle: MaterialStateProperty.all(
          TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: text),
        ),
        iconTheme: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return IconThemeData(color: primary);
          }
          return IconThemeData(color: text.withOpacity(0.5));
        }),
      ),
    );
  }
}
