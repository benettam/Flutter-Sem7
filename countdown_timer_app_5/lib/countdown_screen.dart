import 'dart:async';
import 'package:flutter/material.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  late int remainingTime;
  Timer? timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    remainingTime = ModalRoute.of(context)!.settings.arguments as int;

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countdown Running'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Center(
        child: remainingTime > 0
            ? Text(
                '$remainingTime',
                style: const TextStyle(
                    fontSize: 60, fontWeight: FontWeight.bold, color: Colors.purple),
              )
            : const Text(
                '⏰ Time’s Up!',
                style: TextStyle(
                    fontSize: 40, fontWeight: FontWeight.bold, color: Colors.red),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          timer?.cancel();
          Navigator.pop(context);
        },
        label: const Text('Back to Home'),
        icon: const Icon(Icons.home),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
