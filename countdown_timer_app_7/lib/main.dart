import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// ----------------------- MAIN -----------------------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const TimerFirestoreApp());
}

// ------------------- ROOT WIDGET ---------------------
class TimerFirestoreApp extends StatelessWidget {
  const TimerFirestoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Countdown Timer – Firestore',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const TimersHomePage(),
    );
  }
}

// --------------------- HOME PAGE ---------------------
class TimersHomePage extends StatefulWidget {
  const TimersHomePage({super.key});
  @override
  State<TimersHomePage> createState() => _TimersHomePageState();
}

class _TimersHomePageState extends State<TimersHomePage> {
  final TextEditingController _labelCtrl = TextEditingController();
  final TextEditingController _minutesCtrl = TextEditingController();
  final TextEditingController _secondsCtrl = TextEditingController();

  final Map<String, Timer> _localTimers = {}; // local tickers
  CollectionReference get _timers =>
      FirebaseFirestore.instance.collection('timers');

  @override
  void dispose() {
    _labelCtrl.dispose();
    _minutesCtrl.dispose();
    _secondsCtrl.dispose();
    for (final t in _localTimers.values) {
      t.cancel();
    }
    super.dispose();
  }

  // ------------------ CREATE TIMER -------------------
  Future<void> _createTimer() async {
    final label = _labelCtrl.text.trim();
    final min = int.tryParse(_minutesCtrl.text) ?? 0;
    final sec = int.tryParse(_secondsCtrl.text) ?? 0;
    final total = min * 60 + sec;
    if (total <= 0) return;

    await _timers.add({
      'label': label.isEmpty ? 'Timer ${DateTime.now().millisecondsSinceEpoch}' : label,
      'duration': total,
      'remaining': total,
      'isRunning': false,
      'lastUpdated': FieldValue.serverTimestamp(),
    });

    _labelCtrl.clear();
    _minutesCtrl.clear();
    _secondsCtrl.clear();
  }

  // ------------------ START TIMER --------------------
  void _startTimer(String id, int remaining) {
    if (_localTimers.containsKey(id)) return;
    _timers.doc(id).update({'isRunning': true});

    _localTimers[id] = Timer.periodic(const Duration(seconds: 1), (t) async {
      final doc = await _timers.doc(id).get();
      if (!doc.exists) {
        t.cancel();
        _localTimers.remove(id);
        return;
      }
      final data = doc.data() as Map<String, dynamic>;
      final rem = data['remaining'] as int;
      if (rem <= 1) {
        await _timers.doc(id).update({'remaining': 0, 'isRunning': false});
        t.cancel();
        _localTimers.remove(id);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('${data['label']} finished!')));
        }
      } else {
        await _timers.doc(id).update({'remaining': rem - 1});
      }
    });
  }

  // ------------------- PAUSE TIMER -------------------
  void _pauseTimer(String id) {
    _localTimers[id]?.cancel();
    _localTimers.remove(id);
    _timers.doc(id).update({'isRunning': false});
  }

  // ------------------- RESET TIMER -------------------
  void _resetTimer(String id, int duration) {
    _localTimers[id]?.cancel();
    _localTimers.remove(id);
    _timers.doc(id).update({'remaining': duration, 'isRunning': false});
  }

  // ------------------- FORMAT TIME -------------------
  String _fmt(int sec) {
    final d = Duration(seconds: sec);
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hh = d.inHours.toString().padLeft(2, '0');
    return hh != '00' ? '$hh:$mm:$ss' : '$mm:$ss';
  }

  // ---------------------- UI -------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Countdown Timer (Firestore)')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // ---------- INPUT FORM ----------
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _labelCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Label', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _minutesCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Min', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _secondsCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Sec', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _createTimer, child: const Text('Add')),
              ],
            ),
            const SizedBox(height: 12),

            // ---------- FIRESTORE STREAM ----------
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _timers.orderBy('lastUpdated', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('No timers yet. Add above.'));
                  }
                  return ListView(
                    children: docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final label = data['label'] ?? 'Timer';
                      final duration = (data['duration'] ?? 0) as int;
                      final remaining = (data['remaining'] ?? 0) as int;
                      final running = (data['isRunning'] ?? false) as bool;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          title: Text(label),
                          subtitle: Text('Remaining: ${_fmt(remaining)}'),
                          trailing: Wrap(
                            spacing: 4,
                            children: [
                              IconButton(
                                icon: Icon(running ? Icons.pause : Icons.play_arrow,
                                    color: running ? Colors.orange : Colors.green),
                                onPressed: () => running
                                    ? _pauseTimer(doc.id)
                                    : _startTimer(doc.id, remaining),
                              ),
                              IconButton(
                                icon: const Icon(Icons.restore, color: Colors.blue),
                                onPressed: () => _resetTimer(doc.id, duration),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _timers.doc(doc.id).delete(),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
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
