// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';

class Sessioncontroller {
  Sessioncontroller._internal();

  static final Sessioncontroller _instance =
      Sessioncontroller._internal();

  factory Sessioncontroller() {
    return _instance;
  }

  String? userId;

  Future<void> saveUser(String uid) async {
    userId = uid;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("uid", uid);
  }

  Future<void> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString("uid");
  }

  Future<void> clearUser() async {
    userId = null;
    final prefs = await SharedPreferences.getInstance();
    prefs.remove("uid");
  }
}