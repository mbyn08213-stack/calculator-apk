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
    if (n == n.truncateToDouble() && n.abs() < 1e15) {
      return n.toInt().toString();
    }
    return double.parse(n.toStringAsPrecision(12)).toString();
  }

  void calculate() {
    if (previous == null || operation.isEmpty) return;
    final b = double.tryParse(display) ?? 0;
    final a = previous!;
    double result = 0;
    switch (operation) {
      case '+': result = a + b; break;
      case '−': result = a - b; break;
      case '×': result = a * b; break;
      case '÷': result = b == 0 ? double.nan : a / b; break;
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
      } else if (key == '±') {
        display = format(-(double.tryParse(display) ?? 0));
      } else if (key == '%') {
        display = format((double.tryParse(display) ?? 0) / 100);
      } else if (key == '=') {
        calculate();
      } else if (['+', '−', '×', '÷'].contains(key)) {
        if (previous != null && !fresh) calculate();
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
        } else {
          display = display == '0' ? key : display + key;
        }
      }
    });
  }

  Widget button(String key) {
    final isOperator = ['+', '−', '×', '÷', '='].contains(key);
    final isControl = ['AC', '±', '%'].contains(key);
    final color = isOperator
        ? const Color(0xFFFA9B32)
        : isControl
            ? const Color(0xFF66666B)
            : const Color(0xFF303036);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () => tap(key),
            child: Center(
              child: Text(key, style: const TextStyle(
                color: Colors.white, fontSize: 28,
                fontWeight: FontWeight.w500,
              )),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['AC', '±', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['0', '.', '='],
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF151519),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text('Calculator', style: TextStyle(
                color: Colors.white54, fontSize: 18)),
              Expanded(
                flex: 3,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('$previous $operation'.replaceAll('null', ''),
                        style: const TextStyle(color: Colors.white54, fontSize: 22)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(display, style: const TextStyle(
                          color: Colors.white, fontSize: 64)),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: Column(
                  children: rows.map((row) => Expanded(
                    child: Row(children: row.map(button).toList()),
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
