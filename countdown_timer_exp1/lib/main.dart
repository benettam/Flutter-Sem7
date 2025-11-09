
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const CountdownApp());
}

class CountdownApp extends StatelessWidget {
  const CountdownApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Countdown Timer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const CountdownHome(),
    );
  }
}

class CountdownHome extends StatefulWidget {
  const CountdownHome({super.key});

  @override
  State<CountdownHome> createState() => _CountdownHomeState();
}

class _CountdownHomeState extends State<CountdownHome> {
  Duration _initial = const Duration(minutes: 1); // default duration
  Duration _remaining = const Duration(minutes: 1);
  Timer? _timer;
  bool _isRunning = false;

  // For user input
  final TextEditingController _minutesController = TextEditingController(text: '1');
  final TextEditingController _secondsController = TextEditingController(text: '00');

  @override
  void initState() {
    super.initState();
    _setFromControllers();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  void _setFromControllers() {
    final int minutes = int.tryParse(_minutesController.text) ?? 0;
    final int seconds = int.tryParse(_secondsController.text) ?? 0;
    setState(() {
      _initial = Duration(minutes: minutes, seconds: seconds);
      if (!_isRunning) {
        _remaining = _initial;
      }
    });
  }

  void _start() {
    if (_remaining.inSeconds <= 0) return;
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining.inSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remaining = Duration.zero;
          _isRunning = false;
        });
        _onFinish();
      } else {
        setState(() {
          _remaining = Duration(seconds: _remaining.inSeconds - 1);
        });
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remaining = _initial;
    });
  }

  void _onFinish() async {
    // Timer finished. For production you can add local notifications, sound, or vibration.
    // For now we show a dialog.
    if (!mounted) return;
    showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text("Time's up!"),
    content: Text("The countdown has finished."),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text("OK"),
      ),
    ],
  ),
);

  }

  // Helper to nicely format remaining Duration as mm:ss
  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = d.inHours;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  double get _progress {
    final total = _initial.inSeconds == 0 ? 1 : _initial.inSeconds.toDouble();
    return 1 - (_remaining.inSeconds.toDouble() / total);
  }

  // preset durations
  void _setPreset(Duration d) {
    _minutesController.text = d.inMinutes.toString();
    _secondsController.text = (d.inSeconds.remainder(60)).toString().padLeft(2, '0');
    _setFromControllers();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Countdown Timer'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Display timer
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 180,
                    width: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _progress.clamp(0.0, 1.0),
                          strokeWidth: 12,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _formatDuration(_remaining),
                              style: textTheme.displayMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isRunning ? 'Running' : (_remaining == Duration.zero ? 'Finished' : 'Stopped'),
                              style: textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Input controls
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minutesController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Minutes'),
                            onChanged: (_) => _setFromControllers(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _secondsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Seconds'),
                            onChanged: (_) => _setFromControllers(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            _setFromControllers();
                            // if timer was running, reset to new duration
                            if (_isRunning) {
                              _reset();
                            }
                          },
                          child: const Text('Set'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Presets
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton(onPressed: () => _setPreset(const Duration(seconds: 30)), child: const Text('30s')),
                        ElevatedButton(onPressed: () => _setPreset(const Duration(minutes: 1)), child: const Text('1m')),
                        ElevatedButton(onPressed: () => _setPreset(const Duration(minutes: 5)), child: const Text('5m')),
                        ElevatedButton(onPressed: () => _setPreset(const Duration(minutes: 10)), child: const Text('10m')),
                        ElevatedButton(onPressed: () => _setPreset(const Duration(hours: 1)), child: const Text('1h')),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isRunning ? null : _start,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start'),
                ),

                ElevatedButton.icon(
                  onPressed: _isRunning ? _pause : null,
                  icon: const Icon(Icons.pause),
                  label: const Text('Pause'),
                ),

                ElevatedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Small footer
            Text(
              'Tip: change minutes/seconds and press Set. You can also use presets.',
              style: textTheme.bodySmall,
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/*
How to use:
1. Create a new Flutter project: `flutter create countdown_timer`
2. Replace lib/main.dart with this file.
3. Run `flutter pub get` and then `flutter run`.

Possible enhancements:
- Add local notifications (flutter_local_notifications) when the timer finishes.
- Add custom sounds or vibration on finish.
- Persist last used duration in SharedPreferences.
- Add lap / multiple timers support.
- Improve UI with themes and animations.
*/
