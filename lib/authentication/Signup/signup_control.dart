import 'package:message_app/sessioncontroller/sessioncontroller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignupControl {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> signUp(
    BuildContext context,
    String email,
    String password,
  ) async {
    await _auth
        .createUserWithEmailAndPassword(email: email, password: password)
        .then((value) {
          Sessioncontroller().saveUser(_auth.currentUser!.uid);
          

        })
        .onError((error, stackTrace) {
         
        });
  }
}
