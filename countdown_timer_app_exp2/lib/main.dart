import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class TimerData {
  String title;
  TimerData({required this.title});
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<TimerData> timers = [
    TimerData(title: "Timer 1"),
    TimerData(title: "Timer 2"),
    TimerData(title: "Timer 3"),
  ];

  int timerCount = 3;

  void _addTimer() {
    setState(() {
      timerCount++;
      timers.add(TimerData(title: "Timer $timerCount"));
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Custom Countdown List",
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Custom Countdown Timers',
            style: TextStyle(letterSpacing: 2),
          ),
          actions: [
            IconButton(
              onPressed: _addTimer,
              icon: const Icon(Icons.add),
              tooltip: "Add Timer",
              color: Colors.white, // make sure it's visible
            ),
          ],
        ),
        body: ListView.builder(
          itemCount: timers.length,
          itemBuilder: (context, index) {
            return CountdownListItem(title: timers[index].title);
          },
        ),
      ),
    );
  }
}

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
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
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
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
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
            Text("Remaining: ${_formatTime(remainingSeconds)}",
                style: const TextStyle(fontSize: 16)),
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
