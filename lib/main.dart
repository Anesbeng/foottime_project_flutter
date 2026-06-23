import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:device_preview/device_preview.dart';
import 'package:foottime/admin/homeadmin.dart';
import 'package:foottime/adminreal.dart/controll.dart';
import 'package:foottime/screens/home.dart';
import 'package:foottime/screens/login.dart';

// ⚡ Décommente cette ligne si tu as généré firebase_options.dart avec `flutterfire configure`
import 'firebase_options.dart';

Future<void> main() async {
  // Obligatoire avant toute initialisation Firebase
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // ✅ Initialisation Firebase avec firebase_options.dart (meilleure méthode)
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    print("✅ Firebase initialisé avec succès !");
  } catch (e) {
    print("❌ Erreur lors de l'initialisation Firebase: $e");
  }

  runApp(
    DevicePreview(enabled: !kReleaseMode, builder: (context) => const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      useInheritedMediaQuery: true, // Pour DevicePreview
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,

      debugShowCheckedModeBanner: false,
      home: const Login(),

      // ✅ Routes nommées
      routes: {
        '/login': (context) => Login(),
        '/homepage': (context) => Homepage(), // Client
        '/homeadmin': (context) => Homeadmin(),
        '/control': (context) => Controll(),
        // Prestataire
      },
    );
  }
}
