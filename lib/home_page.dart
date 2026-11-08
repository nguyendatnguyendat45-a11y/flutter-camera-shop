import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

// Chọn kiểu phản ứng khi di chuột vào slider:
// - autoPlay:    chuột đặt ở bất cứ đâu trên slider -> ảnh tự chạy liên tục
// - followMouse: ảnh chạy theo vị trí chuột (trái -> ảnh đầu, phải -> ảnh cuối)
enum HoverMode { autoPlay, followMouse }

const HoverMode hoverMode = HoverMode.autoPlay;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Danh sách 5 hình ảnh (link ảnh trực tiếp). Bạn có thể thay bằng link của mình.
  final List<String> imageUrls = const [
    'https://picsum.photos/id/10/800/500',
    'https://picsum.photos/id/11/800/500',
    'https://picsum.photos/id/12/800/500',
    'https://picsum.photos/id/13/800/500',
    'https://picsum.photos/id/14/800/500',
  ];

  final PageController _controller = PageController(viewportFraction: 0.8);
  int _current = 0;
  Timer? _autoTimer;

  @override
  void dispose() {
    _autoTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (page < 0 || page >= imageUrls.length || !_controller.hasClients) {
      return;
    }
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  // ---------- Kiểu 1: autoPlay ----------
  void _startAutoPlay() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      // Đến ảnh cuối thì quay lại ảnh đầu
      _goTo((_current + 1) % imageUrls.length);
    });
  }

  void _stopAutoPlay() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  // ---------- Kiểu 2: followMouse ----------
  void _followMouse(double dx, double width) {
    if (!_controller.hasClients) return;
    final double ratio = (dx / width).clamp(0.0, 1.0);
    final double target = ratio * _controller.position.maxScrollExtent;
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _onEnter() {
    if (hoverMode == HoverMode.autoPlay) _startAutoPlay();
  }

  void _onExit() {
    if (hoverMode == HoverMode.autoPlay) {
      _stopAutoPlay();
    } else if (_controller.hasClients && _controller.page != null) {
      // Chuột rời đi -> căn lại cho ảnh gần nhất nằm giữa
      _goTo(_controller.page!.round());
    }
  }

  Widget _buildSlide(int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imageUrls[index],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Icon(
                    Icons.broken_image,
                    color: Colors.grey,
                    size: 100,
                  ),
                );
              },
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 12,
              child: Text(
                'No. $index image',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: const Icon(Icons.arrow_back_ios_new),
        title: const Text('Complicated image slider demo'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          SizedBox(
            height: 280,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return MouseRegion(
                  onEnter: (_) => _onEnter(),
                  onHover: (e) {
                    if (hoverMode == HoverMode.followMouse) {
                      _followMouse(e.localPosition.dx, constraints.maxWidth);
                    }
                  },
                  onExit: (_) => _onExit(),
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                        PointerDeviceKind.stylus,
                      },
                    ),
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: imageUrls.length,
                      onPageChanged: (i) => setState(() => _current = i),
                      itemBuilder: (context, index) => _buildSlide(index),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 32),
                tooltip: 'Ảnh trước',
                onPressed: _current > 0 ? () => _goTo(_current - 1) : null,
              ),
              for (int i = 0; i < imageUrls.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _current == i ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _current == i ? Colors.blue : Colors.grey[400],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 32),
                tooltip: 'Ảnh sau',
                onPressed: _current < imageUrls.length - 1
                    ? () => _goTo(_current + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
