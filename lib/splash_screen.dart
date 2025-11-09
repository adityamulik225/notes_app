import 'dart:async';
import 'package:flutter/material.dart';
import 'package:notes_app/homepage.dart';

class Splash_screen extends StatefulWidget {
  const Splash_screen({super.key});

  @override
  State<Splash_screen> createState() => _SplashScreen();
}

class _SplashScreen extends State<Splash_screen> {
  @override
  void initState() {
    super.initState();

    // Timer to navigate after 5 seconds
    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Homepage()),
      );
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(
        child: Image.asset('assets/images/logo.png')
    )
    );
  }
}
