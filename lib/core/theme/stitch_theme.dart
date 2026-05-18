// Stitch Design System — "The Serene Interface / Digital Sanctuary"
// Source project: 556661483420822706
// Color variant: TONAL_SPOT | Custom seed: #1E7A63 | Mode: LIGHT
// Roundness: ROUND_FULL | Spacing scale: 3 | Fonts: Manrope (display/headline) + Inter (body/label)
//
// Rules encoded from design system:
//   - No 1px borders: boundaries via tonal background shifts only
//   - Ghost border fallback: outline_variant at 15% opacity
//   - Shadows: tinted with on_surface (#32323b), never pure black
//   - Minimum corner radius: 8px (no sharp edges anywhere)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Raw token constants ───────────────────────────────────────────────────

abstract final class WanderlyColors {
  // Primary — Premium Vibrant Green
  static const Color primary              = Color(0xFF00C853);
  static const Color onPrimary            = Color(0xFFFFFFFF);
  static const Color primaryContainer     = Color(0xFFE8F5E9);
  static const Color onPrimaryContainer   = Color(0xFF1B5E20);
  static const Color primaryFixed         = Color(0xFFC8E6C9);
  static const Color primaryFixedDim      = Color(0xFFA5D6A7);
  static const Color onPrimaryFixed       = Color(0xFF003300);
  static const Color onPrimaryFixedVar    = Color(0xFF2E7D32);
  static const Color primaryDim           = Color(0xFF00A243);

  // Secondary — Harmonious Forest Green
  static const Color secondary              = Color(0xFF388E3C);
  static const Color onSecondary            = Color(0xFFFFFFFF);
  static const Color secondaryContainer     = Color(0xFFC8E6C9);
  static const Color onSecondaryContainer   = Color(0xFF1B5E20);
  static const Color secondaryFixed         = Color(0xFFC8E6C9);
  static const Color secondaryFixedDim      = Color(0xFFA5D6A7);
  static const Color onSecondaryFixed       = Color(0xFF003300);
  static const Color onSecondaryFixedVar    = Color(0xFF2E7D32);
  static const Color secondaryDim           = Color(0xFF2E7D32);

  // Tertiary — Warm Golden Amber Accent
  static const Color tertiary              = Color(0xFFFBC02D);
  static const Color onTertiary            = Color(0xFFFFFFFF);
  static const Color tertiaryContainer     = Color(0xFFFFF9C4);
  static const Color onTertiaryContainer   = Color(0xFFF57F17);
  static const Color tertiaryFixed         = Color(0xFFFFF9C4);
  static const Color tertiaryFixedDim      = Color(0xFFFFF59D);
  static const Color onTertiaryFixed       = Color(0xFF5D4037);
  static const Color onTertiaryFixedVar    = Color(0xFF8D6E63);
  static const Color tertiaryDim           = Color(0xFFFBC02D);

  // Error
  static const Color error              = Color(0xFFA8364B);
  static const Color onError            = Color(0xFFFFF7F7);
  static const Color errorContainer     = Color(0xFFF97386);
  static const Color onErrorContainer   = Color(0xFF6E0523);
  static const Color errorDim           = Color(0xFF6B0221);

  // Surface Hierarchy (Tonal Architecture — base → overlay order)
  static const Color background               = Color(0xFFFAFAFA); // Base layer
  static const Color onBackground             = Color(0xFF1A1A1A);
  static const Color surface                  = Color(0xFFFAFAFA); // Base layer
  static const Color surfaceBright            = Color(0xFFFAFAFA);
  static const Color surfaceDim               = Color(0xFFECEFF1);
  static const Color onSurface               = Color(0xFF1A1A1A); // Sleek dark charcoal, never pure black
  static const Color surfaceVariant           = Color(0xFFECEFF1);
  static const Color onSurfaceVariant         = Color(0xFF546E7A);
  static const Color surfaceTint              = Color(0xFF00C853);
  static const Color surfaceContainerLowest   = Color(0xFFFFFFFF); // Cards/foreground
  static const Color surfaceContainerLow      = Color(0xFFF5F7F8); // Secondary sections
  static const Color surfaceContainer         = Color(0xFFEDF0F2); // Primary sections
  static const Color surfaceContainerHigh     = Color(0xFFE4E8EB); // Input fills
  static const Color surfaceContainerHighest  = Color(0xFFDBE0E4); // Interactive overlays

