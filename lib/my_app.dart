// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:islami/home_screen.dart';
import 'package:islami/onBoarding_screen/onboarding_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'islami',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        navigationBarTheme: NavigationBarThemeData(
          labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>((
            Set<MaterialState> states,
          ) {
            return const TextStyle(color: Colors.white, fontSize: 16);
          }),
        ),
      ),
      routes: {
        '/onboarding': (context) => const OnBoardingScreen(),
        '/home': (context) => const HomeScreen(),
      },
      initialRoute: '/home',
    );
  }
}
