import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colores.dart';

/// Espaciados y radios de la guía de estilo.
abstract final class JfrMedidas {
  static const double e4 = 4;
  static const double e8 = 8;
  static const double e12 = 12;
  static const double e16 = 16;
  static const double e24 = 24;
  static const double e32 = 32;

  static const double radioBoton = 10;
  static const double radioCampo = 10;
  static const double radioTarjeta = 16;
  static const double radioFoto = 14;
  static const double radioPildora = 999;

  static const double toqueMinimo = 48;
  static const double altoBotonPrincipal = 52;

  /// Desplazamiento de la sombra "sello" (sólida, sin difuminar).
  static const double sello = 3;
  static const double bordeSello = 2;
}

/// Tipos de estado que se muestran con color + ícono.
enum TipoEstado { exito, error, pendiente, neutro }

/// Estilos propios de la marca que no caben en [ThemeData].
@immutable
class JfrEstilo extends ThemeExtension<JfrEstilo> {
  const JfrEstilo({
    required this.exito,
    required this.exitoFondo,
    required this.error,
    required this.errorFondo,
    required this.pendiente,
    required this.pendienteFondo,
    required this.neutro,
    required this.neutroFondo,
    required this.cifra,
    required this.colorSello,
  });

  final Color exito;
  final Color exitoFondo;
  final Color error;
  final Color errorFondo;
  final Color pendiente;
  final Color pendienteFondo;
  final Color neutro;
  final Color neutroFondo;

  /// Estilo para cifras de pago: 18 sp / 800 con números tabulares.
  final TextStyle cifra;

  /// Color del borde y la sombra "sello".
  final Color colorSello;

  /// Color de texto/ícono para un estado.
  Color colorDe(TipoEstado tipo) => switch (tipo) {
    TipoEstado.exito => exito,
    TipoEstado.error => error,
    TipoEstado.pendiente => pendiente,
    TipoEstado.neutro => neutro,
  };

  /// Color de fondo para un estado.
  Color fondoDe(TipoEstado tipo) => switch (tipo) {
    TipoEstado.exito => exitoFondo,
    TipoEstado.error => errorFondo,
    TipoEstado.pendiente => pendienteFondo,
    TipoEstado.neutro => neutroFondo,
  };

