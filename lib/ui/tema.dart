import 'package:flutter/material.dart';

import 'colori.dart';
import 'tokens.dart';

/// Il tema scuro dell'app (spec §10).
final ThemeData temaScuro = _tema(CasaColori.scuro, Brightness.dark);

/// Il tema chiaro dell'app (spec §10).
final ThemeData temaChiaro = _tema(CasaColori.chiaro, Brightness.light);

const _famiglia = 'PlusJakartaSans';
const _cifreFisse = [FontFeature.tabularFigures()];

TextStyle _stile(
  double dimensione,
  FontWeight peso,
  Color colore, {
  bool cifreFisse = false,
  double? spaziatura,
}) {
  return TextStyle(
    fontFamily: _famiglia,
    fontSize: dimensione,
    fontWeight: peso,
    color: colore,
    letterSpacing: spaziatura,
    fontFeatures: cifreFisse ? _cifreFisse : null,
  );
}

/// I token di testo della spec §7.3 sui nomi del `TextTheme` di Material.
TextTheme _testi(CasaColori c) {
  final corpo = _stile(14, FontWeight.w500, c.testo);
  return TextTheme(
    // totale: 34 / 800, spaziatura -2%
    displaySmall: _stile(
      34,
      FontWeight.w800,
      c.testo,
      cifreFisse: true,
      spaziatura: -0.68,
    ),
    // saluto e titoli delle schermate
    headlineSmall: _stile(24, FontWeight.w800, c.testo),
    // importo nei riquadri
    titleLarge: _stile(19, FontWeight.w800, c.testo, cifreFisse: true),
    // titoli delle sezioni
    titleMedium: _stile(14, FontWeight.w700, c.testo),
    // importo nelle righe
    titleSmall: _stile(14, FontWeight.w700, c.testo, cifreFisse: true),
    bodyLarge: corpo,
    bodyMedium: corpo,
    // didascalie e date
    bodySmall: _stile(12, FontWeight.w400, c.testoSecondario),
    // testo dei pulsanti
    labelLarge: _stile(14, FontWeight.w600, c.testo),
    // etichette (nomi delle categorie, sopra i campi)
    labelMedium: _stile(12, FontWeight.w600, c.testo),
    // chip e badge
    labelSmall: _stile(11, FontWeight.w600, c.testo),
  );
}

