import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator Pro',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xff100b20),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xffa77bff),
        ),
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String expression = '';
  String result = '0';
  bool degree = true;
  bool scientific = true;
  bool finished = false;
  final List<String> history = [];

  String format(double n) {
    if (!n.isFinite) throw const FormatException();
    if (n == 0) return '0';
    return double.parse(n.toStringAsPrecision(12)).toString()
        .replaceFirst(RegExp(r'\.0$'), '');
  }

  double calculate(String s) {
    return MathParser(s, degree).parse();
  }

  void preview() {
    try {
      result = format(calculate(expression));
    } catch (_) {
      result = '...';
    }
  }

  void keyPress(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      if (key == 'AC') {
        expression = '';
        result = '0';
        finished = false;
      } else if (key == '⌫') {
        if (expression.isNotEmpty) {
          expression = expression.substring(0, expression.length - 1);
        }
        finished = false;
        if (expression.isEmpty) {
          result = '0';
        } else {
          preview();
        }
      } else if (key == '=') {
        try {
          final value = format(calculate(expression));
          history.insert(0, '$expression = $value');
          result = value;
          expression = value;
          finished = true;
        } catch (_) {
          result = 'Error';
        }
      } else {
        final operators = ['+', '−', '×', '÷', '^'];
        if (finished && !operators.contains(key)) {
          expression = '';
        }
        finished = false;
        if (['sin', 'cos', 'tan', '√', 'ln', 'log'].contains(key)) {
          expression += '$key(';
        } else if (key == 'x²') {
          expression += '^2';
        } else if (key == 'π') {
          expression += 'π';
        } else {
          expression += key;
        }
        preview();
      }
    });
  }

  void showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff211638),
      builder: (context) => SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('History', style: TextStyle(fontSize: 24)),
            ),
            Expanded(
              child: history.isEmpty
                  ? const Center(child: Text('No history yet'))
                  : ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, i) => ListTile(
                        title: Text(history[i]),
                        onTap: () {
                          final value = history[i].split(' = ').last;
                          setState(() {
                            expression = value;
                            result = value;
                            finished = true;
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

  Widget keyButton(String key) {
    final special = ['AC', '⌫', '÷', '×', '−', '+', '=', '^'].contains(key);
    final color = key == '='
        ? const Color(0xff8050ef)
        : special
            ? const Color(0xff39245d)
            : const Color(0xff251c36);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => keyPress(key),
            child: Center(
              child: Text(key,
                style: TextStyle(
                  fontSize: key.length > 2 ? 17 : 25,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget keyRow(List<String> keys) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: keys.map(keyButton).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.workspace_premium,
                    color: Color(0xffffcf66), size: 32),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Calculator Pro',
                      style: TextStyle(fontSize: 22,
                        fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history),
                    onPressed: showHistory,
                  ),
                ],
              ),
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(expression.isEmpty ? '0' : expression,
                        style: const TextStyle(fontSize: 26,
                          color: Colors.white70)),
                    ),
                    const SizedBox(height: 12),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(result,
                        style: const TextStyle(fontSize: 52,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffc6aaff))),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, size: 20),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: result));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Copied')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => setState(() {
                      degree = !degree;
                      if (expression.isNotEmpty) preview();
                    }),
                    child: Text(degree ? 'DEG' : 'RAD'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => scientific = !scientific),
                    child: Text(scientific ? 'Basic' : 'Scientific'),
                  ),
                ],
              ),
              if (scientific) ...[
                keyRow(['sin', 'cos', 'tan', 'π']),
                keyRow(['√', 'x²', 'ln', 'log']),
                keyRow(['(', ')', '^', '⌫']),
              ],
              keyRow(['AC', '(', ')', '÷']),
              keyRow(['7', '8', '9', '×']),
              keyRow(['4', '5', '6', '−']),
              keyRow(['1', '2', '3', '+']),
              keyRow(['0', '.', '=', '⌫']),
            ],
          ),
        ),
      ),
    );
  }
}

class MathParser {
  final String s;
  final bool degree;
  int pos = 0;

  MathParser(this.s, this.degree);

  String get peek => pos < s.length ? s[pos] : '';

  bool take(String c) {
    if (peek == c) {
      pos++;
      return true;
    }
    return false;
  }

  double parse() {
    final n = sum();
    if (pos != s.length || !n.isFinite) {
      throw const FormatException();
    }
    return n;
  }

  double sum() {
    double n = product();
    while (true) {
      if (take('+')) {
        n += product();
      } else if (take('−') || take('-')) {
        n -= product();
      } else {
        return n;
      }
    }
  }

  double product() {
    double n = unary();
    while (true) {
      if (take('×')) {
        n *= unary();
      } else if (take('÷')) {
        final d = unary();
        if (d == 0) throw const FormatException();
        n /= d;
      } else {
        return n;
      }
    }
  }

  double unary() {
    if (take('−') || take('-')) return -unary();
    if (take('+')) return unary();
    return power();
  }

  double power() {
    final n = atom();
    if (take('^')) return math.pow(n, unary()).toDouble();
    return n;
  }

  double atom() {
    if (take('π')) return math.pi;
    if (take('(')) {
      final n = sum();
      if (!take(')')) throw const FormatException();
      return n;
    }

    for (final f in ['sin', 'cos', 'tan', '√', 'ln', 'log']) {
      if (s.startsWith(f, pos)) {
        pos += f.length;
        if (!take('(')) throw const FormatException();
        final n = sum();
        if (!take(')')) throw const FormatException();
        final angle = degree ? n * math.pi / 180 : n;
        switch (f) {
          case 'sin': return math.sin(angle);
          case 'cos': return math.cos(angle);
          case 'tan':
            if (math.cos(angle).abs() < 1e-14) {
              throw const FormatException();
            }
            return math.tan(angle);
          case '√': return math.sqrt(n);
          case 'ln': return math.log(n);
          case 'log': return math.log(n) / math.ln10;
        }
      }
    }

    final start = pos;
    while (pos < s.length && '0123456789.'.contains(peek)) {
      pos++;
    }
    if (start == pos) throw const FormatException();
    return double.parse(s.substring(start, pos));
  }
}
