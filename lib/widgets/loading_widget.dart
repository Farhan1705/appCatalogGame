import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF4FC3F7), strokeWidth: 2),
          SizedBox(height: 16),
          Text('Loading...', style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}