import 'package:flutter/material.dart';

class MyAvatar extends StatelessWidget {
  const MyAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 52,
          backgroundColor: Colors.white,
          child: const CircleAvatar(
            radius: 48,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
          ),
        ),
        const SizedBox(height: 24),
        const CircleAvatar(
          radius: 48,
          backgroundColor: Colors.blue,
          child: Text(
            'A',
            style: TextStyle(fontSize: 32, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
