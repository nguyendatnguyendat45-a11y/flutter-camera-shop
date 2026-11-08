import 'package:flutter/material.dart';

class MyStudent extends StatelessWidget {
  const MyStudent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Thông tin sinh viên")),
      body: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ), // RoundedRectangleBorder
        child: Column(
          children: [
            ListTile(
              title: Text("Nguyễn Đạt"),
              subtitle: Text("Lớp: 20T1020083"),
              trailing: IconButton(
                onPressed: () {
                  SnackBar snackBar = SnackBar(
                    content: Text("Bạn vừa gọi cho bạn của bạn"),
                    duration: Duration(seconds: 5),
                  ); // SnackBar
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  print("Dang goi cho ban cua ban");
                },
                icon: Icon(Icons.phone),
              ), // IconButton
              leading: CircleAvatar(child: Text("A")),
            ), // ListTile
            TextField(
              decoration: InputDecoration(
                labelText: "Nhập số điện thoại",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ), // InputDecoration
            ), // TextField
          ],
        ), // Column
      ), // Card
    ); // Scaffold
  }
}
