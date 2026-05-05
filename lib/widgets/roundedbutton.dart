import 'package:flutter/material.dart';

class Roundedbutton extends StatelessWidget {
  final String title;
  final Color color;
  final VoidCallback onTap;
  final bool loading;
  const Roundedbutton({
    super.key,
    required this.title,
    this.color = Colors.blue,
    required this.onTap,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.20),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: Colors.white.withOpacity(0.5)),
        ),
        child: Center(
          child: loading
              ? CircularProgressIndicator(color: Colors.white)
              : Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
        ),
      ),
    );
  }
}
