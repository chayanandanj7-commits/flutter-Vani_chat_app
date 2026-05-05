import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:message_app/data_handling_models/firebase_data_controller.dart';

class OtherProfileScreen extends StatefulWidget {
  final String name;
  final String userId;
  final String Last_seen;
  final String LastMessage;

  const OtherProfileScreen({
    super.key,

    required this.name,
    required this.userId,
    required this.Last_seen,
    required this.LastMessage,
  });

  @override
  State<OtherProfileScreen> createState() => _OtherProfileScreenState();
}

class _OtherProfileScreenState extends State<OtherProfileScreen> {
  @override
  Widget build(BuildContext context) {
   
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context); // tap outside closes dialog
        },
        child: Material(
          color: Colors.transparent,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.only(
              left: 30,
              right: 30,
              top: 100,
              bottom: 200,
            ),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              margin: EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.white.withOpacity(0.40)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    StreamBuilder(
                      stream: Datacontroller.getOthersProfileData(
                        widget.userId,
                      ),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return const Center(
                            child: Text("Something went wrong"),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text("No profile data found"),
                          );
                        }

                        final userData = snapshot.data!.docs.first.data();
                        return Column(
                          children: [
                            SizedBox(height: height * 0.03),
                            Text(
                              "Profile",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 30,
                              ),
                            ),

                            SizedBox(height: height * 0.06),
                            userData['image'] == ''
                                ? Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.20),
                                      borderRadius: BorderRadius.circular(90),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.2),
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 70,
                                      backgroundColor: Colors.transparent,
                                      child: Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : CircleAvatar(
                                    radius: 70,
                                    backgroundColor: Colors.white,
                                    backgroundImage: CachedNetworkImageProvider(
                                      userData['image'].toString(),
                                    ),
                                  ),
                            SizedBox(height: height * 0.02),
                            Text(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              userData['name'],
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                            Text(
                              userData['email'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                            Text(
                              userData['about'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),

                            SizedBox(height: height * 0.02),
                            Align(
                              alignment: AlignmentGeometry.center,
                              child: Row(
                                children: [
                                  Text(
                                    "Status  :  ",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),

                                  SizedBox(width: width * 0.02),
                                  Text(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    userData['is_online']
                                        ? "Online"
                                        : widget.LastMessage.isEmpty
                                        ? "Last seen Not available"
                                        : "Last seen at ${widget.Last_seen}",

                                    style: TextStyle(
                                      color: userData['is_online']
                                          ? Colors.green
                                          : Colors.white,
                                      fontSize: userData['is_online'] ? 20 : 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
