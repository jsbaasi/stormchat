import 'package:material_ui/material_ui.dart';

/// Tokens from design.stormblessed.fr, by hand.
abstract final class Sb {
  static const bg = Color(0xFF1B1C1B);
  static const surface = Color(0xFF1F201F);
  static const band = Color(0xFF242624);
  static const hover = Color(0xFF2A2D2A);
  static const selected = Color(0xFF233023);
  static const border = Color(0xFF363936);

  static const text = Color(0xFFDCDCCC);
  static const textMuted = Color(0xFFA3A89E);
  static const textDim = Color(0xFF8A9086);
  static const accent = Color(0xFF6FD36F);
  static const accentDim = Color(0xFF3D7A3D);
  static const warn = Color(0xFFE0B45A);
  static const danger = Color(0xFFE57373);

  static const font = 'JetBrains Mono';
}

const sbColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Sb.accent,
  onPrimary: Sb.bg,
  primaryContainer: Sb.hover,
  onPrimaryContainer: Sb.text,
  primaryFixed: Sb.accent,
  primaryFixedDim: Sb.accent,
  onPrimaryFixed: Sb.bg,
  onPrimaryFixedVariant: Sb.bg,
  secondary: Sb.textMuted,
  onSecondary: Sb.bg,
  secondaryContainer: Sb.hover,
  onSecondaryContainer: Sb.text,
  tertiary: Sb.textMuted,
  onTertiary: Sb.bg,
  tertiaryContainer: Sb.band,
  onTertiaryContainer: Sb.accent,
  error: Sb.danger,
  onError: Sb.bg,
  errorContainer: Sb.band,
  onErrorContainer: Sb.danger,
  surface: Sb.bg,
  onSurface: Sb.text,
  onSurfaceVariant: Sb.textMuted,
  surfaceDim: Sb.bg,
  surfaceBright: Sb.hover,
  surfaceContainerLowest: Sb.bg,
  surfaceContainerLow: Sb.surface,
  surfaceContainer: Sb.surface,
  surfaceContainerHigh: Sb.band,
  surfaceContainerHighest: Sb.hover,
  outline: Sb.textDim,
  outlineVariant: Sb.border,
  inverseSurface: Sb.band,
  onInverseSurface: Sb.text,
  inversePrimary: Sb.accent,
  surfaceTint: Colors.transparent,
  shadow: Colors.black,
  scrim: Colors.black,
);

const _square = RoundedRectangleBorder();
const _bordered = RoundedRectangleBorder(side: BorderSide(color: Sb.border));

ButtonStyle _button(Color color) => ButtonStyle(
  shape: const WidgetStatePropertyAll(_square),
  side: const WidgetStatePropertyAll(BorderSide(color: Sb.border)),
  backgroundColor: const WidgetStatePropertyAll(Sb.bg),
  foregroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled) ? Sb.textDim : color,
  ),
  elevation: const WidgetStatePropertyAll(0),
  textStyle: const WidgetStatePropertyAll(
    TextStyle(fontFamily: Sb.font, fontSize: 14),
  ),
);

/// What upstream leaves to Material: round shapes, ripples and filled buttons.
ThemeData sbTheme(ThemeData base) => base.copyWith(
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  scaffoldBackgroundColor: Sb.bg,
  canvasColor: Sb.bg,
  dividerColor: Sb.border,
  textTheme: base.textTheme.apply(
    bodyColor: Sb.text,
    displayColor: Sb.text,
    fontFamily: Sb.font,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: _button(Sb.accent).copyWith(
      padding: const WidgetStatePropertyAll(EdgeInsets.all(16)),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(style: _button(Sb.accent)),
  outlinedButtonTheme: OutlinedButtonThemeData(style: _button(Sb.textMuted)),
  textButtonTheme: const TextButtonThemeData(
    style: ButtonStyle(shape: WidgetStatePropertyAll(_square)),
  ),
  iconButtonTheme: const IconButtonThemeData(
    style: ButtonStyle(shape: WidgetStatePropertyAll(_square)),
  ),
  segmentedButtonTheme: SegmentedButtonThemeData(
    style: SegmentedButton.styleFrom(
      shape: _square,
      side: const BorderSide(color: Sb.border),
      foregroundColor: Sb.textMuted,
      selectedForegroundColor: Sb.text,
      selectedBackgroundColor: Sb.selected,
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    shape: _bordered,
    backgroundColor: Sb.bg,
    foregroundColor: Sb.accent,
    elevation: 0,
    highlightElevation: 0,
  ),
  cardTheme: const CardThemeData(shape: _bordered, elevation: 0),
  dialogTheme: const DialogThemeData(
    shape: _bordered,
    backgroundColor: Sb.surface,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    shape: _bordered,
    backgroundColor: Sb.surface,
  ),
  popupMenuTheme: const PopupMenuThemeData(
    shape: _bordered,
    color: Sb.surface,
    elevation: 0,
  ),
  snackBarTheme: base.snackBarTheme.copyWith(
    shape: _bordered,
    backgroundColor: Sb.band,
    contentTextStyle: const TextStyle(fontFamily: Sb.font, color: Sb.text),
    elevation: 0,
  ),
  navigationBarTheme: const NavigationBarThemeData(indicatorShape: _square),
  navigationRailTheme: const NavigationRailThemeData(indicatorShape: _square),
  tooltipTheme: const TooltipThemeData(
    decoration: BoxDecoration(
      color: Sb.band,
      border: Border.fromBorderSide(BorderSide(color: Sb.border)),
    ),
    textStyle: TextStyle(fontFamily: Sb.font, fontSize: 12, color: Sb.text),
  ),
  checkboxTheme: const CheckboxThemeData(shape: _square),
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: Sb.accent,
    selectionColor: Sb.accentDim,
    selectionHandleColor: Sb.accent,
  ),
);
