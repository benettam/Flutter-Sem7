import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

// Timer data model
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

  // Add new timer (renumber all to maintain sequence)
  void _addTimer() {
    setState(() {
      timers.add(TimerData(title: "Timer ${timers.length + 1}"));
      _renumberTimers();
    });
  }

  // Delete a timer (renumber all to maintain sequence)
  void _deleteTimer(int index) {
    setState(() {
      timers.removeAt(index);
      _renumberTimers();
    });
  }

  // Renumber all timers to keep sequence
  void _renumberTimers() {
    for (int i = 0; i < timers.length; i++) {
      timers[i].title = "Timer ${i + 1}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Countdown Timer App 3",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Dynamic Countdown Timers",
            style: TextStyle(letterSpacing: 2),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: "Add Timer",
              color: Colors.white,
              onPressed: _addTimer,
            ),
          ],
        ),
        body: ListView.builder(
          itemCount: timers.length,
          itemBuilder: (context, index) {
            final timerItem = timers[index];
            return CountdownListItem(
              title: timerItem.title,
              onDelete: () => _deleteTimer(index),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _addTimer,
          child: const Icon(Icons.add),
          tooltip: "Add Timer",
        ),
      ),
    );
  }
}

// Countdown Timer List Item
class CountdownListItem extends StatefulWidget {
  final String title;
  final VoidCallback onDelete;

  const CountdownListItem({
    super.key,
    required this.title,
    required this.onDelete,
  });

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: widget.onDelete,
                ),
              ],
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
                ElevatedButton(
                    onPressed: _startTimer, child: const Text("Start")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: _stopTimer, child: const Text("Stop")),
                const SizedBox(width: 10),
                ElevatedButton(
                    onPressed: _resetTimer, child: const Text("Reset")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
