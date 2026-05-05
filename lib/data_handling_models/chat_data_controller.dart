import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===============================
  // CREATE UNIQUE CHAT ID
  // ===============================
  // This ensures:
  // userA_userB
  // and
  // userB_userA
  // are always same chat room
  String getChatId(String user1, String user2) {
    if (user1.compareTo(user2) <= 0) {
      return "${user1}_$user2";
    } else {
      return "${user2}_$user1";
    }
  }

  // ===============================
  // CREATE CHAT ROOM IF NOT EXISTS
  // ===============================
  Future<String> createChatRoom(
    String currentUserId,
    String otherUserId,
  ) async {
    String chatId = getChatId(currentUserId, otherUserId);

    final chatRef = _firestore.collection('chats').doc(chatId);
    final snapshot = await chatRef.get();

    // Create chat room only once
    if (!snapshot.exists) {
      await chatRef.set({
        'chatId': chatId,
        'members': [currentUserId, otherUserId],
        'lastMessage': '',
        'lastTime': FieldValue.serverTimestamp(),
      });
    }

    return chatId;
  }

  // ===============================
  // SEND MESSAGE
  // ===============================
  Future<void> sendMessage(
    String chatId,
    String message,
    String senderId,
  ) async {
  
    String formattedTime = DateFormat('hh:mm a').format(DateTime.now());
    

    // Add new message inside messages subcollection
    await _firestore.collection('chats').doc(chatId).collection('messages').add(
      {
        'senderId': senderId,
        'text': message,
        'time': FieldValue.serverTimestamp(),
        'msgSendedTime': formattedTime,
        // NEW FIELDS
        'isSeen': false,
        'seenAt': null,
      },
    );

    // Update last message in parent chat
    await _firestore.collection('chats').doc(chatId).update({
      'lastMessage': message,
      'lastTime': FieldValue.serverTimestamp(),
    });
  }

  // ===============================
  // GET ALL MESSAGES OF CHAT
  // ===============================
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('time')
        .snapshots();
  }

   Future<void> deleteChat(String chatId) async {
  final messages = await _firestore
      .collection('chats')
      .doc(chatId)
      .collection('messages')
      .get();

  for (var doc in messages.docs) {
    await doc.reference.delete();
  }

  await _firestore.collection('chats').doc(chatId).delete();
}

  Future<void> markMessagesAsSeen(String chatId, String currentUserId) async {
    final snapshot = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('isSeen', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();

      if (data['senderId'] != currentUserId) {
        await doc.reference.update({
          'isSeen': true,
          'seenAt': FieldValue.serverTimestamp(),
        });
      }
    }
  }

  Future<String> getLastMessage(String otherUserId) async {
    try {
      final currentUserId = Sessioncontroller().userId!;
      final chatId = getChatId(currentUserId, otherUserId);

      final chatDoc = await _firestore.collection('chats').doc(chatId).get();

      if (!chatDoc.exists) {
        return '';
      }

      final data = chatDoc.data();

      if (data == null) {
        return '';
      }

      return data['lastMessage'] ?? '';
    } catch (e) {
      return '';
    }
  }

  Stream<Map<String, dynamic>> getUserPresence(String userId) {
    return _firestore.collection('users').doc(userId).snapshots().map((doc) {
      final data = doc.data();

      return {
        'is_online': data?['is_online'] ?? false,
        'last_seen': data?['last_seen'] ?? 'not available',
      };
    });
  }

  static Future<void> blockUser(String blockedUserId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(Sessioncontroller().userId)
        .update({
          'blockedUsers': FieldValue.arrayUnion([blockedUserId]),
        });
  }

  static Future<void> unblockUser(String blockedUserId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(Sessioncontroller().userId)
        .update({
          'blockedUsers': FieldValue.arrayRemove([blockedUserId]),
        });
  }

  Stream<List<String>> getBlockedUsersStream() {
    final uid = Sessioncontroller().userId;

    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return List<String>.from(data?['blockedUsers'] ?? []);
    });
  }

  Future<void> deleteMessage(String chatId, String messageId) async {
  await FirebaseFirestore.instance
      .collection('chats')
      .doc(chatId)
      .collection('messages')
      .doc(messageId)
      .delete();
}

Future<void> editMessage(
  String chatId,
  String messageId,
  String newMessage,
) async {
  await FirebaseFirestore.instance
      .collection('chats')
      .doc(chatId)
      .collection('messages')
      .doc(messageId)
      .update({
    'text': newMessage,
    'edited': true,
  });
}


 Future <void> setOffline() async{
    String formattedTime = DateFormat('hh:mm a').format(DateTime.now());
   await _firestore.collection('users').doc(Sessioncontroller().userId).update({
      'is_online': false,
      'last_seen': formattedTime,
    });
  }
}