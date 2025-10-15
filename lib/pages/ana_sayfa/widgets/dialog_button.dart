import 'package:flutter/material.dart';

class DialogButton extends StatelessWidget {
  final String text;
  final Color textColor;
  final Color bg1Color;
  final Color bg2Color;
  final VoidCallback onPressed;
  const DialogButton(
      {super.key,
      required this.text,
      required this.textColor,
      required this.bg1Color,
      required this.bg2Color,
      required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bg1Color, bg2Color],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, // önemli!
          shadowColor: Colors.transparent, // gölgeyi kaldırır
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
