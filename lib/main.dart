// // في main.dart
// import 'package:flutter/material.dart';
// import 'package:islami/APIs/audio_manager.dart';
// import 'package:provider/provider.dart';
//
// import 'my_app.dart';
//
// void main() {
//   runApp(
//     ChangeNotifierProvider(
//       create: (context) => AudioManager(),
//       child: const MyApp(),
//     ),
//   );
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'APIs/audio_manager.dart';
import 'APIs/audio_player_service.dart';
import 'home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize services
  await audioPlayerService.initialize();

  runApp(
    ChangeNotifierProvider(
      create: (context) => AudioManager(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
        print('📱 التطبيق في الخلفية - الصوت مستمر');
        break;
      case AppLifecycleState.resumed:
        print('📱 التطبيق في الأمامية');
        break;
      case AppLifecycleState.inactive:
        print('📱 التطبيق غير نشط');
        break;
      case AppLifecycleState.detached:
        print('📱 التطبيق مغلق');
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Islami',
      theme: ThemeData(
        fontFamily: 'Tajawal',
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
