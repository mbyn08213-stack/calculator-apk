import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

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
  String expression = '';
  String operation = '';
  double? previous;
  bool fresh = false;
  bool scientific = false;
  bool radians = false;
  final List<String> history = [];

  double? get number => double.tryParse(display);

  String format(double n) {
    if (!n.isFinite) return 'Error';
    if (n == 0) return '0';
    return double.parse(n.toStringAsPrecision(12))
        .toString().replaceFirst(RegExp(r'\.0$'), '');
  }

  void calculate() {
    if (previous == null || operation.isEmpty) return;
    final a = previous!;
    final b = number ?? 0;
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

    final answer = format(result);
    expression = '$expression $display'.trim();

    if (answer != 'Error') {
      history.insert(0, '$expression = $answer');
      if (history.length > 100) history.removeLast();
    }

    display = answer;
    previous = null;
    operation = '';
    fresh = true;
  }

  void scientificTap(String key) {
    final n = number;
    if (n == null) return;

    final angle = radians ? n : n * math.pi / 180;
    double result = n;

    switch (key) {
      case 'sin':
        result = math.sin(angle);
        break;
      case 'cos':
        result = math.cos(angle);
        break;
      case 'tan':
        result = math.tan(angle);
        break;
      case '√':
        result = math.sqrt(n);
        break;
      case 'x²':
        result = n * n;
        break;
      case 'π':
        result = math.pi;
        break;
      case 'ln':
        result = math.log(n);
        break;
      case 'log':
        result = math.log(n) / math.ln10;
        break;
      case '1/x':
        result = 1 / n;
        break;
    }

    final old = display;
    display = format(result);

    if (operation.isEmpty) {
      expression = key == 'π' ? 'π' : '$key($old)';
      if (display != 'Error') {
        history.insert(0, '$expression = $display');
      }
    }
    fresh = true;
  }

  void tap(String key) {
    setState(() {
      if (key == 'AC') {
        display = '0';
        expression = '';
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
        if (number != null) display = format(-number!);
      } else if (key == '%') {
        if (number != null) display = format(number! / 100);
      } else if (key == '=') {
        calculate();
      } else if (['+', '−', '×', '÷'].contains(key)) {
        if (number == null) return;
        if (previous != null && !fresh) calculate();
        if (number == null) return;
        previous = number;
        operation = key;
        expression = '${format(previous!)} $key';
        fresh = true;
      } else if (['sin', 'cos', 'tan', '√', 'π',
          'x²', 'ln', 'log', '1/x'].contains(key)) {
        scientificTap(key);
      } else {
        if (fresh || display == 'Error') {
          display = '0';
          if (operation.isEmpty) expression = '';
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

  void copyResult() {
    Clipboard.setData(ClipboardData(text: display));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Result copied')),
    );
  }

  void showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF211A32),
      builder: (context) => SafeArea(
        child: Column(
          children: [
            const ListTile(
              title: Text('History',
                style: TextStyle(color: Colors.white,
                  fontSize: 22)),
            ),
            if (history.isEmpty)
              const Text('No calculations yet',
                style: TextStyle(color: Colors.white70)),
            Expanded(
              child: ListView.builder(
                itemCount: history.length,
                itemBuilder: (context, i) => ListTile(
                  title: Text(history[i],
                    style: const TextStyle(color: Colors.white)),
                  onTap: () {
                    setState(() {
                      display = history[i].split(' = ').last;
                      expression = '';
                      previous = null;
                      operation = '';
                      fresh = true;
                    });
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() => history.clear());
                Navigator.pop(context);
              },
              child: const Text('Clear history'),
            ),
          ],
        ),
      ),
    );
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
        padding: const EdgeInsets.all(4),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => tap(key),
            child: Center(
              child: Text(key,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: scientific ? 23 : 28,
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
              Row(
                children: [
                  IconButton(
                    onPressed: showHistory,
                    icon: const Icon(Icons.history,
                      color: Color(0xFFBDA8FF)),
                  ),
                  const Expanded(
                    child: Text('Calculator',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFBDA8FF),
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    onPressed: copyResult,
                    icon: const Icon(Icons.copy,
                      color: Color(0xFFBDA8FF)),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => setState(
                  () => scientific = !scientific),
                child: Text(scientific
                  ? 'Basic mode'
                  : 'Scientific mode'),
              ),
              Expanded(
                flex: 3,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(expression,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white54, fontSize: 22)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(display,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 64)),
                      ),
                    ],
                  ),
                ),
              ),
              if (scientific) ...[
                TextButton(
                  onPressed: () => setState(
                    () => radians = !radians),
                  child: Text(radians ? 'RAD' : 'DEG'),
                ),
                SizedBox(
                  height: 56,
                  child: Row(children:
                    ['sin', 'cos', 'tan', '√']
                      .map(button).toList()),
                ),
                SizedBox(
                  height: 56,
                  child: Row(children:
                    ['π', 'x²', 'ln', 'log']
                      .map(button).toList()),
                ),
              ],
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
