import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

// Timer Data Model
class TimerData {
  String title;
  TimerData({required this.title});
}

// Main App
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Countdown Timer & Budget App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

// Home Screen with navigation
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Countdown Timer App 4"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text("Go to Countdown Timer"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TimerScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Go to Budget Calculator"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BudgetCalculatorScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////
// Countdown Timer Page
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  List<TimerData> timers = [
    TimerData(title: "Timer 1"),
    TimerData(title: "Timer 2"),
  ];
  int timerCount = 2;

  void _addTimer() {
    setState(() {
      timerCount++;
      timers.add(TimerData(title: "Timer $timerCount"));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Countdown Timers"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addTimer,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: timers.length,
        itemBuilder: (context, index) {
          final timerItem = timers[index];
          return CountdownListItem(title: timerItem.title);
        },
      ),
    );
  }
}

// Countdown List Item Widget
class CountdownListItem extends StatefulWidget {
  final String title;
  const CountdownListItem({super.key, required this.title});

  @override
  State<CountdownListItem> createState() => _CountdownListItemState();
}

class _CountdownListItemState extends State<CountdownListItem> {
  int remainingSeconds = 0;
  int originalSeconds = 0;
  Timer? _timer;

  final TextEditingController _hoursController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();
  final TextEditingController _secondsController = TextEditingController();

  void _startTimer() {
    final hours = int.tryParse(_hoursController.text) ?? 0;
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    final seconds = int.tryParse(_secondsController.text) ?? 0;

    final totalSeconds = hours * 3600 + minutes * 60 + seconds;
    if (totalSeconds <= 0) return;

    setState(() {
      remainingSeconds = totalSeconds;
      originalSeconds = totalSeconds;
    });

    // Popup showing time set
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            "${widget.title} set for ${hours.toString().padLeft(2,'0')}:${minutes.toString().padLeft(2,'0')}:${seconds.toString().padLeft(2,'0')}"),
        duration: const Duration(seconds: 2),
      ),
    );

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      } else {
        timer.cancel();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${widget.title} finished!")),
        );
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      remainingSeconds = 0;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      remainingSeconds = originalSeconds;
    });
  }

  String _formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return "${h.toString().padLeft(2,'0')}:${m.toString().padLeft(2,'0')}:${s.toString().padLeft(2,'0')}";
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hoursController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: "HH"),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: TextField(
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: "MM"),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: TextField(
                    controller: _secondsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: "SS"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text("Remaining: ${_formatTime(remainingSeconds)}", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton(onPressed: _startTimer, child: const Text("Start")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _stopTimer, child: const Text("Stop")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _resetTimer, child: const Text("Reset")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////
// Budget Calculator Page (Even RegNo Question)
class BudgetCalculatorScreen extends StatefulWidget {
  const BudgetCalculatorScreen({super.key});

  @override
  State<BudgetCalculatorScreen> createState() => _BudgetCalculatorScreenState();
}

class _BudgetCalculatorScreenState extends State<BudgetCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _rentController = TextEditingController();
  final TextEditingController _foodController = TextEditingController();
  final TextEditingController _transportController = TextEditingController();
  final TextEditingController _otherController = TextEditingController();

  String _balanceResult = "";

  void _calculateBalance() {
    if (_formKey.currentState!.validate()) {
      final income = double.parse(_incomeController.text);
      final rent = double.parse(_rentController.text);
      final food = double.parse(_foodController.text);
      final transport = double.parse(_transportController.text);
      final other = double.parse(_otherController.text);

      final balance = income - (rent + food + transport + other);

      setState(() {
        if (balance < 0) {
          _balanceResult = "Balance = $balance → You are overspending!";
        } else {
          _balanceResult = "Balance = $balance → You are within budget!";
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Budget Calculator")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _incomeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Monthly Income", border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "This field cannot be empty";
                    if (double.tryParse(value) == null) return "Enter a valid number";
                    if (double.parse(value) <= 0) return "Income must be positive";
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _rentController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Rent/EMI", border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "This field cannot be empty";
                    if (double.tryParse(value) == null) return "Enter a valid number";
                    if (double.parse(value) < 0) return "Value must be positive";
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _foodController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Food Expenses", border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "This field cannot be empty";
                    if (double.tryParse(value) == null) return "Enter a valid number";
                    if (double.parse(value) < 0) return "Value must be positive";
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _transportController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Transport Expenses", border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "This field cannot be empty";
                    if (double.tryParse(value) == null) return "Enter a valid number";
                    if (double.parse(value) < 0) return "Value must be positive";
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _otherController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Other Expenses", border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "This field cannot be empty";
                    if (double.tryParse(value) == null) return "Enter a valid number";
                    if (double.parse(value) < 0) return "Value must be positive";
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: _calculateBalance, child: const Text("Calculate Balance")),
                const SizedBox(height: 20),
                Text(
                  _balanceResult,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _balanceResult.contains("overspending") ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
