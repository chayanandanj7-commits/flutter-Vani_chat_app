import 'package:flutter/material.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';

class MessageCard extends StatefulWidget {
  final String fromid;
  final String msg;
  final String time;
  final bool isSeen;
  final String messageId;
  final String chatId;

  const MessageCard({
    super.key,
    required this.fromid,
    required this.msg,
    required this.time,
    required this.isSeen,
    required this.messageId,
    required this.chatId,
  });

  @override
  State<MessageCard> createState() => _MessageCardState();
}

class _MessageCardState extends State<MessageCard> {
  @override
  Widget build(BuildContext context) {
    return widget.fromid == Sessioncontroller().userId.toString()
        ? blueMsg()
        : orangeMsg();
  }

  Widget orangeMsg() {
    final size = MediaQuery.of(context).size;
    final height = size.height;

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                padding: const EdgeInsets.all(10),
                child: Text(
                  widget.msg,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ),
            SizedBox(height: height * 0.009),
            Row(
              children: [
                Text(
                  widget.time,
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget blueMsg() {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                    bottomLeft: Radius.circular(30),
                  ),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                padding: const EdgeInsets.all(10),
                child: Text(
                  widget.msg,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ),
            SizedBox(height: height * 0.005),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  widget.isSeen ? Icons.done_all : Icons.done,
                  size: 18,
                  color: widget.isSeen ? Colors.blue : Colors.grey,
                ),
                SizedBox(width: width * 0.02),
                Text(
                  widget.time,
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
