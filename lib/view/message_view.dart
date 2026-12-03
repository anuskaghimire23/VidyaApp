import 'package:flutter/material.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class MessageView extends StatelessWidget {
  const MessageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: const Center(
        child: Text('Welcome to the Messages!'),
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 1),
    );
  }
}