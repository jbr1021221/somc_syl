import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colour tokens copied from the Stitch "SOMC Planner Design System".
class Pal {
  final Color bg, card, low, container, high, onSurface, onVar, outline, outlineVar;
  final Color primary, onPrimary, primaryC, onPrimaryC;
  final Color secondary, secC, onSecC;
  final Color tertiary, tertC, onTertC;
  final Color error;
  const Pal({
    required this.bg,
    required this.card,
    required this.low,
    required this.container,
    required this.high,
    required this.onSurface,
    required this.onVar,
    required this.outline,
    required this.outlineVar,
    required this.primary,
    required this.onPrimary,
    required this.primaryC,
    required this.onPrimaryC,
    required this.secondary,
    required this.secC,
    required this.onSecC,
    required this.tertiary,
    required this.tertC,
    required this.onTertC,
    required this.error,
  });

  static const light = Pal(
    bg: Color(0xFFF8FAFC),
    card: Color(0xFFFFFFFF),
    low: Color(0xFFF1F5F9),
    container: Color(0xFFE2E8F0),
    high: Color(0xFFCBD5E1),
    onSurface: Color(0xFF0F172A),
    onVar: Color(0xFF475569),
    outline: Color(0xFF64748B),
    outlineVar: Color(0xFFCBD5E1),
    primary: Color(0xFF0F766E),
    onPrimary: Color(0xFFFFFFFF),
    primaryC: Color(0xFFCCFBF1),
    onPrimaryC: Color(0xFF042F2E),
    secondary: Color(0xFF7F1D1D),
    secC: Color(0xFFFEE2E2),
    onSecC: Color(0xFF450A0A),
    tertiary: Color(0xFFB45309),
    tertC: Color(0xFFFEF3C7),
    onTertC: Color(0xFF78350F),
    error: Color(0xFFBA1A1A),
  );

  static const dark = Pal(
    bg: Color(0xFF0B131E),
    card: Color(0xFF111B29),
    low: Color(0xFF182334),
    container: Color(0xFF222F44),
    high: Color(0xFF2C3B54),
    onSurface: Color(0xFFE2E8F0),
    onVar: Color(0xFF9FACBF),
    outline: Color(0xFF64748B),
    outlineVar: Color(0xFF334155),
    primary: Color(0xFF5EEAD4),
    onPrimary: Color(0xFF042F2E),
    primaryC: Color(0xFF0F766E),
    onPrimaryC: Color(0xFFCCFBF1),
    secondary: Color(0xFFFCA5A5),
    secC: Color(0xFF7F1D1D),
    onSecC: Color(0xFFFEE2E2),
    tertiary: Color(0xFFFCD34D),
    tertC: Color(0xFF92400E),
    onTertC: Color(0xFFFEF3C7),
    error: Color(0xFFFFB4AB),
  );
}

