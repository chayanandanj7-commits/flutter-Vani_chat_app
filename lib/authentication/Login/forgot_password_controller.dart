import 'package:firebase_auth/firebase_auth.dart';

class ForgotPasswordController {
  final _auth = FirebaseAuth.instance;
  Future<void> ForgotPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
