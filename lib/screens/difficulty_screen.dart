import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import 'game_screen.dart';

class DifficultyScreen extends StatefulWidget {
  const DifficultyScreen({super.key});

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  String selectedLevel = 'MEDIUM';

  final List<Map<String, String>> levels = [
    {
      'name': 'EASY',
      'description': 'A gentle start for your mind.',
      'time': '5 - 10 MIN',
    },
    {
      'name': 'MEDIUM',
      'description': 'A balanced mental challenge.',
      'time': '10 - 20 MIN',
    },
    {
      'name': 'HARD',
      'description': 'Think deeper. Focus harder.',
      'time': '20 - 35 MIN',
    },
    {
      'name': 'EXPERT',
      'description': 'Only for the sharpest minds.',
      'time': '35+ MIN',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'NEW GAME',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'CHOOSE YOUR\nDIFFICULTY.',
                    style: TextStyle(
                      fontSize: 38,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Every level is a new challenge.',
                    style: TextStyle(fontSize: 15, color: AppColors.black),
                  ),

                  const SizedBox(height: 35),

                  // Difficulty Cards
                  Expanded(
                    child: ListView.separated(
                      itemCount: levels.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final level = levels[index];
                        final isSelected = selectedLevel == level['name'];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedLevel = level['name']!;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.black
                                  : const Color(0xFFFFFFFF),
                              border: Border.all(
                                color: AppColors.black,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black,
                                  offset: isSelected
                                      ? const Offset(2, 2)
                                      : const Offset(6, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.white
                                          : AppColors.black,
                                      width: 2,
                                    ),
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.black,
                                  ),
                                  child: Icon(
                                    isSelected
                                        ? Icons.check
                                        : Icons.arrow_forward,
                                    color: isSelected
                                        ? AppColors.black
                                        : AppColors.white,
                                    size: 20,
                                  ),
                                ),

                                const SizedBox(width: 16),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        level['name']!,
                                        style: TextStyle(
                                          fontSize: 21,
                                          fontWeight: FontWeight.w900,
                                          color: isSelected
                                              ? AppColors.white
                                              : AppColors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        level['description']!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isSelected
                                              ? AppColors.white
                                              : AppColors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Text(
                                  level['time']!,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Start Button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GameScreen(difficulty: selectedLevel),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: const BoxDecoration(
                        color: AppColors.black,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black,
                            offset: Offset(5, 5),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'START PUZZLE  →',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
