// iPhone 16 Pro Max-ийн хүрээ — апп-ыг утасны бодит хэмжээгээр (440×956 цэг) харуулна.
// Энэ файлыг засах шаардлагагүй.

import 'package:flutter/material.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  // iPhone 16 Pro Max: 1320×2868 пиксел, @3x → 440×956 цэг
  static const Size screen = Size(440, 956);
  static const EdgeInsets safeArea = EdgeInsets.only(top: 62, bottom: 34);
  static const double bezel = 12;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final media = MediaQuery.of(context);
    final outer = Size(screen.width + bezel * 2, screen.height + bezel * 2);
    // Цонх жижиг бол хүрээг бүхэлд нь багтаахаар жижигрүүлнэ
    final scale = [
      1.0,
      (media.size.width - 24) / outer.width,
      (media.size.height - 24) / outer.height,
    ].reduce((a, b) => a < b ? a : b).clamp(0.2, 1.0);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFE9EBEF),
        child: Center(
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: outer.width,
              height: outer.height,
              padding: const EdgeInsets.all(bezel),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(68),
                boxShadow: const [BoxShadow(blurRadius: 30, color: Color(0x33000000))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(56),
                child: Stack(
                  children: [
                    MediaQuery(
                      data: media.copyWith(
                        size: screen,
                        padding: safeArea,
                        viewPadding: safeArea,
                        devicePixelRatio: 3,
                      ),
                      child: child,
                    ),
                    // Dynamic Island
                    Positioned(
                      top: 11,
                      left: (screen.width - 126) / 2,
                      child: IgnorePointer(
                        child: Container(
                          width: 126,
                          height: 37,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                    // Home indicator
                    Positioned(
                      bottom: 8,
                      left: (screen.width - 150) / 2,
                      child: IgnorePointer(
                        child: Container(
                          width: 150,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0x99000000),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
