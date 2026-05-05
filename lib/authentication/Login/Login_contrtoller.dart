import 'package:message_app/home/home_screen.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> login(
    BuildContext context,
    String email,
    String password,
  ) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      await Sessioncontroller().saveUser(_auth.currentUser!.uid);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint(e.toString());
    } catch (e) {
      return;
    }
  }
}