  static final JfrEstilo claro = JfrEstilo(
    exito: JfrColores.exito,
    exitoFondo: JfrColores.exitoFondo,
    error: JfrColores.error,
    errorFondo: JfrColores.errorFondo,
    pendiente: JfrColores.pendiente,
    pendienteFondo: JfrColores.pendienteFondo,
    neutro: JfrColores.neutro,
    neutroFondo: JfrColores.neutroFondo,
    cifra: GoogleFonts.bricolageGrotesque(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    colorSello: JfrColores.medianoche,
  );

  @override
  JfrEstilo copyWith({
    Color? exito,
    Color? exitoFondo,
    Color? error,
    Color? errorFondo,
    Color? pendiente,
    Color? pendienteFondo,
    Color? neutro,
    Color? neutroFondo,
    TextStyle? cifra,
    Color? colorSello,
  }) {
    return JfrEstilo(
      exito: exito ?? this.exito,
      exitoFondo: exitoFondo ?? this.exitoFondo,
      error: error ?? this.error,
      errorFondo: errorFondo ?? this.errorFondo,
      pendiente: pendiente ?? this.pendiente,
      pendienteFondo: pendienteFondo ?? this.pendienteFondo,
      neutro: neutro ?? this.neutro,
      neutroFondo: neutroFondo ?? this.neutroFondo,
      cifra: cifra ?? this.cifra,
      colorSello: colorSello ?? this.colorSello,
    );
  }

  @override
  JfrEstilo lerp(ThemeExtension<JfrEstilo>? other, double t) {
    if (other is! JfrEstilo) return this;
    return JfrEstilo(
      exito: Color.lerp(exito, other.exito, t)!,
      exitoFondo: Color.lerp(exitoFondo, other.exitoFondo, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorFondo: Color.lerp(errorFondo, other.errorFondo, t)!,
      pendiente: Color.lerp(pendiente, other.pendiente, t)!,
      pendienteFondo: Color.lerp(pendienteFondo, other.pendienteFondo, t)!,
      neutro: Color.lerp(neutro, other.neutro, t)!,
      neutroFondo: Color.lerp(neutroFondo, other.neutroFondo, t)!,
      cifra: TextStyle.lerp(cifra, other.cifra, t)!,
      colorSello: Color.lerp(colorSello, other.colorSello, t)!,
    );
  }
}

/// Acceso corto: `context.jfr.cifra`, `context.jfr.colorDe(...)`.
extension JfrEstiloContexto on BuildContext {
  JfrEstilo get jfr => Theme.of(this).extension<JfrEstilo>()!;
}

/// Tema Material 3 de JFRTrabajos.
abstract final class JfrTema {
  static final ThemeData claro = _crear();

  static ThemeData _crear() {
    const esquema = ColorScheme(
      brightness: Brightness.light,
      primary: JfrColores.medianoche,
      onPrimary: JfrColores.crema,
      primaryContainer: JfrColores.indigoSuave,
      onPrimaryContainer: JfrColores.medianoche,
      secondary: JfrColores.indigo,
      onSecondary: JfrColores.blanco,
      secondaryContainer: JfrColores.indigoSuave,
      onSecondaryContainer: JfrColores.medianoche,
      tertiary: JfrColores.oro,
      onTertiary: JfrColores.medianoche,
      tertiaryContainer: JfrColores.oroSuave,
      onTertiaryContainer: JfrColores.medianoche,
      error: JfrColores.error,
      onError: JfrColores.blanco,
      errorContainer: JfrColores.errorFondo,
      onErrorContainer: JfrColores.error,
      surface: JfrColores.cremaClaro,
      onSurface: JfrColores.texto,
      onSurfaceVariant: JfrColores.indigo,
      surfaceContainerLowest: JfrColores.blanco,
      surfaceContainerLow: JfrColores.blanco,
      surfaceContainer: JfrColores.blanco,
      surfaceContainerHigh: JfrColores.blanco,
      surfaceContainerHighest: JfrColores.indigoSuave,
      outline: JfrColores.pizarra,
      outlineVariant: JfrColores.lineaSuave,
      inverseSurface: JfrColores.medianoche,
      onInverseSurface: JfrColores.crema,
      inversePrimary: JfrColores.oro,
      shadow: JfrColores.medianoche,
      scrim: JfrColores.medianocheProfundo,
      surfaceTint: Colors.transparent,
    );

    final titulos = GoogleFonts.bricolageGrotesque(
      color: JfrColores.medianoche,
    );
    final cuerpo = GoogleFonts.roboto(color: JfrColores.texto);

    final textos = TextTheme(
      headlineMedium: titulos.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.15,
      ),
      titleLarge: titulos.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      titleMedium: titulos.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      bodyLarge: cuerpo.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      bodyMedium: cuerpo.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      bodySmall: cuerpo.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: JfrColores.indigo,
      ),
      labelLarge: cuerpo.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: JfrColores.medianoche,
      ),
      labelMedium: cuerpo.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: JfrColores.medianoche,
      ),
      labelSmall: cuerpo.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: JfrColores.medianoche,
      ),
    );

    final bordeCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(JfrMedidas.radioCampo),
      borderSide: const BorderSide(color: JfrColores.lineaSuave),
    );
    const formaBoton = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(JfrMedidas.radioBoton)),
    );
    const formaTarjeta = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(JfrMedidas.radioTarjeta)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: JfrColores.cremaClaro,
      textTheme: textos,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      extensions: [JfrEstilo.claro],
      appBarTheme: AppBarThemeData(
        backgroundColor: JfrColores.cremaClaro,
        foregroundColor: JfrColores.medianoche,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: JfrMedidas.e16,
        titleTextStyle: textos.titleLarge,
      ),
      cardTheme: const CardThemeData(
        color: JfrColores.blanco,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(JfrMedidas.radioTarjeta),
          ),
          side: BorderSide(color: JfrColores.lineaSuave),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: JfrColores.blanco,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: JfrMedidas.e16,
          vertical: JfrMedidas.e16,
        ),
        labelStyle: textos.bodyLarge?.copyWith(color: JfrColores.indigo),
        floatingLabelStyle: textos.bodyMedium?.copyWith(
          color: JfrColores.medianoche,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: textos.bodyLarge?.copyWith(color: JfrColores.indigo),
        helperStyle: textos.bodySmall,
        errorStyle: textos.bodySmall?.copyWith(color: JfrColores.error),
        prefixIconColor: JfrColores.indigo,
        suffixIconColor: JfrColores.indigo,
        border: bordeCampo,
        enabledBorder: bordeCampo,
        disabledBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: JfrColores.pizarra),
        ),
        focusedBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: JfrColores.medianoche, width: 2),
        ),
        errorBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: JfrColores.error),
        ),
        focusedErrorBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: JfrColores.error, width: 2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: JfrColores.indigo,
          backgroundColor: JfrColores.blanco,
          disabledForegroundColor: JfrColores.indigo.withValues(alpha: 0.6),
          minimumSize: const Size(
            JfrMedidas.toqueMinimo,
            JfrMedidas.toqueMinimo,
          ),
          padding: const EdgeInsets.symmetric(horizontal: JfrMedidas.e16),
          shape: formaBoton,
          side: const BorderSide(color: JfrColores.indigo, width: 1.5),
          textStyle: textos.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: JfrColores.indigo,
          minimumSize: const Size(
            JfrMedidas.toqueMinimo,
            JfrMedidas.toqueMinimo,
          ),
          shape: formaBoton,
          textStyle: textos.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: JfrColores.medianoche,
          foregroundColor: JfrColores.crema,
          minimumSize: const Size(
            JfrMedidas.toqueMinimo,
            JfrMedidas.toqueMinimo,
          ),
          shape: formaBoton,
          textStyle: textos.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: JfrColores.medianoche,
          minimumSize: const Size(
            JfrMedidas.toqueMinimo,
            JfrMedidas.toqueMinimo,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: JfrColores.oro,
        foregroundColor: JfrColores.medianoche,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(JfrMedidas.e16)),
          side: BorderSide(
            color: JfrColores.medianoche,
            width: JfrMedidas.bordeSello,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(JfrMedidas.toqueMinimo, JfrMedidas.toqueMinimo),
          ),
          shape: const WidgetStatePropertyAll(formaBoton),
          side: const WidgetStatePropertyAll(
            BorderSide(color: JfrColores.pizarra),
          ),
          textStyle: WidgetStatePropertyAll(textos.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
            (estados) => estados.contains(WidgetState.selected)
                ? JfrColores.oro
                : JfrColores.blanco,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (estados) => estados.contains(WidgetState.selected)
                ? JfrColores.medianoche
                : JfrColores.indigo,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: JfrColores.indigoSuave,
        selectedColor: JfrColores.oro,
        checkmarkColor: JfrColores.medianoche,
        labelStyle: textos.labelMedium,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: JfrMedidas.e4),
        showCheckmark: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: JfrColores.blanco,
        surfaceTintColor: Colors.transparent,
        indicatorColor: JfrColores.oro,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            color: estados.contains(WidgetState.selected)
                ? JfrColores.medianoche
                : JfrColores.indigo,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => textos.labelSmall?.copyWith(
            color: estados.contains(WidgetState.selected)
                ? JfrColores.medianoche
                : JfrColores.indigo,
            fontWeight: estados.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: JfrColores.medianoche,
        unselectedLabelColor: JfrColores.indigo,
        labelStyle: textos.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: textos.labelLarge,
        indicatorColor: JfrColores.oro,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: JfrColores.oro, width: 4),
          borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
        ),
        dividerColor: JfrColores.lineaSuave,
        tabAlignment: TabAlignment.start,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: JfrColores.cremaClaro,
        modalBackgroundColor: JfrColores.cremaClaro,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: JfrColores.pizarra,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(JfrMedidas.radioTarjeta),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: JfrColores.blanco,
        surfaceTintColor: Colors.transparent,
        shape: formaTarjeta,
        titleTextStyle: textos.titleLarge,
        contentTextStyle: textos.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: JfrColores.medianoche,
        contentTextStyle: textos.bodyMedium?.copyWith(color: JfrColores.crema),
        actionTextColor: JfrColores.oro,
        behavior: SnackBarBehavior.floating,
        shape: formaBoton,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? JfrColores.oro
              : JfrColores.pizarra,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? JfrColores.medianoche
              : JfrColores.blanco,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? JfrColores.medianoche
              : JfrColores.pizarra,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: JfrColores.indigo,
        textColor: JfrColores.texto,
        titleTextStyle: textos.bodyLarge,
        subtitleTextStyle: textos.bodySmall,
        minTileHeight: JfrMedidas.toqueMinimo,
        contentPadding: const EdgeInsets.symmetric(horizontal: JfrMedidas.e16),
      ),
      dividerTheme: const DividerThemeData(
        color: JfrColores.lineaSuave,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: JfrColores.medianoche,
        refreshBackgroundColor: JfrColores.blanco,
      ),
    );
  }
}
