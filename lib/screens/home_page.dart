import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // State variables for calculation
  String displayValue = '0';
  String expression = ''; // Stores the full expression for calculation

  // Define the button labels in a 2D list for the grid layout
  final List<List<String>> buttonLayout = const [
    ['AC', '+/-', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  // Helper to check if a string ends with an operator
  bool _endsWithOperator(String exp) {
    if (exp.isEmpty) return false;
    String lastChar = exp.substring(exp.length - 1);
    return ['÷', '×', '+', '-'].contains(lastChar);
  }

  // --- Logic Function: Modified to handle validation and new operators ---
  void _onButtonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'AC') {
        displayValue = '0';
        expression = '';
      } else if (buttonText == '+/-') {
        // Simple sign change logic: applies to the current number/result only.
        if (displayValue != '0' && displayValue != 'Error') {
          if (displayValue.startsWith('-')) {
            displayValue = displayValue.substring(1);
          } else {
            displayValue = '-' + displayValue;
          }
          expression = displayValue;
        }
      } else if (buttonText == '%') {
        // Calculate percentage (divides the current number/result by 100)
        if (displayValue != '0' && displayValue != 'Error') {
          try {
            double value = double.parse(displayValue);
            displayValue = (value / 100).toString();
            // Optional: trim trailing zeros if it's an integer percentage
            if (displayValue.endsWith('.0')) {
              displayValue = displayValue.substring(0, displayValue.length - 2);
            }
            expression = displayValue;
          } catch (e) {
            displayValue = 'Error';
            expression = '';
          }
        }
      } else if (buttonText == '=') {
        // FIX 1: Check if the expression is incomplete (ends with an operator)
        if (_endsWithOperator(expression)) {
          // Do nothing or display a message, but don't crash
          displayValue = 'Error: Invalid End';
          // Optional: clear expression or keep it for correction
          expression = '';
          return;
        }

        try {
          // Replace user-friendly symbols with internal ones
          String finalExpression =
              expression.replaceAll('×', '*').replaceAll('÷', '/');

          // Use the math_expressions library for evaluation
          Parser p = Parser();
          Expression exp = p.parse(finalExpression);
          ContextModel cm = ContextModel();

          // Evaluate the expression and format the result
          double result = exp.evaluate(EvaluationType.REAL, cm);

          // Check for floating point issues and display as int if possible
          if (result == result.toInt()) {
            displayValue = result.toInt().toString();
          } else {
            // Limit to a certain number of decimal places
            displayValue = result
                .toStringAsFixed(10) // Increased precision to 10
                .replaceAll(RegExp(r"0+$"), "")
                .replaceAll(RegExp(r"\.$"), "");
          }
          expression = displayValue; // Set the result as the new expression
        } catch (e) {
          displayValue = 'Error';
          expression = '';
        }
      } else {
        // Handle general input (numbers and operators)
        if (expression.isEmpty || expression == '0' || expression == 'Error') {
          // If the first input is an operator, start with '0'
          if (['÷', '×', '+', '-'].contains(buttonText)) {
            expression = '0' + buttonText;
          } else {
            expression = buttonText;
          }
        } else {
          // Prevent multiple operators right after each other (e.g., '1++')
          String lastChar = expression.substring(expression.length - 1);
          bool lastIsOperator = ['÷', '×', '+', '-'].contains(lastChar);
          bool newIsOperator = ['÷', '×', '+', '-'].contains(buttonText);

          if (lastIsOperator && newIsOperator) {
            // FIX 2: Replace the last operator with the new one
            expression =
                expression.substring(0, expression.length - 1) + buttonText;
          } else if (lastChar == '.' && buttonText == '.') {
            // Ignore a second decimal point
          } else {
            expression += buttonText;
          }
        }

        // Update the display value
        displayValue = expression;
      }
    });
    debugPrint(
        '$buttonText tapped. Current display: $displayValue | Expression: $expression');
  }

  // (getButtonColor and getTextColor remain the same)
  Color getButtonColor(String text) {
    if (['÷', '×', '-', '+', '='].contains(text)) {
      return Colors.orange;
    } else if (['AC', '+/-', '%'].contains(text)) {
      return Colors.grey.shade400;
    }
    return Colors.grey.shade700;
  }

  Color getTextColor(String text) {
    if (['AC', '+/-', '%'].contains(text)) {
      return Colors.black;
    }
    return Colors.white;
  }

  // --- Start of Widget Build ---
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double buttonPadding = 6.0;
    final double buttonSize = (screenWidth - (8 * buttonPadding)) / 4;
    final double singleButtonWidth = buttonSize + 2 * buttonPadding;
    final double zeroButtonWidth =
        (2 * singleButtonWidth) - (2 * buttonPadding);
    final double buttonHeight = buttonSize;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            // --- 1. Calculator Display Area ---
            Expanded(
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.only(
                  right: 20.0,
                  left: 20.0,
                  bottom: 20.0,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    displayValue,
                    style: const TextStyle(
                      fontSize: 100.0,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
            ),

            // --- 2. Buttons Grid ---
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Column(
                children: buttonLayout.map((row) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: row.map((text) {
                      bool isZero = (text == '0');

                      double currentWidth =
                          isZero ? zeroButtonWidth : buttonSize;
                      double currentHeight = buttonHeight;

                      return CalculatorButton(
                        text: text,
                        width: currentWidth,
                        height: currentHeight,
                        isZero: isZero,
                        buttonColor: getButtonColor(text),
                        textColor: getTextColor(text),
                        onTap: () => _onButtonPressed(text),
                      );
                    }).toList(),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Widget for the Calculator Buttons (Remains the same)
class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    super.key,
    required this.text,
    required this.width,
    required this.height,
    this.isZero = false,
    required this.buttonColor,
    required this.textColor,
    required this.onTap,
  });

  final String text;
  final double width;
  final double height;
  final bool isZero;
  final Color buttonColor;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double buttonRadius = height / 2;

    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: SizedBox(
        width: width,
        height: height,
        child: Material(
          color: buttonColor,
          borderRadius: BorderRadius.circular(buttonRadius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(buttonRadius),
            child: Padding(
              padding: EdgeInsets.only(left: isZero ? buttonRadius / 1.5 : 0),
              child: Align(
                alignment: isZero ? Alignment.centerLeft : Alignment.center,
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
