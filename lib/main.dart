import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:goturey_admin/resources/theme_manager.dart';
import 'package:goturey_admin/views/splash/entry.dart';
import 'constants/color.dart';
import 'controllers/route_manager.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ErrorWidget.builder = (FlutterErrorDetails details) => Container();

  await Firebase.initializeApp(
    options: kIsWeb || Platform.isAndroid
        ? const FirebaseOptions(
            apiKey: 'AIzaSyAthYcRLGEUtXEXprAz7Z3Tei3TnNwX6tw',
            appId: "1:389360336448:web:839cb55c1751da6f3aa9a5'",
            messagingSenderId: "389360336448",
            projectId: "lotou-e234c",
            storageBucket: "lotou-e234c.firebasestorage.app",
            measurementId: "G-SND807S5J5",
            authDomain: "lotou-e234c.firebaseapp.com",
          )
        : null,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ),
    );

    EasyLoading.instance
      ..backgroundColor = primaryColor
      ..progressColor = Colors.white
      ..loadingStyle = EasyLoadingStyle.light;

    return MaterialApp(
      theme: getLightTheme(),
      title: 'Goturey Admin',
      debugShowCheckedModeBanner: false,
      home: const EntryScreen(),
      routes: routes,
      builder: EasyLoading.init(),
    );
  }
}
