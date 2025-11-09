import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'timer_model.dart';
import 'dart:async';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: CountdownTimerApp(),
  ));
}

class CountdownTimerApp extends StatefulWidget {
  @override
  _CountdownTimerAppState createState() => _CountdownTimerAppState();
}

class _CountdownTimerAppState extends State<CountdownTimerApp> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  List<TimerModel> timers = [];

  @override
  void initState() {
    super.initState();
    loadTimers();
  }

  void loadTimers() async {
    final data = await DBHelper.instance.getTimers();
    setState(() {
      timers = data;
    });
  }

  void addTimer() async {
    if (nameController.text.isEmpty || durationController.text.isEmpty) return;

    final timer = TimerModel(
      name: nameController.text,
      duration: int.parse(durationController.text),
    );
    await DBHelper.instance.insertTimer(timer);
    nameController.clear();
    durationController.clear();
    loadTimers();
  }

  void deleteTimer(int id) async {
    await DBHelper.instance.deleteTimer(id);
    loadTimers();
  }

  void startCountdown(TimerModel timer) {
    int remaining = timer.duration;
    Timer.periodic(Duration(seconds: 1), (t) {
      if (remaining <= 0) {
        t.cancel();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${timer.name} finished!")),
        );
      } else {
        remaining--;
      }
      print("${timer.name}: $remaining");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Countdown Timer App (SQLite)')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Timer Name'),
            ),
            TextField(
              controller: durationController,
              decoration: InputDecoration(labelText: 'Duration (in seconds)'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            ElevatedButton(onPressed: addTimer, child: Text('Add Timer')),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: timers.length,
                itemBuilder: (context, index) {
                  final timer = timers[index];
                  return Card(
                    child: ListTile(
                      title: Text(timer.name),
                      subtitle: Text('Duration: ${timer.duration}s'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                              icon: Icon(Icons.play_arrow),
                              onPressed: () => startCountdown(timer)),
                          IconButton(
                              icon: Icon(Icons.delete),
                              onPressed: () => deleteTimer(timer.id!)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
