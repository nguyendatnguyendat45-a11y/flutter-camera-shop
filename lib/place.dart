import 'package:flutter/material.dart';

class MyPlace extends StatelessWidget {
  const MyPlace({super.key});
  String getImageUrl() {
    return "https://www.telegraph.co.uk/content/dam/eip/singapore-airlines/reasons-to-visit-queensland/port-douglas-beach.jpg?impolicy=OG-Standard";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [topBar(), block1(), block2(), block3(), block4()],
        ),
      ),
    );
  }

  // Thanh trên cùng: logo trái, địa chỉ giữa, 3 icon phải
  Widget topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          logo(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                "Queensland, Australia",
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Row(
            children: [
              iconText(Icons.call, "CALL"),
              const SizedBox(width: 12),
              iconText(Icons.near_me, "ROUTE"),
              const SizedBox(width: 12),
              iconText(Icons.share, "SHARE"),
            ],
          ),
        ],
      ),
    );
  }

  Widget logo() {
    // Có thể thay bằng Image.asset("assets/logo.png", width: 40, height: 40)
    return const CircleAvatar(
      radius: 20,
      backgroundColor: Colors.blue,
      child: Icon(Icons.landscape, color: Colors.white),
    );
  }

  Widget block1() {
    return Image.network(
      getImageUrl(),
      width: double.infinity,
      height: 240,
      fit: BoxFit.cover,
    );
  }

  Widget block2() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Queensland xinh dep - Nguyễn Đạt",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              Text("Dia chi: Vancouver, Canada",
                  style: TextStyle(color: Colors.grey[500])),
            ],
          ),
          Row(
            children: [
              Icon(Icons.star, color: Colors.red),
              Text("41"),
            ],
          ),
        ],
      ),
    );
  }

  Widget iconText(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // Hàng 3 icon ở giữa (như code gốc)
  Widget block3() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        iconText(Icons.call, "CALL"),
        iconText(Icons.near_me, "ROUTE"),
        iconText(Icons.share, "SHARE"),
      ],
    );
  }

  Widget block4() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
          "Queensland is a large state in northeastern Australia known as the \"Sunshine State\" for its warm weather and tropical beaches."),
    );
  }
}
