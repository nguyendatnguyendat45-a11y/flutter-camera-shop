import 'package:flutter/material.dart';

class MyCounter extends StatefulWidget {
  const MyCounter({super.key});

  @override
  State<MyCounter> createState() => _MyCounterState();
}

class _MyCounterState extends State<MyCounter> {
  int counter = 0;

  void giam() {
    if (counter > 0) {
      setState(() {
        counter--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Counter'),
        actions: [
          // Yêu cầu 3: nút Đặt lại trên AppBar
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Đặt lại',
            onPressed: () {
              setState(() {
                counter = 0;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Center(
            // Yêu cầu 4: chẵn xanh lá, lẻ cam
            child: Text(
              'bộ đếm hiện tại là: $counter',
              style: TextStyle(
                fontSize: 24,
                color: counter % 2 == 0 ? Colors.green : Colors.orange,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Yêu cầu 1 + 2: nút Giảm, mờ đi khi counter = 0
              ElevatedButton(
                onPressed: counter > 0 ? giam : null,
                child: const Text('Giảm'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    counter++;
                  });
                },
                child: const Text('Tăng'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
