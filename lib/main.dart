import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const CalcGameApp());

class CalcGameApp extends StatelessWidget {
  const CalcGameApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لعبة الآلة الحاسبة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لعبة الآلة الحاسبة'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.calculate), text: 'الحاسبة'),
              Tab(icon: Icon(Icons.sports_esports), text: 'اللعبة'),
            ],
          ),
        ),
        body: const TabBarView(children: [CalculatorPage(), GamePage()]),
      ),
    );
  }
}

// ---------- Calculator ----------
class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});
  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _expr = '';
  String _result = '';

  void _press(String k) {
    setState(() {
      if (k == 'C') {
        _expr = '';
        _result = '';
      } else if (k == '⌫') {
        if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
      } else if (k == '=') {
        try {
          final v = _eval(_expr);
          _result = _fmt(v);
        } catch (_) {
          _result = 'خطأ';
        }
      } else {
        _expr += k;
      }
    });
  }

  double _eval(String s) {
    s = s.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
    final tokens = <dynamic>[];
    final numBuf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final c = s[i];
      if ('0123456789.'.contains(c)) {
        numBuf.write(c);
      } else {
        if (numBuf.isNotEmpty) {
          tokens.add(double.parse(numBuf.toString()));
          numBuf.clear();
        }
        if ('+-*/%'.contains(c)) tokens.add(c);
      }
    }
    if (numBuf.isNotEmpty) tokens.add(double.parse(numBuf.toString()));
    if (tokens.isEmpty) throw const FormatException('empty');
    // handle leading minus
    if (tokens.first == '-') {
      tokens.removeAt(0);
      if (tokens.isNotEmpty && tokens.first is double) {
        tokens[0] = -(tokens.first as double);
      }
    }
    // precedence: * / % first
    final pass1 = <dynamic>[];
    var i = 0;
    while (i < tokens.length) {
      final t = tokens[i];
      if ((t == '*' || t == '/' || t == '%') && pass1.isNotEmpty && i + 1 < tokens.length) {
        final a = pass1.removeLast() as double;
        final b = tokens[i + 1] as double;
        pass1.add(t == '*' ? a * b : (t == '/' ? a / b : a % b));
        i += 2;
      } else {
        pass1.add(t);
        i++;
      }
    }
    var acc = pass1.first as double;
    i = 1;
    while (i + 1 < pass1.length + 1 && i < pass1.length) {
      final op = pass1[i];
      final b = pass1[i + 1] as double;
      acc = op == '+' ? acc + b : acc - b;
      i += 2;
    }
    return acc;
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final keys = [
      'C', '⌫', '%', '÷',
      '7', '8', '9', '×',
      '4', '5', '6', '−',
      '1', '2', '3', '+',
      '0', '.', '=',
    ];
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_expr.isEmpty ? '0' : _expr,
                  style: const TextStyle(fontSize: 36), textDirection: TextDirection.ltr),
              const SizedBox(height: 8),
              Text(_result, style: TextStyle(fontSize: 28, color: Theme.of(context).colorScheme.primary),
                  textDirection: TextDirection.ltr),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: keys.length,
            itemBuilder: (context, idx) {
              final k = keys[idx];
              final isOp = '÷×−+%='.contains(k);
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOp ? Theme.of(context).colorScheme.primaryContainer : null,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => _press(k),
                child: Text(k, style: const TextStyle(fontSize: 24)),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------- Math game ----------
class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final _rand = Random();
  int _a = 0, _b = 0, _answer = 0, _score = 0, _best = 0, _streak = 0;
  String _op = '+';
  String _input = '';
  String _feedback = 'اضغط ابدأ واجمع أكبر عدد من النقاط!';

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final ops = ['+', '−', '×', '÷'];
    _op = ops[_rand.nextInt(ops.length)];
    if (_op == '+') {
      _a = _rand.nextInt(90) + 10; _b = _rand.nextInt(90) + 10; _answer = _a + _b;
    } else if (_op == '−') {
      _a = _rand.nextInt(90) + 20; _b = _rand.nextInt(_a - 1) + 1; _answer = _a - _b;
    } else if (_op == '×') {
      _a = _rand.nextInt(11) + 2; _b = _rand.nextInt(11) + 2; _answer = _a * _b;
    } else {
      _b = _rand.nextInt(11) + 2; _answer = _rand.nextInt(11) + 2; _a = _b * _answer;
    }
    _input = '';
  }

  void _check() {
    if (_input.isEmpty) return;
    setState(() {
      if (int.tryParse(_input) == _answer) {
        _score += 10 + (_streak >= 3 ? 5 : 0);
        _streak++;
        _feedback = 'صح! أحسنت 🎉';
        if (_score > _best) _best = _score;
        _next();
      } else {
        _streak = 0;
        _feedback = 'غلط، الجواب الصح: $_answer — حاول مرة ثانية';
        _next();
      }
    });
  }

  void _reset() {
    setState(() {
      _score = 0; _streak = 0;
      _feedback = 'بدأنا من جديد، بالتوفيق!';
      _next();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('النقاط: $_score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('الأفضل: $_best', style: const TextStyle(fontSize: 16)),
              Text('سلسلة: $_streak🔥', style: const TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 30),
          Text('$_a $_op $_b = ؟',
              style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
              textDirection: TextDirection.ltr),
          const SizedBox(height: 16),
          Text(_input.isEmpty ? '؟' : _input,
              style: TextStyle(fontSize: 36, color: Theme.of(context).colorScheme.primary),
              textDirection: TextDirection.ltr),
          const SizedBox(height: 10),
          Text(_feedback, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.6,
              children: [
                for (final d in ['1','2','3','4','5','6','7','8','9','⌫','0','✓'])
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    onPressed: () {
                      setState(() {
                        if (d == '⌫') {
                          if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
                        } else if (d == '✓') {
                          _check();
                        } else {
                          _input += d;
                        }
                      });
                    },
                    child: Text(d, style: const TextStyle(fontSize: 22)),
                  ),
              ],
            ),
          ),
          TextButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: const Text('تصفير النقاط')),
        ],
      ),
    );
  }
}
