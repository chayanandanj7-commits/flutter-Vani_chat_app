// ===============================
// datacontroller.dart
// ===============================

// FIXED:
// 1. Removed duplicate firestore import
// 2. Cleaned debug prints
// 3. Fixed repeated print(user1)
// 4. Added comments for easy understanding
// 5. Kept your chat logic same (it is correct now)

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:message_app/sessioncontroller/sessioncontroller.dart';

class Datacontroller {
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  // ===============================
  // GET ALL USERS EXCEPT CURRENT USER
  // ===============================
  static Stream<QuerySnapshot<Map<String, dynamic>>> getuserdata() {
    return firestore
        .collection('users')
        .where(
          'id', // FIX: use uid (not id)
          isNotEqualTo: Sessioncontroller().userId.toString(),
        )
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getMyChats() {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('members', arrayContains: Sessioncontroller().userId.toString())
        .orderBy('lastTime', descending: true)
        .snapshots();
  }

  static Future<void> deleteUserInMyList(String otherPersonId) async {
  

    final query = await FirebaseFirestore.instance
        .collection('chats')
        .where('members', arrayContains: Sessioncontroller().userId)
        .get();

    for (var doc in query.docs) {
      final members = List<String>.from(doc['members']);

      if (members.contains(otherPersonId)) {
        await doc.reference.delete();
       
      }
    }

   
  }

  // ===============================
  // GET CURRENT USER DATA
  // ===============================
  static Stream<QuerySnapshot<Map<String, dynamic>>> getselfdata() {
    return firestore
        .collection('users')
        .where('id', isEqualTo: Sessioncontroller().userId.toString())
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> getOthersProfileData(
    String otherUSerId,
  ) {
    return firestore
        .collection('users')
        .where('id', isEqualTo: otherUSerId)
        .snapshots();
  }

  // ===============================
  // UPDATE PROFILE
  // ===============================
  static Future<void> updateProfile(String name, String desc) async {
    await firestore
        .collection('users')
        .doc(Sessioncontroller().userId.toString())
        .update({'name': name, 'about': desc});
  }

  // ===============================
  // GET CURRENT USER PROFILE IMAGE
  // ===============================
  static Future<String> getUserImage() async {
    final doc = await firestore
        .collection('users')
        .doc(Sessioncontroller().userId.toString())
        .get();

    return doc.data()?['image'] ?? '';
  }

  static Stream<String> getUserImageStream() {
  return firestore
      .collection('users')
      .doc(Sessioncontroller().userId.toString())
      .snapshots()
      .map((doc) => doc.data()?['image'] ?? '');
}

  // ===============================
  // UPLOAD PROFILE IMAGE
  // ===============================
  static Future<void> uploadProfileImage(String path) async {
    String? imageUrl = await uploadToCloudinary(path);

    if (imageUrl != null) {
      await firestore
          .collection('users')
          .doc(Sessioncontroller().userId)
          .update({'image': imageUrl});
    }
  }

  // ===============================
  // CLOUDINARY IMAGE UPLOAD
  // ===============================
  static Future<String?> uploadToCloudinary(String imagePath) async {
    final url = Uri.parse(
      "https://api.cloudinary.com/v1_1/dmqegrdte/image/upload",
    );

    var request = http.MultipartRequest("POST", url);

    request.fields['upload_preset'] = 'test-preset';
    request.files.add(await http.MultipartFile.fromPath('file', imagePath));

    var response = await request.send();

    if (response.statusCode == 200) {
      final responseData = await response.stream.bytesToString();
      final data = jsonDecode(responseData);
      return data["secure_url"];
    } else {
      return null;
    }
  }
}
