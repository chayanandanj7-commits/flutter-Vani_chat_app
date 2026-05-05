// ===============================
// home_screen.dart
// ===============================

// FIXED:
// 1. imageurl = ''   (was " " wrong)
// 2. Added StreamBuilder type
// 3. Cleaned code comments
// 4. Kept your UI same
// 5. Added simple comments for understanding

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:message_app/authentication/Login/login_screen.dart';
import 'package:message_app/data_handling_models/chat_data_controller.dart';
import 'package:message_app/home/add_user_screen.dart';
import 'package:message_app/home/app_bar/blocked_users_screen.dart';
import 'package:message_app/data_handling_models/firebase_data_controller.dart';
import 'package:message_app/data_handling_models/presence_controller.dart';
import 'package:message_app/home/app_bar/profile_screen.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';
import 'package:message_app/widgets/users_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // FIX: was " " (space), now correct empty string

  final PresenceController _presence = PresenceController();

  bool _searching = false;

  // full users list
  List<Map<String, dynamic>> _list = [];
  String _searchText = '';

  // searched users list
  final List<Map<String, dynamic>> _searchList = [];

  final FirebaseAuth auth = FirebaseAuth.instance;

  // ===============================
  // GET CURRENT USER PROFILE IMAGE
  // ===============================

  @override
  void initState() {
    super.initState();
    _presence.init(); //
  }

  @override
  void dispose() {
    _presence.dispose(); // 👈 sets offline
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: WillPopScope(
        onWillPop: () {
          if (_searching) {
            setState(() {
              _searching = false;
              _searchText = '';
              _searchList.clear();
            });
            return Future.value(false);
          } else {
            return Future.value(true);
          }
        },
        child: Container(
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

            // ===============================
            // FLOATING CHAT BUTTON
            // ===============================
            floatingActionButton: FloatingActionButton(
              elevation: 0,
              backgroundColor: Colors.transparent,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddUserScreen()),
                );
              },
              child: Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                child: const Icon(
                  Icons.add_comment_rounded,
                  color: Colors.white,
                ),
              ),
            ),

            // ===============================
            // APP BAR
            // ===============================
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              toolbarHeight: height * 0.070,
              leadingWidth: 60,
              automaticallyImplyLeading: false,

              title: _searching
                  ? TextField(
                      cursorColor: Colors.white,
                      autofocus: true,
                      style: const TextStyle(
                        color: Colors.white,
                        wordSpacing: 1,
                      ),
                      decoration: const InputDecoration(
                        hintText: "Eg .. Name ,Email",
                        hintStyle: TextStyle(color: Colors.white),
                        border: InputBorder.none,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchText = value.trim().toLowerCase();
                        });
                      },
                    )
                  : const Text("Chats", style: TextStyle(color: Colors.white)),

              leading: GestureDetector(
                onTap: () {
                  setState(() {});
                },
                child: Container(
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: Colors.white.withOpacity(0.5)),
                  ),
                  child: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),

              actions: [
                // SEARCH BUTTON
                _searching
                    ? GestureDetector(
                        onTap: () {
                          setState(() {
                            _searching = false;
                            _searchText = '';
                            _searchList.clear();
                          });
                        },
                        child: _circleIcon(Icons.clear),
                      )
                    : GestureDetector(
                        onTap: () {
                          setState(() {
                            _searching = true;
                          });
                        },
                        child: _circleIcon(Icons.search_sharp),
                      ),

                SizedBox(width: width * 0.02),

                // PROFILE BUTTON
                GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileScreen()),
                    );
                  },
                  child: StreamBuilder<String>(
                    stream: Datacontroller.getUserImageStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Container(
                          height: 50,
                          width: 50,
                          decoration: _circleDecoration(),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        );
                      }

                      final imageUrl = snapshot.data ?? '';

                      return Container(
                        height: 50,
                        width: 50,
                        decoration: _circleDecoration(),
                        child: imageUrl.isEmpty
                            ? const CircleAvatar(
                                backgroundColor: Colors.white,
                                child: Icon(Icons.person, color: Colors.black),
                              )
                            : CircleAvatar(
                                backgroundColor: Colors.transparent,
                                child: ClipOval(
                                  child: CachedNetworkImage(
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    imageUrl: imageUrl,
                                    placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        const Icon(
                                          Icons.person,
                                          size: 30,
                                          color: Colors.white,
                                        ),
                                  ),
                                ),
                              ),
                      );
                    },
                  ),
                ),

                SizedBox(width: width * 0.03),

                // LOGOUT BUTTON
                GestureDetector(
                  onTap: () async {
                    await auth.signOut();
                    Sessioncontroller().userId = null;
                    await Sessioncontroller().clearUser();

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                    );
                  },
                  child: Container(
                    height: 50,
                    width: 50,
                    decoration: _circleDecoration(),

                    child: PopupMenuButton<String>(
                      color: Colors.white.withOpacity(0.30),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(color: Colors.white.withOpacity(0.5)),
                      ),
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onSelected: (value) async {
                        if (value == "Logout") {
                          FirebaseAuth auth = FirebaseAuth.instance;
                          auth.signOut;

                          await ChatService().setOffline();

                          Sessioncontroller().clearUser();

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(),
                            ),
                          );
                        }
                        if (value == "Blocked Users") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BlockedUsersScreen(),
                            ),
                          );
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'Logout',
                          child: ListTile(
                            leading: Icon(Icons.exit_to_app, color: Colors.red),
                            title: Text(
                              'Logout ',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'Blocked Users',
                          child: ListTile(
                            leading: Icon(Icons.block, color: Colors.orange),
                            title: Text(
                              'Blocked Users',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(width: width * 0.04),
              ],
            ),

            // ===============================
            // BODY
            // ===============================
            body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: Datacontroller.getMyChats(),
              builder: (context, chatSnap) {
                if (chatSnap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                if (!chatSnap.hasData || chatSnap.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No chats found",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final chats = chatSnap.data!.docs.map((e) => e.data()).toList();

                return StreamBuilder<List<String>>(
                  stream: ChatService().getBlockedUsersStream(),
                  builder: (context, blockSnap) {
                    final blockedUsers = blockSnap.data ?? [];

                    // ✅ FILTER CHATS HERE
                    final visibleChats = chats.where((chatData) {
                      final members = List<String>.from(chatData['members']);
                      members.remove(Sessioncontroller().userId);
                      final otherUserId = members.first;

                      return !blockedUsers.contains(otherUserId);
                    }).toList();

                    // ✅ SHOW EMPTY STATE
                    if (visibleChats.isEmpty) {
                      return const Center(
                        child: Text(
                          "No chats found",
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    // ✅ BUILD LIST ONCE
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: visibleChats.length,
                      itemBuilder: (context, index) {
                        final chatData = visibleChats[index];

                        final members = List<String>.from(chatData['members']);
                        members.remove(Sessioncontroller().userId);
                        final otherUserId = members.first;

                        return FutureBuilder<
                          DocumentSnapshot<Map<String, dynamic>>
                        >(
                          future: FirebaseFirestore.instance
                              .collection('users')
                              .doc(otherUserId)
                              .get(),
                          builder: (context, userSnap) {
                            if (!userSnap.hasData) return const SizedBox();

                            final userData = userSnap.data!.data();
                            if (userData == null) return const SizedBox();

                            return Column(
                              children: [
                                const SizedBox(height: 16),
                                UserCard(
                                  chatId: chatData['chatId'] ?? '',
                                  addUserScreenCalling: false,
                                  blockeScreenCalling: false,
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
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // reusable circular icon
  Widget _circleIcon(IconData icon) {
    return Container(
      height: 50,
      width: 50,
      decoration: _circleDecoration(),
      child: Icon(icon, color: Colors.white),
    );
  }

  // reusable circle decoration
  BoxDecoration _circleDecoration() {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(50),
      border: Border.all(color: Colors.white.withOpacity(0.5)),
    );
  }
}
