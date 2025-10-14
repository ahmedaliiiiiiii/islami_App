import 'package:flutter/material.dart';
import 'package:islami/home_screen.dart';
import 'package:islami/onBoarding_screen/onboarding_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Islami',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'Tajawal'),
      routes: {
        '/onboarding': (context) => const OnBoardingScreen(),
        '/home': (context) => const HomeScreen(),
      },
      initialRoute: '/home',
    );
  }
}
