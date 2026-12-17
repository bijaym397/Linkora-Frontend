import 'package:flutter/material.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: const Text(
            'Messaging is temporarily unavailable while this app uses server-side accounts.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