  // Inverse
  static const Color inverseSurface    = Color(0xFF111615);
  static const Color onInverseSurface  = Color(0xFFA2AAA6);
  static const Color inversePrimary    = Color(0xFFB8E6D8);

  // Outline
  static const Color outline         = Color(0xFF6F7F79);
  static const Color outlineVariant  = Color(0xFFAEBBB6);

  // Shadow (tinted with onSurface — never pure black per design system)
  static const Color shadow = Color(0xFF2A3330);
  static const Color scrim  = Color(0xFF000000);
}

// ─── Spacing scale (base 4dp × spacingScale 3) ────────────────────────────

abstract final class WanderlySpacing {
  static const double xs    = 4.0;
  static const double sm    = 8.0;
  static const double md    = 12.0;
  static const double lg    = 16.0;
  static const double xl    = 20.0;
  static const double xxl   = 24.0;
  static const double xxxl  = 32.0;
  static const double huge  = 48.0;
}

// ─── Radius tokens (ROUND_FULL — minimum 8px, no sharp corners) ───────────

abstract final class WanderlyRadius {
  static const double xs    = 8.0;   // Minimum — never go below this
  static const double sm    = 12.0;
  static const double md    = 24.0;  // Input fields ("md" = 1.5rem)
  static const double lg    = 32.0;  // Cards ("lg" = 2rem)
  static const double xl    = 48.0;  // Bottom sheets, hero CTAs ("xl" = 3rem)
  static const double full  = 100.0; // Pill buttons

  static final BorderRadius extraSmall  = BorderRadius.circular(xs);
  static final BorderRadius small       = BorderRadius.circular(sm);
  static final BorderRadius medium      = BorderRadius.circular(md);
  static final BorderRadius large       = BorderRadius.circular(lg);
  static final BorderRadius extraLarge  = BorderRadius.circular(xl);
  static final BorderRadius pill        = BorderRadius.circular(full);
}

// ─── Main theme builder ────────────────────────────────────────────────────

abstract final class StitchTheme {
  static ThemeData get light => _buildLight();

  // ── ColorScheme ──────────────────────────────────────────────────────────

  static const ColorScheme _colorScheme = ColorScheme(
    brightness: Brightness.light,

    primary:            WanderlyColors.primary,
    onPrimary:          WanderlyColors.onPrimary,
    primaryContainer:   WanderlyColors.primaryContainer,
    onPrimaryContainer: WanderlyColors.onPrimaryContainer,

    secondary:            WanderlyColors.secondary,
    onSecondary:          WanderlyColors.onSecondary,
    secondaryContainer:   WanderlyColors.secondaryContainer,
    onSecondaryContainer: WanderlyColors.onSecondaryContainer,

    tertiary:            WanderlyColors.tertiary,
    onTertiary:          WanderlyColors.onTertiary,
    tertiaryContainer:   WanderlyColors.tertiaryContainer,
    onTertiaryContainer: WanderlyColors.onTertiaryContainer,

    error:            WanderlyColors.error,
    onError:          WanderlyColors.onError,
    errorContainer:   WanderlyColors.errorContainer,
    onErrorContainer: WanderlyColors.onErrorContainer,

    surface:                  WanderlyColors.surface,
    onSurface:                WanderlyColors.onSurface,
    surfaceContainerLowest:   WanderlyColors.surfaceContainerLowest,
    surfaceContainerLow:      WanderlyColors.surfaceContainerLow,
    surfaceContainer:         WanderlyColors.surfaceContainer,
    surfaceContainerHigh:     WanderlyColors.surfaceContainerHigh,
    surfaceContainerHighest:  WanderlyColors.surfaceContainerHighest,
    surfaceTint:              WanderlyColors.surfaceTint,
    onSurfaceVariant:         WanderlyColors.onSurfaceVariant,

    outline:        WanderlyColors.outline,
    outlineVariant: WanderlyColors.outlineVariant,

    inverseSurface:   WanderlyColors.inverseSurface,
    onInverseSurface: WanderlyColors.onInverseSurface,
    inversePrimary:   WanderlyColors.inversePrimary,

    shadow: WanderlyColors.shadow,
    scrim:  WanderlyColors.scrim,
  );