extension PalCtx on BuildContext {
  Pal get pal =>
      Theme.of(this).brightness == Brightness.dark ? Pal.dark : Pal.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// Subject colour family (foreground, container, on-container).
class SubjectStyle {
  final Color fg, container, onContainer;
  const SubjectStyle(this.fg, this.container, this.onContainer);
}

const _light = <String, SubjectStyle>{
  'anatomy': SubjectStyle(Color(0xFFBF0715), Color(0xFFFFDAD6), Color(0xFF410002)),
  'physiology': SubjectStyle(Color(0xFF0053DB), Color(0xFFDBE1FF), Color(0xFF00174B)),
  'biochemistry': SubjectStyle(Color(0xFF006E2D), Color(0xFFDCFCE7), Color(0xFF002109)),
  'pharmacology': SubjectStyle(Color(0xFF861FDD), Color(0xFFF3E8FF), Color(0xFF2C0051)),
  'forensic': SubjectStyle(Color(0xFF475569), Color(0xFFF1F5F9), Color(0xFF1E293B)),
  'pathology': SubjectStyle(Color(0xFFBA0060), Color(0xFFFCE7F3), Color(0xFF3F001C)),
  'microbiology': SubjectStyle(Color(0xFFA73A00), Color(0xFFFFEDD5), Color(0xFF370E00)),
  'medicine': SubjectStyle(Color(0xFF006A61), Color(0xFFCCFBF1), Color(0xFF00201D)),
  'surgery': SubjectStyle(Color(0xFF4D44E3), Color(0xFFE0E7FF), Color(0xFF0F0069)),
  // Not in the original nine – added for Phase III/IV subjects.
  'community': SubjectStyle(Color(0xFF0E7490), Color(0xFFCFFAFE), Color(0xFF083344)),
  'obgyn': SubjectStyle(Color(0xFF4D7C0F), Color(0xFFECFCCB), Color(0xFF1A2E05)),
};

const _dark = <String, SubjectStyle>{
  'anatomy': SubjectStyle(Color(0xFFFFB4AB), Color(0xFF93000B), Color(0xFFFFDAD6)),
  'physiology': SubjectStyle(Color(0xFFB4C5FF), Color(0xFF003EA8), Color(0xFFDBE1FF)),
  'biochemistry': SubjectStyle(Color(0xFF86EFAC), Color(0xFF005320), Color(0xFFDCFCE7)),
  'pharmacology': SubjectStyle(Color(0xFFDDB8FF), Color(0xFF6800B4), Color(0xFFF3E8FF)),
  'forensic': SubjectStyle(Color(0xFFCBD5E1), Color(0xFF334155), Color(0xFFF1F5F9)),
  'pathology': SubjectStyle(Color(0xFFFFB1C7), Color(0xFF8E0048), Color(0xFFFCE7F3)),
  'microbiology': SubjectStyle(Color(0xFFFDBA74), Color(0xFF7F2B00), Color(0xFFFFEDD5)),
  'medicine': SubjectStyle(Color(0xFF5EEAD4), Color(0xFF005049), Color(0xFFCCFBF1)),
  'surgery': SubjectStyle(Color(0xFFC7D2FE), Color(0xFF3323CC), Color(0xFFE0E7FF)),
  'community': SubjectStyle(Color(0xFF67E8F9), Color(0xFF155E75), Color(0xFFCFFAFE)),
  'obgyn': SubjectStyle(Color(0xFFBEF264), Color(0xFF3F6212), Color(0xFFECFCCB)),
};

SubjectStyle subjectStyle(BuildContext c, String id) {
  final m = c.isDark ? _dark : _light;
  return m[id] ?? m['forensic']!;
}

const Map<String, String> kSubjectNames = {
  'anatomy': 'Anatomy',
  'physiology': 'Physiology',
  'biochemistry': 'Biochemistry',
  'pharmacology': 'Pharmacology',
  'forensic': 'Forensic Medicine & Toxicology',
  'pathology': 'Pathology',
  'microbiology': 'Microbiology',
  'community': 'Community Medicine',
  'medicine': 'Medicine & Allied',
  'surgery': 'Surgery & Allied',
  'obgyn': 'Obstetrics & Gynaecology',
};

String subjectShort(String id) {
  switch (id) {
    case 'forensic':
      return 'Forensic Med.';
    case 'community':
      return 'Community Med.';
    case 'medicine':
      return 'Medicine';
    case 'surgery':
      return 'Surgery';
    case 'obgyn':
      return 'Obs & Gynae';
    default:
      return kSubjectNames[id] ?? id;
  }
}

const Map<String, String> kKindLabels = {
  'lecture': 'Lecture',
  'tutorial': 'Tutorial / Practical',
  'dissection': 'Dissection',
  'histology': 'Histology',
  'integrated': 'Integrated',
  'generic': 'Generic Topic',
};

// ---------------------------------------------------------------- text styles
TextStyle poppins(double size, FontWeight w, Color c, {double? height, double? ls}) =>
    GoogleFonts.poppins(
        fontSize: size, fontWeight: w, color: c, height: height, letterSpacing: ls);

TextStyle inter(double size, FontWeight w, Color c, {double? height, double? ls}) =>
    GoogleFonts.inter(
        fontSize: size, fontWeight: w, color: c, height: height, letterSpacing: ls);

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  final scheme = ColorScheme(
    brightness: b,
    primary: p.primary,
    onPrimary: p.onPrimary,
    primaryContainer: p.primaryC,
    onPrimaryContainer: p.onPrimaryC,
    secondary: p.secondary,
    onSecondary: b == Brightness.dark ? const Color(0xFF450A0A) : Colors.white,
    secondaryContainer: p.secC,
    onSecondaryContainer: p.onSecC,
    tertiary: p.tertiary,
    onTertiary: b == Brightness.dark ? const Color(0xFF451A03) : Colors.white,
    tertiaryContainer: p.tertC,
    onTertiaryContainer: p.onTertC,
    error: p.error,
    onError: b == Brightness.dark ? const Color(0xFF690005) : Colors.white,
    surface: p.bg,
    onSurface: p.onSurface,
    onSurfaceVariant: p.onVar,
    outline: p.outline,
    outlineVariant: p.outlineVar,
    surfaceContainerLowest: p.card,
    surfaceContainerLow: p.low,
    surfaceContainer: p.container,
    surfaceContainerHigh: p.high,
  );
  final base = ThemeData(brightness: b, useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: p.onSurface, displayColor: p.onSurface),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: poppins(18, FontWeight.w600, p.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.card,
      indicatorColor: p.primaryC,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => inter(
          12,
          FontWeight.w600,
          s.contains(WidgetState.selected) ? p.primary : p.onVar)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? p.onPrimaryC : p.onVar)),
    ),
    dividerColor: p.outlineVar,
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: p.card,
      selectedColor: p.primaryC,
      labelStyle: inter(13, FontWeight.w600, p.onSurface),
      side: BorderSide(color: p.outlineVar),
      shape: const StadiumBorder(),
    ),
  );
}
