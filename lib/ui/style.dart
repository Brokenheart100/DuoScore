import 'package:flutter/material.dart';

/// Semantic colors for one brightness. Widgets read these through
/// `context.colors`; custom painters receive the palette or fixed page colors.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.teal,
    required this.onTeal,
    required this.ink,
    required this.muted,
    required this.paper,
    required this.surface,
    required this.line,
    required this.mint,
    required this.hero,
    required this.canvas,
    required this.page,
    required this.warning,
    required this.error,
    required this.danger,
    required this.onDanger,
    required this.shadow,
    required this.heroEnd,
    required this.surfaceAlt,
    required this.accent,
    required this.accentSoft,
  });

  static const light = AppPalette(
    teal: Color(0xff116b60),
    onTeal: Colors.white,
    ink: Color(0xff192f32),
    muted: Color(0xff586c71),
    paper: Color(0xfff7f9f8),
    surface: Colors.white,
    line: Color(0xffdce4e2),
    mint: Color(0xffdef2eb),
    hero: Color(0xffe0f1ea),
    canvas: Color(0xffe2e8e8),
    page: Colors.white,
    warning: Color(0xffa34418),
    error: Color(0xffb3261e),
    danger: Color(0xff9c3727),
    onDanger: Colors.white,
    shadow: Color(0x280e242d),
    heroEnd: Color(0xfff2f3e7),
    surfaceAlt: Color(0xffeef3f1),
    accent: Color(0xff9a5a08),
    accentSoft: Color(0xfffbefd9),
  );

  static const dark = AppPalette(
    teal: Color(0xff5fd6c2),
    onTeal: Color(0xff04211d),
    ink: Color(0xffe7f0ee),
    muted: Color(0xff9fb3af),
    paper: Color(0xff0f1716),
    surface: Color(0xff162422),
    line: Color(0xff3a5450),
    mint: Color(0xff173a34),
    hero: Color(0xff173029),
    canvas: Color(0xff0b1110),
    page: Colors.white,
    warning: Color(0xffffb36b),
    error: Color(0xffff9e8e),
    danger: Color(0xff9c3727),
    onDanger: Colors.white,
    shadow: Color(0x99000000),
    heroEnd: Color(0xff1e2e28),
    surfaceAlt: Color(0xff1c2f2c),
    accent: Color(0xfff2c078),
    accentSoft: Color(0xff33291a),
  );

  final Color teal, onTeal, ink, muted, paper, surface, line, mint;
  final Color hero, canvas, page, warning, error, danger, onDanger, shadow;
  final Color heroEnd, surfaceAlt, accent, accentSoft;

  @override
  AppPalette copyWith({
    Color? teal,
    Color? onTeal,
    Color? ink,
    Color? muted,
    Color? paper,
    Color? surface,
    Color? line,
    Color? mint,
    Color? hero,
    Color? canvas,
    Color? page,
    Color? warning,
    Color? error,
    Color? danger,
    Color? onDanger,
    Color? shadow,
    Color? heroEnd,
    Color? surfaceAlt,
    Color? accent,
    Color? accentSoft,
  }) => AppPalette(
    teal: teal ?? this.teal,
    onTeal: onTeal ?? this.onTeal,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    paper: paper ?? this.paper,
    surface: surface ?? this.surface,
    line: line ?? this.line,
    mint: mint ?? this.mint,
    hero: hero ?? this.hero,
    canvas: canvas ?? this.canvas,
    page: page ?? this.page,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    shadow: shadow ?? this.shadow,
    heroEnd: heroEnd ?? this.heroEnd,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    accent: accent ?? this.accent,
    accentSoft: accentSoft ?? this.accentSoft,
  );

  @override
  AppPalette lerp(covariant ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      teal: Color.lerp(teal, other.teal, t)!,
      onTeal: Color.lerp(onTeal, other.onTeal, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      line: Color.lerp(line, other.line, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      page: Color.lerp(page, other.page, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

const _uiFont = 'Segoe UI';
const _uiFallback = <String>['Microsoft YaHei UI'];

/// Builds the Material theme for [brightness] and attaches [AppPalette].
ThemeData buildAppTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: p.teal, brightness: brightness)
      .copyWith(
        primary: p.teal,
        onPrimary: p.onTeal,
        secondary: p.teal,
        onSecondary: p.onTeal,
        secondaryContainer: p.mint,
        onSecondaryContainer: p.ink,
        surface: p.surface,
        onSurface: p.ink,
        onSurfaceVariant: p.muted,
        outline: p.line,
        outlineVariant: p.line,
        error: p.error,
        onError: dark ? const Color(0xff3b0a06) : Colors.white,
      );
  final inputRadius = BorderRadius.circular(10);
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.paper,
    canvasColor: p.paper,
    cardColor: p.surface,
    dividerColor: p.line,
    fontFamily: _uiFont,
    fontFamilyFallback: _uiFallback,
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 450),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: TextStyle(
        color: p.paper,
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: p.line),
        minimumSize: const Size(0, 40),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.paper,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      hintStyle: TextStyle(color: p.muted),
      labelStyle: TextStyle(color: p.muted),
      floatingLabelStyle: TextStyle(color: p.teal),
      border: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: p.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: p.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: p.teal, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: p.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: p.error, width: 1.6),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: p.line.withValues(alpha: .5)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.paper,
      selectedColor: p.mint,
      disabledColor: p.surfaceAlt,
      side: BorderSide(color: p.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: TextStyle(color: p.ink, fontSize: 13),
      secondaryLabelStyle: TextStyle(
        color: p.teal,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      brightness: brightness,
      showCheckmark: false,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.line.withValues(alpha: .8)),
      ),
      titleTextStyle: TextStyle(
        color: p.ink,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        fontFamily: _uiFont,
        fontFamilyFallback: _uiFallback,
      ),
      contentTextStyle: TextStyle(color: p.ink, fontSize: 14, height: 1.55),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: p.line.withValues(alpha: .8)),
      ),
      textStyle: TextStyle(
        color: p.ink,
        fontSize: 14,
        fontFamily: _uiFont,
        fontFamilyFallback: _uiFallback,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? p.surfaceAlt : p.ink,
      contentTextStyle: TextStyle(
        color: dark ? p.ink : Colors.white,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
      ),
      actionTextColor: dark ? p.teal : const Color(0xff8fe3d5),
      elevation: 6,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: dark ? BorderSide(color: p.line) : BorderSide.none,
      ),
    ),
    dividerTheme: DividerThemeData(color: p.line),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.teal,
      linearTrackColor: p.mint,
      circularTrackColor: p.mint,
      linearMinHeight: 3,
      borderRadius: BorderRadius.circular(4),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(7),
      radius: const Radius.circular(4),
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.dragged)
            ? p.muted.withValues(alpha: .75)
            : p.muted.withValues(alpha: .42),
      ),
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      crossAxisMargin: 2,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.teal,
      selectionColor: p.teal.withValues(alpha: .28),
      selectionHandleColor: p.teal,
    ),
    extensions: [p],
  );
}

/// App mark: a gradient tile with a note glyph, paired with the wordmark.
class Brand extends StatelessWidget {
  const Brand({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [Color(0xff8ff0df), Color(0xff2fb8a3)]
                  : const [Color(0xff1b8a7c), Color(0xff0d5a51)],
            ),
            borderRadius: BorderRadius.circular(11),
            boxShadow: [
              BoxShadow(
                color: p.teal.withValues(alpha: dark ? .28 : .32),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.music_note_rounded,
            size: 24,
            color: dark ? const Color(0xff04211d) : Colors.white,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 11),
          Text(
            'DuoScore',
            style: TextStyle(
              color: p.ink,
              fontFamily: _uiFont,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
              height: 1,
            ),
          ),
        ],
      ],
    );
  }
}
