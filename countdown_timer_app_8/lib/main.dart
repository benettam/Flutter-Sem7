import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const TimerSearchApp());
}

class TimerSearchApp extends StatelessWidget {
  const TimerSearchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Countdown Timer Search - Firestore',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const TimerSearchScreen(),
    );
  }
}

class TimerSearchScreen extends StatefulWidget {
  const TimerSearchScreen({super.key});

  @override
  State<TimerSearchScreen> createState() => _TimerSearchScreenState();
}

class _TimerSearchScreenState extends State<TimerSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  Map<String, dynamic>? _result;
  String _message = "";

  Future<void> _searchTimer() async {
    final searchLabel = _searchController.text.trim();
    if (searchLabel.isEmpty) {
      setState(() {
        _message = "Please enter a timer name";
        _result = null;
      });
      return;
    }

    final query = await FirebaseFirestore.instance
        .collection('timers')
        .where('label', isEqualTo: searchLabel)
        .get();

    if (query.docs.isEmpty) {
      setState(() {
        _result = null;
        _message = "Timer not found";
      });
    } else {
      setState(() {
        _result = query.docs.first.data();
        _message = "";
      });
    }
  }

  String _formatTime(int sec) {
    final d = Duration(seconds: sec);
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hh = d.inHours.toString().padLeft(2, '0');
    return hh != '00' ? '$hh:$mm:$ss' : '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Timer in Firestore')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Enter Timer Label',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _searchTimer,
              child: const Text('Search'),
            ),
            const SizedBox(height: 20),
            if (_message.isNotEmpty)
              Text(
                _message,
                style: TextStyle(
                  color: _message == "Timer not found" ? Colors.red : Colors.black,
                  fontSize: 16,
                ),
              ),
            if (_result != null)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Label: ${_result!['label']}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text("Duration: ${_formatTime(_result!['duration'])}"),
                      Text("Remaining: ${_formatTime(_result!['remaining'])}"),
                      Text("Running: ${_result!['isRunning'] ? 'Yes' : 'No'}"),
                      if (_result!['remaining'] == 0)
                        const Text(
                          "Timer Finished!",
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
