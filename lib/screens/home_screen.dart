import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../services/storage_service.dart';
import 'difficulty_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import '../core/constants/app_dimensions.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _continueGame(BuildContext context) async {
    final savedGame = await StorageService.loadGame();

    if (!context.mounted) return;

    if (savedGame == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No saved game found!')));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          difficulty: savedGame['difficulty'],
          savedGameData: savedGame,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.all(AppDimensions.pagePadding(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SUDOKU',
                        style: TextStyle(
                          fontSize: AppDimensions.fontSize(context, 30),
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.5,
                        ),
                      ),

                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.black, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.black,
                              offset: Offset(3, 3),
                            ),
                          ],
                          color: AppColors.white,
                        ),
                        child: IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.settings_outlined),
                        ),
                      ),
                    ],
                  ),

                  // EDITORIAL TITLE
                  const SizedBox(height: 35),

                  Text(
                    'THE ART',
                    style: TextStyle(
                      fontSize: AppDimensions.fontSize(context, 38),
                      height: 0.9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -4,
                      color: AppColors.black,
                    ),
                  ),

                  Text(
                    'OF LOGIC',
                    style: TextStyle(
                      fontSize: AppDimensions.fontSize(context, 38),
                      height: 0.95,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -4,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    height: 2,
                    color: AppColors.black,
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 5,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      const Text(
                        'NUMBER PUZZLE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: AppColors.black,
                        ),
                      ),
                      Text(
                        '01 — LOGIC / REASONING / PRECISION',
                        style: TextStyle(
                          fontSize: AppDimensions.fontSize(context, 9),
                          fontWeight: FontWeight.w900,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Sudoku decoration
                  Expanded(child: Center(child: _SudokuDecoration())),

                  const SizedBox(height: 25),

                  // New game
                  _BrutalButton(
                    title: 'NEW GAME',
                    filled: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DifficultyScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Continue game
                  _BrutalButton(
                    title: 'CONTINUE GAME',
                    filled: false,
                    onTap: () => _continueGame(context),
                  ),

                  const SizedBox(height: 25),

                  // Footer
                  // EDITORIAL FOOTER
                  Container(
                    width: double.infinity,
                    height: 1.5,
                    color: AppColors.black,
                  ),

                  const SizedBox(height: 12),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SUDOKU / 001',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: AppColors.black,
                        ),
                      ),
                      Text(
                        'LOGIC PUZZLE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Sudoku decorative grid

class _SudokuDecoration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.black, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.black,
              offset: Offset(
                AppDimensions.elementSize(context, 8),
                AppDimensions.elementSize(context, 8),
              ),
            ),
          ],
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemCount: 9,
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.black, width: 1.2),
                color: index == 4 ? AppColors.black : const Color(0xFFFFFFFF),
              ),
              child: Center(
                child: Text(
                  ['1', '4', '7', '2', '5', '8', '3', '6', '9'][index],
                  style: TextStyle(
                    fontSize: AppDimensions.fontSize(context, 35),
                    fontWeight: FontWeight.w900,
                    color: index == 4 ? AppColors.white : AppColors.black,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Brutalist button

class _BrutalButton extends StatelessWidget {
  final String title;
  final bool filled;
  final VoidCallback onTap;

  const _BrutalButton({
    required this.title,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          vertical: AppDimensions.spacing(context, 19),
        ),
        decoration: BoxDecoration(
          color: filled ? Colors.black : const Color(0xFFFFFFFF),
          border: Border.all(
            color: AppColors.black,
            width: AppDimensions.elementSize(context, 2.5),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black,
              offset: Offset(
                AppDimensions.elementSize(context, 5),
                AppDimensions.elementSize(context, 5),
              ),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: AppDimensions.fontSize(context, 15),
              fontWeight: FontWeight.w900,
              letterSpacing: AppDimensions.spacing(context, 1.5),
              color: filled ? AppColors.white : AppColors.black,
            ),
          ),
        ),
      ),
    );
  }
}
