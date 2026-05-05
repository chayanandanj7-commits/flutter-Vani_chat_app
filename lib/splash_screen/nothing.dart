import 'package:cached_network_image/cached_network_image.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

import 'package:message_app/authentication/Login/login_screen.dart';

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

  bool isLoadingData = true;

  bool _isDataSet = false;

  bool uploadingImage = false;

  TextEditingController namecontroller = TextEditingController();

  TextEditingController descriptioncontroller = TextEditingController();

  final _formkey = GlobalKey<FormState>();

  String? _image;

  final _auth = FirebaseAuth.instance;

  bool loading = false;

  final ImagePicker picker = ImagePicker();

  Future<void> pickImage(ImageSource source) async {
    PermissionStatus status;

    if (source == ImageSource.camera) {
      status = await Permission.camera.request();
    } else {
      status = await Permission.photos.request();
    }

    if (!status.isGranted) {
      return;
    }

    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      Navigator.pop(context);

      setState(() {
        uploadingImage = true;
      });

      await Datacontroller.uploadToCloudinary(image.path);

      await Datacontroller.uploadProfileImage(image.path);

      _image = image.path;

      setState(() {
        uploadingImage = false;
      });
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final height = size.height;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF833AB4), // purple

            Color(0xFFE1306C), // pink

            Color(0xFFFD1D1D), // red

            Color(0xFFFCAF45), // orange
          ],

          begin: Alignment.topLeft,

          end: Alignment.bottomRight,
        ),
      ),

      child: Scaffold(
        resizeToAvoidBottomInset: false,

        backgroundColor: Colors.transparent,

        appBar: AppBar(
          centerTitle: true,

          toolbarHeight: height * 0.11,

          automaticallyImplyLeading: false,

          backgroundColor: Colors.transparent,

          flexibleSpace: appBar(context),

          title: Text(
            "Profile",

            style: TextStyle(
              fontSize: 25,

              fontWeight: FontWeight.bold,

              color: Colors.white,
            ),
          ),
        ),

        body: uploadingImage
            ? Center(child: CircularProgressIndicator(color: Colors.white))
            : StreamBuilder(
                stream: Datacontroller.getselfdata(),

                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(child: Text("Something went wrong"));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No profile data found"));
                  }

                  final userData = snapshot.data!.docs.first.data();

                  if (!_isDataSet) {
                    namecontroller.text = userData['name'] ?? '';

                    descriptioncontroller.text = userData['about'] ?? '';

                    _isDataSet = true;
                  }

                  return LayoutBuilder(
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

                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadiusGeometry.circular(60),

                                        child: CircleAvatar(
                                          radius: 60,

                                          child:
                                              (_image == null &&
                                                  (userData['image'] == null ||
                                                      userData['image']
                                                          .toString()
                                                          .trim()
                                                          .isEmpty))
                                              ? const Icon(
                                                  Icons.person,

                                                  size: 60,
                                                )
                                              : ClipOval(
                                                  child: _image != null
                                                      ? Image.file(
                                                          File(_image!),

                                                          width: 120,

                                                          height: 120,

                                                          fit: BoxFit.cover,
                                                        )
                                                      : CachedNetworkImage(
                                                          imageUrl:
                                                              userData['image'],

                                                          width: 120,

                                                          height: 120,

                                                          fit: BoxFit.cover,

                                                          placeholder:
                                                              (context, url) =>
                                                                  const CircularProgressIndicator(
                                                                    color: Colors
                                                                        .white,
                                                                  ),

                                                          errorWidget:
                                                              (
                                                                context,

                                                                url,

                                                                error,
                                                              ) => const Icon(
                                                                Icons.person,

                                                                size: 60,

                                                                color:
                                                                    Colors.blue,
                                                              ),
                                                        ),
                                                ),
                                        ),
                                      ),

                                      Positioned(
                                        bottom: 0,

                                        right: 10,

                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.15,
                                            ),

                                            borderRadius: BorderRadius.circular(
                                              50,
                                            ),

                                            border: Border.all(
                                              color: Colors.white.withOpacity(
                                                0.5,
                                              ),
                                            ),
                                          ),

                                          child: CircleAvatar(
                                            backgroundColor: Colors.transparent,

                                            child: GestureDetector(
                                              onTap: () {
                                                ShowBottomSheet(context);
                                              },

                                              child: Icon(
                                                Icons.edit,

                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: height * 0.02),

                                  Text(
                                    userData['email'],

                                    style: TextStyle(
                                      fontSize: 15,

                                      color: Colors.white,
                                    ),
                                  ),

                                  SizedBox(height: height * 0.05),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          style: TextStyle(color: Colors.white),

                                          controller: namecontroller,

                                          validator: (value) {
                                            if (value!.isEmpty) {
                                              return "please enter your name";
                                            }

                                            return null;
                                          },

                                          decoration: InputDecoration(
                                            label: Text(
                                              "Name",

                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),

                                            prefixIcon: Icon(
                                              Icons.person,

                                              color: Colors.white,
                                            ),

                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),

                                              borderSide: const BorderSide(
                                                color: Colors.white,

                                                width: 1.5,
                                              ),
                                            ),

                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),

                                              borderSide: const BorderSide(
                                                color: Colors.white,

                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: height * 0.03),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          style: TextStyle(color: Colors.white),

                                          controller: descriptioncontroller,

                                          validator: (value) {
                                            if (value!.isEmpty) {
                                              return "please enter your description about yourself ";
                                            }

                                            return null;
                                          },

                                          decoration: InputDecoration(
                                            prefixIcon: Icon(
                                              Icons.error,

                                              color: Colors.white,
                                            ),

                                            label: Text(
                                              "Description",

                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),

                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),

                                              borderSide: const BorderSide(
                                                color: Colors.white,

                                                width: 1.5,
                                              ),
                                            ),

                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),

                                              borderSide: const BorderSide(
                                                color: Colors.white,

                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: height * 0.03),

                                  Roundedbutton(
                                    title: "Update",

                                    color: Colors.blue,

                                    onTap: () {
                                      if (_formkey.currentState!.validate()) {
                                        setState(() {
                                          loading = true;
                                        });

                                        try {
                                          Datacontroller.updateProfile(
                                            namecontroller.text,

                                            descriptioncontroller.text,
                                          );

                                          setState(() {
                                            loading = false;
                                          });
                                        } catch (e) {
                                          setState(() {
                                            loading = false;
                                          });
                                        }
                                      }
                                    },

                                    loading: false,
                                  ),

                                  SizedBox(height: height * 0.03),

                                  Padding(
                                    padding: EdgeInsetsGeometry.symmetric(
                                      horizontal: 100,
                                    ),

                                    child: Roundedbutton(
                                      title: "Log out",

                                      color: Colors.red,

                                      onTap: () async {
                                        Sessioncontroller().clearUser();

                                        Navigator.pushReplacement(
                                          context,

                                          MaterialPageRoute(
                                            builder: (context) => LoginScreen(),
                                          ),
                                        );

                                        await _auth.signOut();
                                      },

                                      loading: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }

  Future<dynamic> ShowBottomSheet(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final height = size.height;

    return showModalBottomSheet(
      context: context,

      builder: (_) {
        return SizedBox(
          width: double.infinity,

          height: 300,

          child: Column(
            children: [
              SizedBox(height: height * 0.03),

              Text(
                "Pick the picture",

                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),

                textAlign: TextAlign.center,
              ),

              SizedBox(height: height * 0.05),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            await pickImage(ImageSource.gallery);
                          },

                          child: ClipRRect(
                            child: CircleAvatar(
                              radius: 60,

                              child: Image.asset('assets/images/gallery.png'),
                            ),
                          ),
                        ),

                        SizedBox(height: height * 0.010),

                        Text(
                          "Gallery",

                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            await pickImage(ImageSource.camera);
                          },

                          child: ClipRRect(
                            child: CircleAvatar(
                              radius: 60,

                              child: Image.asset('assets/images/camera.png'),
                            ),
                          ),
                        ),

                        SizedBox(height: 0.010),

                        Text(
                          "Camera",

                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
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
