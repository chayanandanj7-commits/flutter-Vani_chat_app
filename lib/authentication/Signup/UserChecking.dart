import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';

class UserChecking {
  final FirebaseFirestore dataref = FirebaseFirestore.instance;
  Future<bool> usercheck() async {
    return (await dataref
            .collection('users')
            .doc(Sessioncontroller().userId)
            .get())
        .exists;
  }

  Future<bool> createUser(String name, String about, String gmail) async {
    String time = DateTime.now().millisecondsSinceEpoch.toString();
    
    await dataref.collection('users').doc(Sessioncontroller().userId).set({
      'id': Sessioncontroller().userId.toString(),
      'name': name,
      'about': about,
      'created_at': time,
      'email': gmail,
      'image': '',
      'is_online': false,
      'last': '',
      'last_active': '',
      'push_token': '',
    });

    return true;
  }
}
