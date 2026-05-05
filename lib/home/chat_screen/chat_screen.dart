// ==============================
// FILE 3: chat_screen.dart
// ==============================
// CHANGES MADE IN THIS FILE:
// 1. Added TextEditingController dispose() to prevent memory leak
// 2. Fixed StreamBuilder loading logic
// 3. Fixed message list UI
// 4. Added reverse: true so latest message stays at bottom naturally
// 5. Added padding for cleaner spacing
// 6. Fixed send button logic
// 7. Added comments everywhere for clarity

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:message_app/data_handling_models/chat_data_controller.dart';
import 'package:message_app/home/chat_screen/other_profile_screen.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';
import 'package:message_app/widgets/message_card.dart';
import 'package:message_app/widgets/roundedbutton.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ChatScreen extends StatefulWidget {
  final String lastMessage;
  final String userId;
  final String imageUrl;
  final String name;
  final bool blockeScreenCalling;

  final String last_seen;

  const ChatScreen({
    super.key,
    required this.userId,
    required this.imageUrl,
    required this.name,

    required this.last_seen,
    required this.lastMessage,
    required this.blockeScreenCalling,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  bool loading = false;
  bool _showemoji = false;
  // Controller for typing message
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // This will store current chat room id
  String? chatId;
  String? chatIdforseen;

  @override
  void initState() {
    super.initState();
    initChat();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> initChat() async {
    final id = await ChatService().createChatRoom(
      Sessioncontroller().userId!,
      widget.userId,
    );

    if (!mounted) return;

    setState(() {
      chatId = id;
    });
    scrollToBottom();

    // run in background, don't block UI
    ChatService().markMessagesAsSeen(id, Sessioncontroller().userId!);
  }

  // Create or get existing chat room

  // IMPORTANT: dispose controller when screen closes
  @override
  void dispose() {
    messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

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
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: WillPopScope(
          onWillPop: () {
            if (_showemoji) {
              setState(() {
                _showemoji = !_showemoji;
              });
              return Future.value(false);
            } else {
              return Future.value(true);
            }
          },
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              toolbarHeight: height * 0.11,
              flexibleSpace: appBar(context, widget.userId),
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
            ),
            body: Column(
              children: [
                SizedBox(height: height * 0.01),

                // =========================
                // MESSAGES LIST
                // =========================
                Expanded(
                  child: chatId == null
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : StreamBuilder<QuerySnapshot>(
                          stream: ChatService().getMessages(chatId!),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              );
                            }
                            // Loading
                            if (snapshot.hasError) {
                              return const Center(
                                child: Text(
                                  "Something went wrong",
                                  style: TextStyle(color: Colors.white),
                                ),
                              );
                            }

                            // No messages
                            if (!snapshot.hasData ||
                                snapshot.data!.docs.isEmpty) {
                              return const Center(
                                child: Text(
                                  "Say hi 👋",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 30,
                                  ),
                                ),
                              );
                            }

                            final messages = snapshot.data!.docs;
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (_scrollController.hasClients) {
                                _scrollController.jumpTo(
                                  _scrollController.position.maxScrollExtent,
                                );
                              }
                            });

                            // mark incoming unread messages as seen whenever stream updates
                            ChatService().markMessagesAsSeen(
                              chatId!,
                              Sessioncontroller().userId!,
                            );

                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),

                              // keeps latest message at bottom naturally
                              reverse: false,
                              controller: _scrollController,

                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final messageDoc = messages[index];
                                final messageId = messageDoc.id;

                                final message =
                                    messages[index].data()
                                        as Map<String, dynamic>;

                                final String msg = message['text'] ?? '';
                                final String fromId = message['senderId'] ?? '';
                                final String time =
                                    message['msgSendedTime'] ?? '';
                                bool isSeen = message['isSeen'] ?? false;

                                return GestureDetector(
                                  onLongPress: () {
                                    if (fromId == Sessioncontroller().userId) {
                                      _showMessageOptions(
                                        chatId.toString(),
                                        messageId,
                                        msg,
                                      );
                                    }
                                  },
                                  child: MessageCard(
                                    chatId: chatId.toString(),
                                    messageId: messageId,

                                    fromid: fromId,
                                    msg: msg,
                                    time: time,
                                    isSeen: isSeen,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),

                // =========================
                // CHAT INPUT
                // ========================
                widget.blockeScreenCalling
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 50,
                              ),
                              child: Roundedbutton(
                                title: "Unblock",
                                onTap: () async {
                                  setState(() {
                                    loading = true;
                                  });
                                  await ChatService.unblockUser(widget.userId);
                                  setState(() {
                                    loading = false;
                                  });
                                  Navigator.pop(context);
                                },
                                loading: loading,
                              ),
                            ),
                          ),
                        ],
                      )
                    : chatInput(context),

                if (_showemoji)
                  SizedBox(
                    height: height * .35,
                    child: EmojiPicker(
                      textEditingController: messageController,
                      config: Config(
                        height: 256,

                        checkPlatformCompatibility: true,
                        emojiViewConfig: EmojiViewConfig(
                          backgroundColor: Colors.white,
                          columns: 8,
                          // Issue: https://github.com/flutter/flutter/issues/28894
                          emojiSizeMax: 28 * (Platform.isIOS ? 1.30 : 1.0),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // APP BAR UI
  // =========================
  Widget appBar(BuildContext context, String userId) {
    String lastSeen = "";
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;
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

          GestureDetector(
            onTap: () {
              showDialog(
                barrierDismissible: true,
                barrierColor: Colors.transparent,

                context: context,
                builder: (context) {
                  return OtherProfileScreen(
                    Last_seen: lastSeen,
                    LastMessage: widget.lastMessage,
                    userId: userId,

                    name: widget.name,
                  );
                },
              );
            },
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),

                widget.imageUrl.isEmpty
                    ? const CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, color: Colors.black),
                      )
                    : CircleAvatar(
                        radius: 22,
                        child: ClipOval(
                          child: CachedNetworkImage(
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            imageUrl: widget.imageUrl,
                            placeholder: (context, url) =>
                                const CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.person),
                          ),
                        ),
                      ),

                SizedBox(width: width * 0.03),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    StreamBuilder<Map<String, dynamic>>(
                      stream: ChatService().getUserPresence(widget.userId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Text(
                            "Offline",
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          );
                        }

                        final presence = snapshot.data!;
                        final bool isOnline = presence['is_online'];
                        lastSeen = presence['last_seen'];

                        return SizedBox(
                          width: width * 0.4,
                          child: Text(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            widget.lastMessage == ""
                                ? ""
                                : isOnline
                                ? "Online"
                                : "Last seen at $lastSeen",
                            style: TextStyle(
                              color: isOnline ? Colors.green : Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                SizedBox(width: width * 0.1),

                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: 50,
                        width: 50,
                        decoration: _circleDecoration(),

                        child: PopupMenuButton<String>(
                          color: Colors.white.withOpacity(0.30),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                          icon: const Icon(
                            Icons.more_vert,
                            color: Colors.white,
                          ),
                          onSelected: (value) async {
                            if (value == "Clear Chat") {
                              await ChatService().deleteChat(chatId.toString());
                              setState(() {});
                            }
                            if (value == "Blocke User") {
                              Navigator.pop(context);
                              await ChatService.blockUser(widget.userId);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'Clear Chat',
                              child: ListTile(
                                leading: Icon(Icons.clear, color: Colors.red),
                                title: Text(
                                  'Clear Chat ',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'Blocke User',
                              child: ListTile(
                                leading: Icon(
                                  Icons.block,
                                  color: Colors.orange,
                                ),
                                title: Text(
                                  'Blocke User',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: width * 0.05),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // CHAT INPUT UI
  // =========================
  Widget chatInput(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.20),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: Colors.white.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            SizedBox(width: width * 0.03),

            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.30),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.white.withOpacity(0.5)),
              ),
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() {
                    _showemoji = !_showemoji;
                  });
                },
                child: Icon(Icons.emoji_emotions, color: Colors.white),
              ),
            ),

            SizedBox(width: width * 0.03),

            Expanded(
              child: TextFormField(
                controller: messageController,
                onTap: () {
                  if (_showemoji) {
                    setState(() {
                      _showemoji = !_showemoji;
                    });
                  }
                },
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Message...",
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
              ),
            ),

            SizedBox(width: width * 0.03),

            GestureDetector(
              onTap: () {
                final text = messageController.text.trim();

                if (text.isEmpty || chatId == null) return;

                // 🔥 CLEAR IMMEDIATELY (fast UI)
                messageController.clear();

                // optional: remove emoji panel
                if (_showemoji) {
                  setState(() {
                    _showemoji = false;
                  });
                }

                // 🔥 SEND IN BACKGROUND (no await)
                ChatService().sendMessage(
                  chatId!,
                  text,
                  Sessioncontroller().userId!,
                );

                scrollToBottom();
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.30),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  radius: 20,
                  child: Icon(
                    PhosphorIcons.paperPlaneTilt(),
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            SizedBox(width: width * 0.03),
          ],
        ),
      ),
    );
  }

  BoxDecoration _circleDecoration() {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(50),
      border: Border.all(color: Colors.white.withOpacity(0.5)),
    );
  }

  void _showMessageOptions(String chatId, String messageId, String oldMessage) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: ListTile(
                  tileColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  leading: const Icon(Icons.edit, color: Colors.white),
                  title: const Text(
                    "Edit Message",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showEditDialog(chatId, messageId, oldMessage);
                  },
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: ListTile(
                  tileColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text(
                    "Delete Message",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    await ChatService().deleteMessage(chatId, messageId);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditDialog(String chatId, String messageId, String oldMessage) {
    final controller = TextEditingController(text: oldMessage);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          contentPadding: EdgeInsets.zero,
          content: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withOpacity(0.25),
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Edit Message",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: controller,
                  style: const TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                  decoration: InputDecoration(
                    hintText: "Edit message...",
                    hintStyle: const TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Colors.white,
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Colors.white,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final newText = controller.text.trim();
                        if (newText.isNotEmpty) {
                          Navigator.pop(context);
                          await ChatService().editMessage(
                            chatId,
                            messageId,
                            newText,
                          );
                        }
                      },
                      child: const Text(
                        "Save",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
