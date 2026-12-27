import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String display = '0';
  String operation = '';
  double? previous;
  bool fresh = false;

  String format(double n) {
    if (!n.isFinite) return 'Error';
    return double.parse(n.toStringAsPrecision(12))
        .toString()
        .replaceFirst(RegExp(r'\.0$'), '');
  }

  void calculate() {
    if (previous == null || operation.isEmpty) return;

    final a = previous!;
    final b = double.tryParse(display) ?? 0;
    double result = 0;

    switch (operation) {
      case '+':
        result = a + b;
        break;
      case '−':
        result = a - b;
        break;
      case '×':
        result = a * b;
        break;
      case '÷':
        result = b == 0 ? double.nan : a / b;
        break;
    }

    display = format(result);
    previous = null;
    operation = '';
    fresh = true;
  }

  void tap(String key) {
    setState(() {
      if (key == 'AC') {
        display = '0';
        previous = null;
        operation = '';
        fresh = false;
      } else if (key == '⌫') {
        if (display == 'Error' || fresh ||
            display.length <= 1) {
          display = '0';
        } else {
          display = display.substring(0, display.length - 1);
          if (display == '-') display = '0';
        }
        fresh = false;
      } else if (key == '±') {
        if (display != 'Error') {
          display = format(-(double.tryParse(display) ?? 0));
        }
      } else if (key == '%') {
        if (display != 'Error') {
          display = format((double.tryParse(display) ?? 0) / 100);
        }
      } else if (key == '=') {
        calculate();
      } else if (['+', '−', '×', '÷'].contains(key)) {
        if (display == 'Error') return;
        if (previous != null && !fresh) calculate();
        if (display == 'Error') return;
        previous = double.tryParse(display) ?? 0;
        operation = key;
        fresh = true;
      } else {
        if (fresh || display == 'Error') {
          display = '0';
          fresh = false;
        }
        if (key == '.') {
          if (!display.contains('.')) display += '.';
        } else if (display.length < 15) {
          display = display == '0' ? key : display + key;
        }
      }
    });
  }

  Widget button(String key) {
    final operator = ['+', '−', '×', '÷', '='].contains(key);
    final control = ['AC', '±', '%', '⌫'].contains(key);

    final color = operator
        ? const Color(0xFF7545F5)
        : control
            ? const Color(0xFF42375F)
            : const Color(0xFF262331);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => tap(key),
            child: Center(
              child: Text(
                key,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['AC', '⌫', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['±', '0', '.', '='],
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF14111D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Text(
                'Calculator',
                style: TextStyle(
                  color: Color(0xFFBDA8FF),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                flex: 3,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        previous == null
                            ? ''
                            : '$previous $operation',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 22,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          display,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 64,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: Column(
                  children: rows.map((row) => Expanded(
                    child: Row(
                      children: row.map(button).toList(),
                    ),
                  )).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
