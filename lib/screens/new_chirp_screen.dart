// lib/screens/new_chirp_screen.dart
import 'package:flutter/material.dart';

class NewChirpScreen extends StatefulWidget {
  const NewChirpScreen({super.key});

  @override
  State<NewChirpScreen> createState() => _NewChirpScreenState();
}

class _NewChirpScreenState extends State<NewChirpScreen> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submitChirp() {
    // We will add Firebase logic here later
    final enteredText = _textController.text;

    if (enteredText.trim().isEmpty) {
      return; // Don't submit empty chirps
    }

    // For now, just pop the screen
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Chirp'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: _submitChirp,
              child: const Text('Chirp'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _textController,
          autofocus: true,
          maxLength: 280,
          maxLines: null, // Allows the text field to expand
          decoration: const InputDecoration(
            hintText: "What's happening?",
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
