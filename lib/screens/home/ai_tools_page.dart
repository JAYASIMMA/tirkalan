import 'package:flutter/material.dart';

class AIToolsPage extends StatelessWidget {
  const AIToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI கருவிகள்")),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, size: 80, color: Colors.teal),
              SizedBox(height: 20),
              Text(
                "இங்கு AI கருவிகள் (Image ➝ Word/PPT) இணைக்கப்படும்",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              )
            ],
          ),
        ),
      ),
    );
  }
}
