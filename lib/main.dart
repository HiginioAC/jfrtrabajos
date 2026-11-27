import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router.dart';
import 'core/tema/tema.dart';
import 'data/almacen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Abre la base de datos SQLite y carga los datos guardados.
    await Almacen.instancia.cargar();
  } on Exception catch (e) {
    debugPrint('No se pudo abrir la base de datos local: $e');
    Almacen.instancia.usarDatosDeEjemplo();
  }
  runApp(const JfrTrabajosApp());
}

class JfrTrabajosApp extends StatelessWidget {
  const JfrTrabajosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'JFRTrabajos',
      debugShowCheckedModeBanner: false,
      theme: JfrTema.claro,
      routerConfig: router,
      // Textos de Flutter (regresar, copiar/pegar, lector de pantalla)
      // en español.
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
