import 'package:flutter/material.dart';
import 'package:message_app/authentication/Signup/UserChecking.dart';
import 'package:message_app/home/home_screen.dart';
import 'package:message_app/widgets/roundedbutton.dart';

class UserDetailsScreen extends StatefulWidget {
  final String email;
  const UserDetailsScreen({super.key, required this.email});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  TextEditingController namecontorller = TextEditingController();
  TextEditingController aboutcontroller = TextEditingController();
  final _formkey = GlobalKey<FormState>();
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
          title: Text(
            "About your self",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          centerTitle: true,
          toolbarHeight: 60,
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
                      child: TextFormField(
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        controller: namecontorller,
                        cursorColor: Colors.white,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return "please Enter name ";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: '  Enter your name',
                          hintStyle: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ),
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
                      child: TextFormField(
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        controller: aboutcontroller,
                        cursorColor: Colors.white,

                        validator: (value) {
                          if (value!.isEmpty) {
                            return "please enter Description ";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: '  About ',
                          border: InputBorder.none,
                          hintStyle: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: height * 0.02),

                Roundedbutton(
                  title: "Next ",
                  color: Colors.blue,
                  onTap: () async {
                    if (_formkey.currentState!.validate()) {
                      setState(() {
                        loading = true;
                      });
                      await UserChecking()
                          .createUser(
                            namecontorller.text,
                            aboutcontroller.text,
                            widget.email,
                          )
                          .then((onValue) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HomeScreen(),
                              ),
                            );
                          })
                          .onError((error, stackTrace) {
                            setState(() {
                              loading = false;
                            });
                          });
                      setState(() {
                        loading = false;
                      });
                    }
                  },
                  loading: loading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
