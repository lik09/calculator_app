import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  final color;
  final textColor;
  final double fontSize;
  final String buttonText;
  final buttonTapped;
  const MyButton(
      {super.key,
      this.color,
      this.textColor,
      required this.buttonText,
      this.fontSize = 18,
      this.buttonTapped});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: buttonTapped,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              color: color,
              child: Center(
                child: Text(
                  buttonText,
                  style: TextStyle(color: textColor, fontSize: fontSize),
                ),
              ),
            )),
      ),
    );
  }
}
