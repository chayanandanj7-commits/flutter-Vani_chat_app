import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:message_app/data_handling_models/chat_data_controller.dart';
import 'package:message_app/data_handling_models/firebase_data_controller.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';
import 'package:message_app/widgets/users_card.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF833AB4),
            Color(0xFFE1306C),
            Color(0xFFFD1D1D),
            Color(0xFFFCAF45),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text("Blocked Users", style: TextStyle(color: Colors.white)),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          toolbarHeight: height * 0.11,
          flexibleSpace: appBar(context),
        ),

        body: StreamBuilder<List<String>>(
          stream: ChatService().getBlockedUsersStream(),
          builder: (context, blockedSnap) {
            if (blockedSnap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            final blockedUsers = blockedSnap.data ?? [];

            // 🔥 ADD THIS LINE

            if (blockedUsers.isEmpty) {
              return const Center(
                child: Text(
                  "No Blocked Users",
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: Datacontroller.getMyChats(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No users found",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final users = snapshot.data!.docs;
                final list = users.map((user) => user.data()).toList();

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final chatData = list[index];

                      final members = List<String>.from(chatData['members']);
                      members.remove(Sessioncontroller().userId);
                      final otherUserId = members.first;

                      if (!blockedUsers.contains(otherUserId)) {
                        return const SizedBox();
                      }

                      return FutureBuilder<
                        DocumentSnapshot<Map<String, dynamic>>
                      >(
                        future: FirebaseFirestore.instance
                            .collection('users')
                            .doc(otherUserId)
                            .get(),
                        builder: (context, userSnap) {
                          if (!userSnap.hasData) {
                            return const SizedBox();
                          }

                          final userData = userSnap.data!.data();
                          if (userData == null) return const SizedBox();

                          return Column(
                            children: [
                              SizedBox(height: height * 0.020),
                              UserCard(
                                addUserScreenCalling: false,
                                blockeScreenCalling: true,
                                userId: otherUserId,
                                image: userData['image'] ?? '',
                                name: userData['name'] ?? '',
                                last_seen: userData['last_seen'] ?? '',
                                Lastmessage:
                                    chatData['lastMessage'] ?? 'Say hi 👋',
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget appBar(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(50),
          bottomRight: Radius.circular(50),
        ),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          SizedBox(height: height * 0.06),

          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