  // ── TextTheme — Manrope (display/headline/title) + Inter (body/label) ───

  static TextTheme _buildTextTheme() {
    return TextTheme(
      // Display — Manrope, editorial hero moments
      displayLarge:  GoogleFonts.manrope(fontSize: 57, fontWeight: FontWeight.w400, letterSpacing: -0.25, height: 1.12),
      displayMedium: GoogleFonts.manrope(fontSize: 45, fontWeight: FontWeight.w400, letterSpacing: 0,     height: 1.16),
      displaySmall:  GoogleFonts.manrope(fontSize: 36, fontWeight: FontWeight.w400, letterSpacing: 0,     height: 1.22),

      // Headline — Manrope SemiBold, "Big & Small" contrast strategy
      headlineLarge:  GoogleFonts.manrope(fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: 0,   height: 1.25),
      headlineMedium: GoogleFonts.manrope(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: 0,   height: 1.29),
      headlineSmall:  GoogleFonts.manrope(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: 0,   height: 1.33),

      // Title — Manrope, medium/semibold
      titleLarge:  GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 0,    height: 1.27),
      titleMedium: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15, height: 1.50),
      titleSmall:  GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.10, height: 1.43),

      // Body — Inter, utility readability ("disappears so content can shine")
      bodyLarge:  GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.50, height: 1.50),
      bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25, height: 1.43),
      bodySmall:  GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.40, height: 1.33),

      // Label — Inter Medium
      labelLarge:  GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.10, height: 1.43),
      labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.50, height: 1.33),
      labelSmall:  GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.50, height: 1.45),
    );
  }

  // ── Full ThemeData ────────────────────────────────────────────────────────

  static ThemeData _buildLight() {
    const cs = _colorScheme;
    final tt = _buildTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      textTheme: tt,
      scaffoldBackgroundColor: cs.surface,

      // ── App Bar — borderless, zero elevation ──────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: tt.titleLarge?.copyWith(color: cs.onSurface),
        iconTheme: IconThemeData(color: cs.onSurface, size: 24),
      ),

      // ── Buttons — pill shape (ROUND_FULL), min 56px ───────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          minimumSize: const Size(double.infinity, 56),
          shape: const StadiumBorder(),
          elevation: 0,
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.onSecondaryContainer,
          backgroundColor: cs.secondaryContainer,
          side: BorderSide.none,
          minimumSize: const Size(double.infinity, 56),
          shape: const StadiumBorder(),
          elevation: 0,
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.surfaceContainerLow,
          foregroundColor: cs.primary,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 56),
          shape: const StadiumBorder(),
          textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),

      // ── Input fields — surface_container_high fill, no border ─────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.md),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.md),
          borderSide: BorderSide(color: cs.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.md),
          borderSide: BorderSide(color: cs.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.xxl,
          vertical: WanderlySpacing.xl,
        ),
        hintStyle: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
        labelStyle: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
        floatingLabelStyle: tt.labelSmall?.copyWith(color: cs.primary),
        errorStyle: tt.labelSmall?.copyWith(color: cs.error),
        prefixIconColor: cs.onSurfaceVariant,
        suffixIconColor: cs.onSurfaceVariant,
      ),

      // ── Cards — surfaceContainerLowest, no elevation, lg radius ───────────
      cardTheme: CardThemeData(
        color: cs.surfaceContainerLowest,
        elevation: 0,
        shadowColor: cs.shadow.withAlpha(15), // ~6% opacity, diffused
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.lg),
        ),
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
      ),

      // ── Bottom Sheet — xl radius, soft modal pattern ──────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalBackgroundColor: cs.surfaceContainerLowest,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(WanderlyRadius.xl),
          ),
        ),
        showDragHandle: true,
        dragHandleColor: cs.outlineVariant,
        dragHandleSize: const Size(36, 4),
      ),

      // ── Navigation Bar — tonal, glassmorphic feel ─────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cs.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: cs.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: cs.onPrimaryContainer, size: 24);
          }
          return IconThemeData(color: cs.onSurfaceVariant, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tt.labelMedium?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w600,
            );
          }
          return tt.labelMedium?.copyWith(color: cs.onSurfaceVariant);
        }),
        elevation: 0,
        height: 72,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.sm),
        ),
      ),

      // ── Chips — pill, tonal, no borders ───────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: cs.surfaceContainerLow,
        selectedColor: cs.primaryContainer,
        disabledColor: cs.surfaceContainerHigh,
        labelStyle: tt.labelLarge?.copyWith(color: cs.onSurface),
        secondaryLabelStyle: tt.labelLarge?.copyWith(color: cs.onPrimaryContainer),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.md,
          vertical: WanderlySpacing.sm,
        ),
        elevation: 0,
        pressElevation: 0,
      ),

      // ── Dialog — soft modal, xl radius ────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.xl),
        ),
        titleTextStyle: tt.headlineSmall?.copyWith(color: cs.onSurface),
        contentTextStyle: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        actionsPadding: const EdgeInsets.fromLTRB(
          WanderlySpacing.xxl,
          0,
          WanderlySpacing.xxl,
          WanderlySpacing.xxl,
        ),
      ),

      // ── Snack Bar — inverse surface, floating ─────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cs.inverseSurface,
        contentTextStyle: tt.bodyMedium?.copyWith(color: cs.onInverseSurface),
        actionTextColor: cs.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.sm),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      // ── Divider — ghost border rule: outlineVariant at 15% opacity ─────────
      dividerTheme: DividerThemeData(
        color: WanderlyColors.outlineVariant.withAlpha(38), // 15%
        thickness: 1,
        space: WanderlySpacing.xxl,
      ),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.onPrimaryContainer,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const CircleBorder(),
        extendedTextStyle: tt.labelLarge?.copyWith(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ── List Tile — no dividers (white space rule) ────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        selectedTileColor: cs.primaryContainer.withAlpha(51), // 20%
        iconColor: cs.onSurfaceVariant,
        titleTextStyle: tt.bodyLarge?.copyWith(color: cs.onSurface),
        subtitleTextStyle: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.lg,
          vertical: WanderlySpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.sm),
        ),
        minLeadingWidth: 24,
      ),

      // ── Switch ────────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return cs.onPrimary;
          return cs.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return cs.primary;
          return cs.surfaceContainerHigh;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Progress Indicators ───────────────────────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: cs.primary,
        linearTrackColor: cs.primaryContainer,
        circularTrackColor: cs.primaryContainer,
        refreshBackgroundColor: cs.surfaceContainerLowest,
      ),

      // ── Search Bar ────────────────────────────────────────────────────────
      searchBarTheme: SearchBarThemeData(
        backgroundColor: WidgetStateProperty.all(cs.surfaceContainerHigh),
        elevation: WidgetStateProperty.all(0),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WanderlyRadius.md),
          ),
        ),
        hintStyle: WidgetStateProperty.all(
          tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
        ),
        textStyle: WidgetStateProperty.all(
          tt.bodyLarge?.copyWith(color: cs.onSurface),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: WanderlySpacing.lg),
        ),
      ),

      // ── Popup Menu ────────────────────────────────────────────────────────
      popupMenuTheme: PopupMenuThemeData(
        color: cs.surfaceContainerLowest,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WanderlyRadius.lg),
        ),
        textStyle: tt.bodyMedium?.copyWith(color: cs.onSurface),
        shadowColor: cs.shadow.withAlpha(15),
      ),

      // ── Tab Bar ───────────────────────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        labelColor: cs.primary,
        unselectedLabelColor: cs.onSurfaceVariant,
        indicatorColor: cs.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: tt.titleSmall,
        overlayColor: WidgetStateProperty.all(
          cs.primary.withAlpha(20),
        ),
      ),

      // ── Tooltip ───────────────────────────────────────────────────────────
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: cs.inverseSurface,
          borderRadius: BorderRadius.circular(WanderlyRadius.xs),
        ),
        textStyle: tt.labelSmall?.copyWith(color: cs.onInverseSurface),
        padding: const EdgeInsets.symmetric(
          horizontal: WanderlySpacing.md,
          vertical: WanderlySpacing.sm,
        ),
      ),
    );
  }
}