ThemeData _tema(CasaColori c, Brightness luminosita) {
  final scuro = luminosita == Brightness.dark;
  final testi = _testi(c);
  final suPrimario = scuro ? c.sfondo : c.suPrimario;
  final schema = ColorScheme(
    brightness: luminosita,
    primary: c.primario,
    onPrimary: suPrimario,
    secondary: c.primario,
    onSecondary: suPrimario,
    error: c.errore,
    onError: c.suPrimario,
    surface: c.sfondo,
    onSurface: c.testo,
    onSurfaceVariant: c.testoSecondario,
    outline: c.vetroBordo,
    outlineVariant: c.vetroBordo,
    surfaceContainerLowest: c.superficie,
    surfaceContainerLow: c.superficie,
    surfaceContainer: c.superficie,
    surfaceContainerHigh: c.superficie,
    surfaceContainerHighest: c.superficie,
  );

  final rettangolo = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Raggi.medio),
  );
  const misuraPulsante = Size(Misure.areaMinima, Misure.altezzaPulsante);

  // "Disabilitato al 40% di opacità" (spec §8.5).
  WidgetStateProperty<Color> quarantaPerCento(Color colore) =>
      WidgetStateProperty.resolveWith(
        (stati) => stati.contains(WidgetState.disabled)
            ? colore.withValues(alpha: colore.a * Misure.opacitaDisabilitato)
            : colore,
      );

  OutlineInputBorder bordo(Color colore, [double spessore = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Raggi.medio),
        borderSide: BorderSide(color: colore, width: spessore),
      );

  final campi = InputDecorationThemeData(
    filled: true,
    fillColor: c.vetro,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    labelStyle: testi.labelMedium!.copyWith(color: c.testoSecondario),
    floatingLabelStyle: testi.labelMedium!.copyWith(color: c.testoSecondario),
    hintStyle: testi.bodyMedium!.copyWith(color: c.testoSecondario),
    suffixStyle: testi.bodyMedium!.copyWith(color: c.testoSecondario),
    helperStyle: testi.bodySmall,
    errorStyle: testi.bodySmall!.copyWith(color: c.erroreTesto),
    errorMaxLines: 2,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: Spazi.l,
      vertical: Spazi.m,
    ),
    border: bordo(c.vetroBordo),
    enabledBorder: bordo(c.vetroBordo),
    disabledBorder: bordo(
      c.vetroBordo.withValues(
        alpha: c.vetroBordo.a * Misure.opacitaDisabilitato,
      ),
    ),
    focusedBorder: bordo(c.primario, 2),
    errorBorder: bordo(c.erroreTesto),
    focusedErrorBorder: bordo(c.erroreTesto, 2),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: luminosita,
    colorScheme: schema,
    fontFamily: _famiglia,
    textTheme: testi,
    scaffoldBackgroundColor: c.sfondo,
    canvasColor: c.sfondo,
    extensions: [c],
    iconTheme: IconThemeData(color: c.testo),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primario,
      selectionColor: c.primario.withValues(alpha: 0.35),
      selectionHandleColor: c.primario,
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: Colors.transparent,
      foregroundColor: c.testo,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: testi.titleLarge,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: quarantaPerCento(c.primarioPieno),
        foregroundColor: quarantaPerCento(c.suPrimario),
        minimumSize: const WidgetStatePropertyAll(misuraPulsante),
        shape: WidgetStatePropertyAll(rettangolo),
        textStyle: WidgetStatePropertyAll(testi.labelLarge),
        elevation: const WidgetStatePropertyAll(0),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: quarantaPerCento(c.testo),
        side: WidgetStatePropertyAll(BorderSide(color: c.vetroBordo)),
        backgroundColor: WidgetStatePropertyAll(c.vetro),
        minimumSize: const WidgetStatePropertyAll(misuraPulsante),
        shape: WidgetStatePropertyAll(rettangolo),
        textStyle: WidgetStatePropertyAll(testi.labelLarge),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: quarantaPerCento(c.primario),
        minimumSize: const WidgetStatePropertyAll(
          Size(Misure.areaMinima, Misure.areaMinima),
        ),
        shape: WidgetStatePropertyAll(rettangolo),
        textStyle: WidgetStatePropertyAll(testi.labelLarge),
      ),
    ),
    inputDecorationTheme: campi,
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (stati) =>
              stati.contains(WidgetState.selected) ? c.primarioPieno : c.vetro,
        ),
        foregroundColor: WidgetStateProperty.resolveWith((stati) {
          final colore = stati.contains(WidgetState.selected)
              ? c.suPrimario
              : c.testoSecondario;
          return stati.contains(WidgetState.disabled)
              ? colore.withValues(alpha: Misure.opacitaDisabilitato)
              : colore;
        }),
        side: WidgetStatePropertyAll(BorderSide(color: c.vetroBordo)),
        minimumSize: const WidgetStatePropertyAll(
          Size(Misure.areaMinima, Misure.areaMinima),
        ),
        textStyle: WidgetStatePropertyAll(testi.labelLarge),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: c.primario,
      labelColor: c.testo,
      unselectedLabelColor: c.testoSecondario,
      dividerColor: c.vetroBordo,
      labelStyle: testi.labelLarge,
      unselectedLabelStyle: testi.labelLarge,
      indicatorSize: TabBarIndicatorSize.label,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (stati) => stati.contains(WidgetState.selected)
            ? suPrimario
            : c.testoSecondario,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (stati) => stati.contains(WidgetState.selected) ? c.primario : c.vetro,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (stati) => stati.contains(WidgetState.selected)
            ? c.primario
            : c.testoSecondario,
      ),
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (stati) =>
            stati.contains(WidgetState.selected) ? c.primarioPieno : c.vetro,
      ),
      // Il chip risolve per stato solo il *colore* dell'etichetta
      // (WidgetStateColor): un WidgetStateTextStyle qui verrebbe letto come
      // uno stile senza colore, e l'etichetta uscirebbe nera.
      labelStyle: testi.labelMedium!.copyWith(
        color: WidgetStateColor.resolveWith(
          (stati) =>
              stati.contains(WidgetState.selected) ? c.suPrimario : c.testo,
        ),
      ),
      checkmarkColor: c.suPrimario,
      side: BorderSide(color: c.vetroBordo),
      shape: const StadiumBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.superficie,
      contentTextStyle: testi.bodyMedium,
      actionTextColor: c.primario,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raggi.medio),
        side: BorderSide(color: c.vetroBordo),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: testi.titleLarge,
      contentTextStyle: testi.bodyMedium!.copyWith(color: c.testoSecondario),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raggi.extra),
        side: BorderSide(color: c.vetroBordo),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.superficie,
      modalBackgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.testoSecondario,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Raggi.extra)),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primario),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      headerForegroundColor: c.testo,
      todayForegroundColor: WidgetStatePropertyAll(c.primario),
      todayBorder: BorderSide(color: c.primario),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raggi.extra),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: campi,
      textStyle: testi.bodyMedium,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.superficie),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(rettangolo),
      ),
    ),
    searchBarTheme: SearchBarThemeData(
      backgroundColor: WidgetStatePropertyAll(c.vetro),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      side: WidgetStatePropertyAll(BorderSide(color: c.vetroBordo)),
      shape: WidgetStatePropertyAll(rettangolo),
      textStyle: WidgetStatePropertyAll(testi.bodyMedium),
      hintStyle: WidgetStatePropertyAll(
        testi.bodyMedium!.copyWith(color: c.testoSecondario),
      ),
      constraints: const BoxConstraints(minHeight: Misure.areaMinima),
    ),
  );
}
