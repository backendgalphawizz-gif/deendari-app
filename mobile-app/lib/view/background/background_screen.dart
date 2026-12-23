import 'package:flutter/material.dart';

class Background extends StatelessWidget {
  final Widget child;

  const Background({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Full-height background image
          Positioned.fill(
            child: Image.asset(
              "assets/icon/background.png",
              fit: BoxFit.cover,
            ),
          ),
          // Foreground scrollable content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      Image.asset(
                        "assets/icon/deendari_logo.png",
                        width: MediaQuery.of(context).size.width * 0.7,
                        fit: BoxFit.contain,
                      ),
                      // const SizedBox(height: 10),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Background1 extends StatelessWidget {
  final Widget child;

  const Background1({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Full background
          Positioned.fill(
            child: Image.asset(
              "assets/icon/background.png",
              fit: BoxFit.cover,
            ),
          ),
          // Foreground scrollable content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 100),
                  Image.asset(
                    "assets/icon/deendari_logo.png",
                    width: MediaQuery.of(context).size.width * 0.7,
                    fit: BoxFit.contain,
                  ),
                  child,
                  const SizedBox(height: 280),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
