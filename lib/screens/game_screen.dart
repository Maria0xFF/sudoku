import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../logic/game_controller.dart';
import '../logic/sudoku_generator.dart';
import '../services/storage_service.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import '../widgets/game_controls.dart';
import '../core/constants/app_colors.dart';

class GameScreen extends StatefulWidget {
  final String difficulty;
  final Map<String, dynamic>? savedGameData;

  const GameScreen({super.key, required this.difficulty, this.savedGameData});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController controller;
  Timer? gameTimer;
  int elapsedSeconds = 0;
  int mistakes = 0;
  static const int maxMistakes = 3;
  bool isPaused = false;

  String get formattedTime {
    final hours = elapsedSeconds ~/ 3600;
    final minutes = (elapsedSeconds % 3600) ~/ 60;
    final seconds = elapsedSeconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();

    if (widget.savedGameData != null) {
      controller = GameController.fromSavedData(widget.savedGameData!);

      elapsedSeconds = widget.savedGameData!['elapsedSeconds'] ?? 0;
      mistakes = widget.savedGameData!['mistakes'] ?? 0;
    } else {
      final puzzle = SudokuGenerator().generate(widget.difficulty);
      controller = GameController(puzzle);
    }

    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !isPaused) {
        setState(() {
          elapsedSeconds++;
        });
      }
    });
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  Future<void> _saveCurrentGame() async {
    await StorageService.saveGame(
      controller: controller,
      elapsedSeconds: elapsedSeconds,
      mistakes: mistakes,
    );
  }

  void enterNumber(int number) {
    if (controller.selectedRow == null || controller.selectedCol == null) {
      return;
    }

    final row = controller.selectedRow!;
    final col = controller.selectedCol!;

    // Do not change fixed cells
    if (controller.board[row][col].isFixed) {
      return;
    }

    // Allow notes without checking the solution
    if (controller.notesMode) {
      setState(() {
        controller.enterNumber(number);
      });
      return;
    }

    // Check whether the number is correct
    if (!controller.isValidMove(row, col, number)) {
      setState(() {
        mistakes++;
      });

      if (mistakes >= maxMistakes) {
        gameTimer?.cancel();

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => Dialog(
            backgroundColor: AppColors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
            elevation: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.black, width: 3),
                boxShadow: const [
                  BoxShadow(color: AppColors.black, offset: Offset(7, 7)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.close_rounded,
                    size: 55,
                    color: AppColors.black,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'GAME OVER!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'You have reached the maximum number of mistakes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppColors.black),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _restartGame();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        foregroundColor: AppColors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: const Text(
                        'RETRY',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.black,
                        side: const BorderSide(
                          color: AppColors.black,
                          width: 2,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: const Text(
                        'HOME',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect number! Try again.'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      controller.enterNumber(number);
    });

    if (controller.isCompleted()) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.white,
          title: const Text(
            'PUZZLE COMPLETED!',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.black,
            ),
          ),
          content: const Text('Congratulations! You solved the puzzle.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text(
                'HOME',
                style: TextStyle(color: AppColors.black),
              ),
            ),
          ],
        ),
      );
    }
  }

  void _restartGame() {
    gameTimer?.cancel();

    setState(() {
      final puzzle = SudokuGenerator().generate(widget.difficulty);
      controller = GameController(puzzle);

      elapsedSeconds = 0;
      mistakes = 0;
      isPaused = false;
    });

    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !isPaused) {
        setState(() {
          elapsedSeconds++;
        });
      }
    });
  }

  Widget _infoBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.black, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.black, offset: Offset(3, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.black,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'SUDOKU.',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 21),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isPaused = !isPaused;
              });
            },
            icon: Icon(isPaused ? Icons.play_arrow : Icons.pause, size: 28),
          ),
          IconButton(
            onPressed: () async {
              await _saveCurrentGame();

              if (!mounted) return;

              Navigator.popUntil(context, (route) => route.isFirst);
            },
            icon: const Icon(Icons.home_outlined, size: 28),
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _infoBox('LEVEL', widget.difficulty),
                          _infoBox('TIME', formattedTime),
                          _infoBox('ERRORS', '$mistakes'),
                          _infoBox(
                            'NOTES',
                            controller.notesMode ? 'ON' : 'OFF',
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      SudokuGrid(
                        controller: controller,
                        onCellSelected: () {
                          setState(() {});
                        },
                      ),

                      const SizedBox(height: 30),

                      GameControls(
                        onNotes: () {
                          setState(() {
                            controller.toggleNotesMode();
                          });
                        },
                        onErase: () {
                          setState(() {
                            controller.eraseCell();
                          });
                        },
                        onUndo: () {
                          setState(() {
                            controller.undo();
                          });
                        },
                        onHint: () {
                          setState(() {
                            final success = controller.revealHint();

                            if (!success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Select an empty or incorrect cell first!',
                                  ),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          });

                          if (controller.isCompleted()) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Puzzle completed!'),
                              ),
                            );
                          }
                        },
                        notesEnabled: controller.notesMode,
                      ),

                      const SizedBox(height: 30),

                      NumberPad(onNumberSelected: enterNumber),
                    ],
                  ),
                ),
              ),
            ),
          ),

          if (isPaused)
            Positioned.fill(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    color: AppColors.white.withOpacity(0.55),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 30,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.9),
                          border: Border.all(color: AppColors.black, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.black,
                              offset: Offset(6, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'PAUSED',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: AppColors.black,
                              ),
                            ),

                            const SizedBox(height: 20),

                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  isPaused = false;
                                });
                              },
                              child: const Text('RESUME'),
                            ),
                          ],
                        ),
                      ),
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
