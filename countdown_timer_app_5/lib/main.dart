import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(CountdownTimerApp());
}

class CountdownTimerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Countdown Timer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: TimerSetupPage(),
    );
  }
}

class TimerSetupPage extends StatefulWidget {
  @override
  _TimerSetupPageState createState() => _TimerSetupPageState();
}

class _TimerSetupPageState extends State<TimerSetupPage> {
  final _purposeController = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  int hours = 0, minutes = 0, seconds = 0;

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => selectedTime = picked);
  }

  void _startTimer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CountdownPage(
          purpose: _purposeController.text,
          duration: Duration(
            hours: hours,
            minutes: minutes,
            seconds: seconds,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Set Countdown Timer')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _purposeController,
                decoration: InputDecoration(
                  labelText: 'Purpose',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _selectDate(context),
                      child: Text(selectedDate == null
                          ? 'Select Date'
                          : '${selectedDate!.toLocal()}'.split(' ')[0]),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _selectTime(context),
                      child: Text(selectedTime == null
                          ? 'Select Time'
                          : selectedTime!.format(context)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text('Set Duration (Hr : Min : Sec)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _numberInput('Hr', (v) => hours = int.tryParse(v) ?? 0),
                  _numberInput('Min', (v) => minutes = int.tryParse(v) ?? 0),
                  _numberInput('Sec', (v) => seconds = int.tryParse(v) ?? 0),
                ],
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: _startTimer,
                child: Text('Start Timer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numberInput(String label, Function(String) onChanged) {
    return SizedBox(
      width: 80,
      child: TextField(
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
        onChanged: onChanged,
      ),
    );
  }
}

class CountdownPage extends StatefulWidget {
  final String purpose;
  final Duration duration;

  CountdownPage({required this.purpose, required this.duration});

  @override
  _CountdownPageState createState() => _CountdownPageState();
}

class _CountdownPageState extends State<CountdownPage> {
  late Duration remainingTime;
  Timer? timer;
  bool isRunning = false;

  @override
  void initState() {
    super.initState();
    remainingTime = widget.duration;
  }

  void startTimer() {
    if (timer != null && timer!.isActive) return;
    setState(() => isRunning = true);
    timer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() {
        if (remainingTime.inSeconds > 0) {
          remainingTime -= Duration(seconds: 1);
        } else {
          timer?.cancel();
          isRunning = false;
        }
      });
    });
  }

  void pauseTimer() {
    timer?.cancel();
    setState(() => isRunning = false);
  }

  void restartTimer() {
    timer?.cancel();
    setState(() {
      remainingTime = widget.duration;
      isRunning = false;
    });
  }

  String formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Countdown for ${widget.purpose}')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Time Remaining', style: TextStyle(fontSize: 20)),
            SizedBox(height: 10),
            Text(formatTime(remainingTime),
                style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(onPressed: startTimer, child: Text('Start')),
                SizedBox(width: 10),
                ElevatedButton(onPressed: pauseTimer, child: Text('Pause')),
                SizedBox(width: 10),
                ElevatedButton(onPressed: restartTimer, child: Text('Restart')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
