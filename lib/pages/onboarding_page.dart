import 'package:flutter/material.dart';
import 'splash_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int index = 0;

  final List<Map<String, String>> slides = [
    {
      "title": "Selamat Datang",
      "desc": "Aplikasi jual HP Samsung, Xiaomi, dan iPhone.",
    },
    {
      "title": "Tampilan Minimalis",
      "desc": "UI sederhana, modern, dan nyaman digunakan.",
    },
    {
      "title": "Transaksi Mudah",
      "desc": "Cukup beberapa sentuhan untuk membeli HP.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        itemCount: slides.length,
        onPageChanged: (i) {
          setState(() => index = i);
        },
        itemBuilder: (_, i) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  slides[i]["title"]!,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  slides[i]["desc"]!,
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(slides.length, (dotIndex) {
                    bool active = dotIndex == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 24 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: active ? Colors.purple : Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 40),

                ElevatedButton(
                  onPressed: () {
                    if (index == slides.length - 1) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const SplashPage()),
                      );
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5B4B8A),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    index == slides.length - 1 ? "Mulai Sekarang" : "Lanjut",
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
