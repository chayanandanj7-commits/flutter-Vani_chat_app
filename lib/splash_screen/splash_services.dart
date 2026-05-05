import 'dart:async';

import 'package:message_app/authentication/Login/login_screen.dart';
import 'package:message_app/home/home_screen.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';
import 'package:flutter/material.dart';

class SplashServices {
  static void checkLogin(BuildContext context) async {
    await Sessioncontroller().getUser();

    await Future.delayed(Duration(seconds: 2));

    if (Sessioncontroller().userId != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    }
  }
}
