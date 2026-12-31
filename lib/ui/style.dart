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
  );

  final Color teal, onTeal, ink, muted, paper, surface, line, mint;
  final Color hero, canvas, page, warning, error, danger, onDanger, shadow;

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
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// Builds the Material theme for [brightness] and attaches [AppPalette].
ThemeData buildAppTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final scheme = ColorScheme.fromSeed(seedColor: p.teal, brightness: brightness)
      .copyWith(
        primary: p.teal,
        onPrimary: p.onTeal,
        secondary: p.teal,
        onSecondary: p.onTeal,
        surface: p.surface,
        onSurface: p.ink,
        onSurfaceVariant: p.muted,
        outline: p.line,
        outlineVariant: p.line,
        error: p.error,
      );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.paper,
    canvasColor: p.paper,
    cardColor: p.surface,
    dividerColor: p.line,
    fontFamily: 'Microsoft YaHei UI',
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 450),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        minimumSize: const Size(0, 42),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(color: p.line),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.teal,
      selectionColor: p.teal.withValues(alpha: .28),
      selectionHandleColor: p.teal,
    ),
    extensions: [p],
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: p.teal,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.music_note_rounded, size: 25, color: p.onTeal),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          Text(
            'DuoScore',
            style: TextStyle(
              color: p.ink,
              fontFamily: 'Segoe UI',
              fontSize: 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -.7,
            ),
          ),
        ],
      ],
    );
  }
}
