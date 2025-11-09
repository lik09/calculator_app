import 'package:calculator_app/widgets/buttons.dart';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  var userQuestion = '';
  var userAnswer = '';
  bool isDarkMode = false;

  final List<String> buttons = [
    'C',
    'DEL',
    '%',
    '/',
    '9',
    '8',
    '7',
    'x',
    '6',
    '5',
    '4',
    '-',
    '3',
    '2',
    '1',
    '+',
    '0',
    '.',
    'ANS',
    '=',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.deepPurple[100],
      body: SafeArea(
        child: Column(
          children: [
            // Dark/Light toggle

            // Display area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 15, right: 15, bottom: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            isDarkMode
                                ? Icons.wb_sunny
                                : Icons.nightlight_round,
                            color:
                                isDarkMode ? Colors.amber : Colors.deepPurple,
                          ),
                          onPressed: () {
                            setState(() {
                              isDarkMode = !isDarkMode;
                            });
                          },
                        ),
                      ],
                    ),

                    // User question
                    Container(
                      alignment: Alignment.centerRight,
                      child: Text(
                        userQuestion,
                        style: TextStyle(
                          fontSize: 28,
                          color: isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ),
                    // User answer
                    Container(
                      alignment: Alignment.centerRight,
                      child: Text(
                        userAnswer,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Buttons area
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
                child: GridView.builder(
                  itemCount: buttons.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                  ),
                  itemBuilder: (context, index) {
                    final btnText = buttons[index];

                    // Clear button
                    if (btnText == 'C') {
                      return MyButton(
                        buttonTapped: () {
                          setState(() {
                            userQuestion = '';
                            userAnswer = '';
                          });
                        },
                        buttonText: btnText,
                        color: Colors.green,
                        textColor: Colors.white,
                        fontSize: 20,
                      );
                    }

                    // Delete button
                    if (btnText == 'DEL') {
                      return MyButton(
                        buttonTapped: () {
                          setState(() {
                            if (userQuestion.isNotEmpty) {
                              userQuestion = userQuestion.substring(
                                  0, userQuestion.length - 1);
                            }
                          });
                        },
                        buttonText: btnText,
                        color: Colors.red,
                        textColor: Colors.white,
                        fontSize: 20,
                      );
                    }

                    // Equal button
                    if (btnText == '=') {
                      return MyButton(
                        buttonTapped: () {
                          setState(() {
                            equalPressed();
                          });
                        },
                        buttonText: btnText,
                        color: Colors.deepPurple,
                        textColor: Colors.white,
                        fontSize: 20,
                      );
                    }

                    // ANS button
                    if (btnText == 'ANS') {
                      return MyButton(
                        buttonTapped: () {
                          setState(() {
                            userQuestion = userAnswer;
                            userAnswer = '';
                          });
                        },
                        buttonText: btnText,
                        color: Colors.orange,
                        textColor: Colors.white,
                        fontSize: 20,
                      );
                    }

                    // Other buttons
                    return MyButton(
                      buttonTapped: () {
                        setState(() {
                          if (btnText == '.') {
                            handleDotPressed();
                          } else if (isOperator(btnText)) {
                            handleOperatorPressed(btnText);
                          } else {
                            userQuestion += btnText;
                          }
                        });
                      },
                      buttonText: btnText,
                      color: isOperator(btnText)
                          ? (isDarkMode
                              ? Colors.deepPurple[300]
                              : Colors.deepPurple)
                          : (isDarkMode
                              ? Colors.grey[850]
                              : Colors.deepPurple[50]),
                      textColor: isOperator(btnText)
                          ? Colors.white
                          : (isDarkMode ? Colors.white : Colors.deepPurple),
                      fontSize: 20,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Check if operator
  bool isOperator(String x) {
    return (x == '%' || x == '/' || x == 'x' || x == '-' || x == '+');
  }

  // Handle operator presses (negative numbers support)
  void handleOperatorPressed(String op) {
    if (userQuestion.isEmpty) {
      if (op == '-') userQuestion = '-';
      return;
    }

    final lastChar = userQuestion[userQuestion.length - 1];

    // Negative after operator
    if (op == '-' && isOperator(lastChar) && lastChar != '-') {
      userQuestion += '(-';
      return;
    }

    // Replace last operator
    if (isOperator(lastChar)) {
      userQuestion = userQuestion.substring(0, userQuestion.length - 1) + op;
    } else {
      if (userQuestion.endsWith('(-')) userQuestion += '0)';
      userQuestion += op;
    }
  }

  // Handle dot input
  void handleDotPressed() {
    if (userQuestion.isEmpty) {
      userQuestion = '0.';
      return;
    }

    final lastChar = userQuestion[userQuestion.length - 1];
    if (isOperator(lastChar)) {
      userQuestion += '0.';
    } else {
      final parts = userQuestion.split(RegExp(r'[+\-x/%()]'));
      if (!parts.last.contains('.')) {
        userQuestion += '.';
      }
    }
  }

  // Evaluate expression
  void equalPressed() {
    if (userQuestion.isEmpty) {
      userAnswer = '0';
      return;
    }

    try {
      String finalQuestion =
          userQuestion.replaceAll('x', '*').replaceAll('%', '/100');
      

      Parser p = Parser();
      Expression exp = p.parse(finalQuestion);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      userAnswer =
          eval == eval.toInt() ? eval.toInt().toString() : eval.toString();

      if (userQuestion.endsWith('(-')) userQuestion += '0)';
    } catch (e) {
      userAnswer = 'Error';
    }
  }
}
