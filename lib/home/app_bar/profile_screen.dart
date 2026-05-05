import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:message_app/authentication/Login/login_screen.dart';
import 'package:message_app/data_handling_models/chat_data_controller.dart';
import 'package:message_app/data_handling_models/firebase_data_controller.dart';
import 'package:message_app/sessioncontroller/sessioncontroller.dart';
import 'package:message_app/widgets/roundedbutton.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userData;

  bool loading = false;
  bool isLoadingData = true;
  bool uploadingImage = false;

  TextEditingController namecontroller = TextEditingController();
  TextEditingController descriptioncontroller = TextEditingController();

  final _formkey = GlobalKey<FormState>();
  String? _image;
  final _auth = FirebaseAuth.instance;
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final snapshot = await Datacontroller.getselfdata().first;

      if (snapshot.docs.isNotEmpty) {
        userData = snapshot.docs.first.data();

        namecontroller.text = userData?['name'] ?? '';
        descriptioncontroller.text = userData?['about'] ?? '';
      }
    } catch (e) {
      print(e);
    }

    setState(() {
      isLoadingData = false;
    });
  }

  Future<void> pickImage(ImageSource source) async {
    PermissionStatus status;

    if (source == ImageSource.camera) {
      status = await Permission.camera.request();
    } else {
      status = await Permission.photos.request();
    }

    if (!status.isGranted) return;

    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      Navigator.pop(context);

      setState(() => uploadingImage = true);

      try {
        await Datacontroller.uploadToCloudinary(image.path);
        await Datacontroller.uploadProfileImage(image.path);

        setState(() {
          _image = image.path;
        });
      } catch (e) {
        print(e);
      }

      setState(() => uploadingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    final imageUrl = userData?['image'] ?? '';
    final email = userData?['email'] ?? '';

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
        resizeToAvoidBottomInset: true, // ✅ FIXED
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          toolbarHeight: height * 0.11,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          flexibleSpace: appBar(context),
          title: const Text(
            "Profile",
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),

        body: uploadingImage || isLoadingData
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : userData == null
            ? const Center(child: Text("No profile data found"))
            : LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Form(
                          key: _formkey,
                          child: Column(
                            children: [
                              SizedBox(height: height * 0.06),

                              // PROFILE IMAGE
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 60,
                                    backgroundColor: Colors.transparent,
                                    child: ClipOval(
                                      child: _image != null
                                          ? Image.file(
                                              File(_image!),
                                              width: 120,
                                              height: 120,
                                              fit: BoxFit.cover,
                                            )
                                          : imageUrl.isEmpty
                                          ? const Icon(Icons.person, size: 60)
                                          : CachedNetworkImage(
                                              imageUrl: imageUrl,
                                              width: 120,
                                              height: 120,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),

                                  Positioned(
                                    bottom: 0,
                                    right: 10,
                                    child: GestureDetector(
                                      onTap: () => ShowBottomSheet(context),
                                      child: const CircleAvatar(
                                        child: Icon(Icons.edit),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: height * 0.02),

                              Text(
                                email,
                                style: const TextStyle(color: Colors.white),
                              ),

                              SizedBox(height: height * 0.05),

                              // NAME
                              TextFormField(
                                cursorColor: Colors.white,
                                controller: namecontroller,
                                style: const TextStyle(color: Colors.white),
                                validator: (v) =>
                                    v!.isEmpty ? "Enter name" : null,
                                decoration: InputDecoration(
                                  label: const Text(
                                    "Name",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(
                                      color: Colors.white,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(
                                      color: Colors.blue,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: height * 0.03),

                              // DESCRIPTION
                              TextFormField(
                                cursorColor: Colors.white,
                                controller: descriptioncontroller,
                                style: const TextStyle(color: Colors.white),
                                validator: (v) =>
                                    v!.isEmpty ? "Enter description" : null,
                                decoration: InputDecoration(
                                  label: const Text(
                                    "Description",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.info,
                                    color: Colors.white,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(
                                      color: Colors.white,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(
                                      color: Colors.blue,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: height * 0.03),

                              // UPDATE BUTTON
                              Roundedbutton(
                                title: "Update",
                                color: Colors.blue,
                                loading: loading,
                                onTap: () async {
                                  FocusScope.of(
                                    context,
                                  ).unfocus(); // ✅ keyboard down

                                  if (_formkey.currentState!.validate()) {
                                    setState(() => loading = true);

                                    try {
                                      await Datacontroller.updateProfile(
                                        namecontroller.text,
                                        descriptioncontroller.text,
                                      );
                                    } catch (e) {
                                      print(e);
                                    }

                                    setState(() => loading = false);
                                  }
                                },
                              ),

                              SizedBox(height: height * 0.03),

                              // LOGOUT
                              Roundedbutton(
                                title: "Log out",
                                color: Colors.red,
                                loading: false,
                                onTap: () async {
                                  await _auth.signOut();
                                  Sessioncontroller().clearUser();
                                  await ChatService().setOffline();

                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LoginScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<dynamic> ShowBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      builder: (_) {
        final height = MediaQuery.of(context).size.height;
        final width = MediaQuery.of(context).size.width;
        return Container(
          height: height * 0.4,
          child: Column(
            children: [
              SizedBox(height: height * 0.09),

              const Text("Pick Image"),
              SizedBox(height: height * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.image, size: 90),
                  ),
                  SizedBox(width: width * 0.05),

                  IconButton(
                    onPressed: () => pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera, size: 90),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget appBar(BuildContext context) {
    return Container();
  }
}
