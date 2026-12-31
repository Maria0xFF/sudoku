import 'dart:async';

import 'package:flutter/material.dart';

import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _gridController;
  late AnimationController _lettersController;

  late Animation<double> _lettersAnimation;

  final List<String> _letters = ['S', 'U', '', '', 'D', 'O', 'K', 'U', ''];

  final List<Offset> _directions = [
    const Offset(-3, -3),
    const Offset(0, -4),
    const Offset(3, -3),
    const Offset(-4, 0),
    const Offset(0, -3),
    const Offset(4, 0),
    const Offset(-3, 3),
    const Offset(0, 4),
    const Offset(3, 3),
  ];

  @override
  void initState() {
    super.initState();

    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _lettersController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _lettersAnimation = CurvedAnimation(
      parent: _lettersController,
      curve: Curves.easeIn,
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 150));

    if (!mounted) return;

    await _gridController.forward();

    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 150));

    if (!mounted) return;

    await _lettersController.forward();

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 550),
      ),
    );
  }

  @override
  void dispose() {
    _gridController.dispose();
    _lettersController.dispose();
    super.dispose();
  }

  Widget _buildCell(int index, double cellSize) {
    final direction = _directions[index];

    final animation = CurvedAnimation(
      parent: _gridController,
      curve: Curves.easeOutCubic,
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final progress = animation.value;

        return Transform.translate(
          offset: Offset(
            direction.dx * cellSize * (1 - progress),
            direction.dy * cellSize * (1 - progress),
          ),
          child: child,
        );
      },
      child: Container(
        width: cellSize,
        height: cellSize,
        color: Colors.black,
        alignment: Alignment.center,
        child: FadeTransition(
          opacity: _lettersAnimation,
          child: Text(
            _letters[index],
            style: TextStyle(
              color: Colors.white,
              fontSize: cellSize * 0.65,
              fontFamily: 'Georgia',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gridSize = constraints.maxWidth * 0.35;
            final cellSize = (gridSize - 12) / 3;

            return SizedBox(
              width: gridSize,
              height: gridSize,
              child: Column(
                children: List.generate(3, (row) {
                  return Expanded(
                    child: Row(
                      children: List.generate(3, (col) {
                        final index = row * 3 + col;

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: _buildCell(index, cellSize),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }
}
