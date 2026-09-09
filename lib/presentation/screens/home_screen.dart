import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Famility'),
      ),
      body: const Center(
        child: Text(
          'Your family tree will appear here.',
        ),
      ),
    );
  }
}