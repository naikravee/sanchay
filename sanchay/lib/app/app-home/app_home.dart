
import 'package:flutter/material.dart';

class AppHome extends StatelessWidget {
  const AppHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sanchay'),
      ),
      body: const Center(
        child: Text('Your money, in one place.'),
      ),
    );
  }
}
