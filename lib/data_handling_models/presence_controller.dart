import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:message_app/sessioncontroller/sessioncontroller.dart';

class PresenceController with WidgetsBindingObserver {
  final _firestore = FirebaseFirestore.instance;

  String get uid => Sessioncontroller().userId!;

  void init() {
    WidgetsBinding.instance.addObserver(this);
    setOnline();
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    setOffline();
  }

  void setOnline() {
    _firestore.collection('users').doc(uid).update({'is_online': true});
  }

  void setOffline() {
    String formattedTime = DateFormat('hh:mm a').format(DateTime.now());
    _firestore.collection('users').doc(uid).update({
      'is_online': false,
      'last_seen': formattedTime,
    });
  }



  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setOnline();
    } else {
      setOffline();
    }
  }
}
