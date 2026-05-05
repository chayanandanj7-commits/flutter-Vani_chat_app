import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:message_app/data_handling_models/chat_data_controller.dart';
import 'package:message_app/data_handling_models/firebase_data_controller.dart';

import 'package:message_app/widgets/users_card.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  TextEditingController emailcontroller = TextEditingController();
  List<Map<String, dynamic>> _list = [];

  // searched users list
  final List<Map<String, dynamic>> _searchList = [];
  final _formkey = GlobalKey<FormState>();
  bool _searching = false;
  bool loading = false;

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
          toolbarHeight: height * 0.10,
          flexibleSpace: appBar(),
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          title: Text(
            "Add New User",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: height * 0.02),

                Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: Colors.white.withOpacity(0.5)),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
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
                          _searchList.clear();

                          final search = value.trim().toLowerCase();

                          if (search.isEmpty) {
                            _searching = false;
                          } else {
                            _searching = true;

                            for (var i in _list) {
                              final name = i['name']
                                  .toString()
                                  .trim()
                                  .toLowerCase();
                              final email = i['email']
                                  .toString()
                                  .trim()
                                  .toLowerCase();

                              if (name.contains(search) ||
                                  email.contains(search)) {
                                _searchList.add(i);
                              }
                            }
                          }

                          setState(() {});
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height * 0.02),

                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: Datacontroller.getuserdata(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(child: Text("No users found"));
                      }

                      final users = snapshot.data!.docs;
                      _list = users.map((user) => user.data()).toList();

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ListView.builder(
                          itemCount: _searching
                              ? _searchList.length
                              : _list.length,
                          itemBuilder: (context, index) {
                            final data = _searching
                                ? _searchList[index]
                                : _list[index];
                            return FutureBuilder<String>(
                              future: ChatService().getLastMessage(
                                data['id'].toString(),
                              ),
                              builder: (context, snapshot) {
                                final lastMsg = snapshot.data ?? '';

                                return Column(
                                  children: [
                                    SizedBox(height: height * 0.020),
                                    UserCard(
                                      addUserScreenCalling:true,
                                      blockeScreenCalling: false,
                                      last_seen: data['last_seen'].toString(),
                                      userId: data['id'].toString(),
                                      image: data['image'].toString(),
                                      name: data['name'].toString(),
                                      Lastmessage: lastMsg.isEmpty
                                          ? "Say hi 👋"
                                          : lastMsg,
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget appBar() {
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
