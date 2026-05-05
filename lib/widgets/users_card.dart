import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:message_app/data_handling_models/chat_data_controller.dart';
import 'package:message_app/data_handling_models/firebase_data_controller.dart';
import 'package:message_app/home/chat_screen/chat_screen.dart';

class UserCard extends StatefulWidget {
  final bool addUserScreenCalling;
  final String userId;
  final String name;
  final bool blockeScreenCalling;
  final String chatId;

  final String Lastmessage;
  final String image;
  final String last_seen;
  const UserCard({
    super.key,
    required this.name,

    required this.Lastmessage,
    required this.image,
    required this.userId,
    required this.last_seen,
    required this.blockeScreenCalling,
    required this.addUserScreenCalling,
    this.chatId = "",
  });

  @override
  State<UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<UserCard> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    return Container(
      height: 70,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Center(
        child: ListTile(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  blockeScreenCalling: widget.blockeScreenCalling,
                  lastMessage: widget.Lastmessage,
                  last_seen: widget.last_seen,
                  imageUrl: widget.image,
                  name: widget.name,
                  userId: widget.userId,
                ),
              ),
            );
          },
          leading: widget.image == ''
              ? CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.transparent,
                  child: Icon(Icons.person, color: Colors.white),
                )
              : CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  backgroundImage: CachedNetworkImageProvider(widget.image),
                ),
          title: Text(
            widget.name.toString(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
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

                  return Text(
                    isOnline ? "Online" : "offilne",
                    style: TextStyle(
                      color: isOnline ? Colors.green : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              SizedBox(width: width * 0.02),

              if (!widget.addUserScreenCalling)
                Container(
                  height: 50,
                  width: 50,
                  decoration: _circleDecoration(),
                  child: PopupMenuButton<String>(
                    color: Colors.white.withOpacity(0.30),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: Colors.white.withOpacity(0.5)),
                    ),

                    onSelected: (value) async {
                      if (value == 'blocked') {
                        if (widget.blockeScreenCalling) {
                          await ChatService.unblockUser(widget.userId);
                        } else {
                          await ChatService.blockUser(widget.userId);
                        }
                      }

                      if (value == 'Delete') {
                        await Datacontroller.deleteUserInMyList(
                          widget.userId.toString(),
                        );
                      }
                    },

                    icon: Icon(Icons.more_vert, color: Colors.white),
                    itemBuilder: (context) => [
                      if (!widget.blockeScreenCalling)
                        PopupMenuItem(
                          value: 'Delete',
                          child: ListTile(
                            leading: Icon(Icons.delete, color: Colors.red),
                            title: Text(
                              "Delete",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),

                      PopupMenuItem(
                        value: 'blocked',
                        child: ListTile(
                          leading: Icon(Icons.block, color: Colors.orange),
                          title: Text(
                            widget.blockeScreenCalling
                                ? 'Unblock User'
                                : 'Block User',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          subtitle: Text(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            widget.Lastmessage == "" ? 'Say hi 👋' : widget.Lastmessage,
            style: TextStyle(color: Colors.white),
          ),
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
}
