import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/sudoku_puzzle.dart';
import '../logic/game_controller.dart';
import '../logic/sudoku_generator.dart';
import '../services/storage_service.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import '../widgets/game_controls.dart';
import '../core/constants/app_colors.dart';
import '../services/audio_service.dart';
import '../core/constants/app_dimensions.dart';

class GameScreen extends StatefulWidget {
  final String difficulty;
  final Map<String, dynamic>? savedGameData;

  const GameScreen({super.key, required this.difficulty, this.savedGameData});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late GameController controller;
  late SudokuPuzzle originalPuzzle;
  Timer? gameTimer;
  int elapsedSeconds = 0;
  int mistakes = 0;
  static const int maxMistakes = 3;
  bool isPaused = false;
  bool isGameFinished = false;
  bool showTimer = true;
  bool showMistakes = true;
  bool confirmRestart = true;
  bool soundEffects = true;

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

    WidgetsBinding.instance.addObserver(this);

    StorageService.loadSettings().then((settings) {
      if (!mounted) return;

      setState(() {
        showTimer = settings['showTimer'] ?? true;
        showMistakes = settings['showMistakes'] ?? true;
        confirmRestart = settings['confirmRestart'] ?? true;
        soundEffects = settings['soundEffects'] ?? true;

        AudioService.soundEnabled = soundEffects;
      });
    });

    if (widget.savedGameData != null) {
      final data = widget.savedGameData!;

      originalPuzzle = SudokuPuzzle(
        puzzle: (data['board'] as List).map((row) {
          return (row as List).map((cell) {
            return cell['isFixed'] ? cell['value'] as int : 0;
          }).toList();
        }).toList(),
        solution: (data['solution'] as List)
            .map((row) => List<int>.from(row))
            .toList(),
        difficulty: data['difficulty'],
      );

      controller = GameController.fromSavedData(data);

      elapsedSeconds = data['elapsedSeconds'] ?? 0;
      mistakes = data['mistakes'] ?? 0;
    } else {
      originalPuzzle = SudokuGenerator().generate(widget.difficulty);
      controller = GameController(originalPuzzle);
    }

    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !isPaused) {
        setState(() {
          elapsedSeconds++;
        });

        if (elapsedSeconds % 5 == 0) {
          _saveCurrentGame();
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _saveCurrentGame();
    }
  }

  Future<void> _saveCurrentGame() async {
    if (isGameFinished) return;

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
      AudioService.playIncorrect();

      setState(() {
        mistakes++;
      });

      if (showMistakes && mistakes >= maxMistakes) {
        gameTimer?.cancel();
        isGameFinished = true;
        StorageService.deleteSavedGame();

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
              padding: EdgeInsets.all(AppDimensions.spacing(context, 16)),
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
                  Icon(
                    Icons.close_rounded,
                    size: MediaQuery.sizeOf(context).width < 300 ? 35 : 55,
                    color: AppColors.black,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'GAME OVER!',
                    style: TextStyle(
                      fontSize: MediaQuery.sizeOf(context).width < 300
                          ? 20
                          : 24,
                      fontWeight: FontWeight.w800,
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

                        if (confirmRestart) {
                          showDialog(
                            context: context,

                            builder: (confirmContext) => Dialog(
                              insetPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 24,
                              ),
                              backgroundColor: AppColors.white,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                              elevation: 0,
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  border: Border.all(
                                    color: AppColors.black,
                                    width: 3,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: AppColors.black,
                                      offset: Offset(7, 7),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'RESTART GAME?',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    const Text(
                                      'Are you sure you want to restart this puzzle?',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 25),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () =>
                                                Navigator.pop(confirmContext),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: AppColors.black,
                                              side: const BorderSide(
                                                color: AppColors.black,
                                                width: 2,
                                              ),
                                              shape:
                                                  const RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.zero,
                                                  ),
                                            ),
                                            child: const Text(
                                              'CANCEL',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(confirmContext);
                                              _restartGame();
                                            },
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(0, 48),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              backgroundColor: AppColors.black,
                                              foregroundColor: AppColors.white,
                                              shape:
                                                  const RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.zero,
                                                  ),
                                            ),
                                            child: const FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                'RESTART',
                                                maxLines: 1,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        } else {
                          _restartGame();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        backgroundColor: AppColors.black,
                        foregroundColor: AppColors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: const Text(
                        'RETRY',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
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
                          fontWeight: FontWeight.w800,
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

    AudioService.playCorrect();

    if (controller.isCompleted()) {
      gameTimer?.cancel();
      isGameFinished = true;
      StorageService.deleteSavedGame();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => Dialog(
          backgroundColor: AppColors.white,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PUZZLE COMPLETED!',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: AppColors.black,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Congratulations! You solved the puzzle.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.black,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 28),

                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        side: const BorderSide(
                          color: AppColors.black,
                          width: 2,
                        ),
                      ),
                      child: const Text(
                        'HOME',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  void _requestRestart() {
    if (!confirmRestart) {
      _restartGame();
      return;
    }

    showDialog(
      context: context,
      builder: (confirmContext) => Dialog(
        backgroundColor: AppColors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        elevation: 0,
        child: Container(
          padding: EdgeInsets.all(AppDimensions.spacing(context, 16)),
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
              Text(
                'RESTART GAME?',
                style: TextStyle(
                  fontSize: MediaQuery.sizeOf(context).width < 300 ? 18 : 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Are you sure you want to restart this puzzle?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.black),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(confirmContext),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.black,
                          side: const BorderSide(
                            color: AppColors.black,
                            width: 2,
                          ),
                          minimumSize: const Size(0, 48),
                          padding: EdgeInsets.zero,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        child: const Text(
                          'CANCEL',
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 4),
                  Expanded(
                    flex: 1,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(confirmContext);
                        _restartGame();
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        padding: EdgeInsets.zero,
                        backgroundColor: AppColors.black,
                        foregroundColor: AppColors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'RESTART',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _restartGame() {
    gameTimer?.cancel();
    StorageService.deleteSavedGame();

    setState(() {
      controller = GameController(originalPuzzle);

      elapsedSeconds = 0;
      mistakes = 0;
      isPaused = false;
      isGameFinished = false;
    });

    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !isPaused) {
        setState(() {
          elapsedSeconds++;
        });

        if (elapsedSeconds % 5 == 0) {
          _saveCurrentGame();
        }
      }
    });
  }

  Widget _infoBox(String label, String value) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing(context, 2),
        vertical: AppDimensions.spacing(context, 12),
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.black, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.black, offset: Offset(3, 3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppDimensions.fontSize(context, 9),
              fontWeight: FontWeight.w800,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: AppDimensions.fontSize(context, 11),
                fontWeight: FontWeight.w800,
                color: AppColors.black,
              ),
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
        toolbarHeight: AppDimensions.elementSize(context, 56),
        title: Text(
          'SUDOKU',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: AppDimensions.fontSize(context, 18),
          ),
        ),
        titleSpacing: AppDimensions.spacing(context, 8),
        actions: [
          Padding(
            padding: EdgeInsets.zero,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {
                    AudioService.playClick();

                    setState(() {
                      isPaused = !isPaused;
                    });
                  },
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    isPaused ? Icons.play_arrow : Icons.pause,
                    size: AppDimensions.elementSize(context, 24),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    AudioService.playClick();
                    _requestRestart();
                  },
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.refresh, size: 24),
                  tooltip: 'Restart',
                ),

                IconButton(
                  onPressed: () async {
                    AudioService.playClick();

                    await _saveCurrentGame();

                    if (!context.mounted) return;

                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.home_outlined,
                    size: AppDimensions.elementSize(context, 24),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.maxContentWidth,
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(AppDimensions.pagePadding(context)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _infoBox('LEVEL', widget.difficulty)),
                          if (showTimer)
                            Expanded(child: _infoBox('TIME', formattedTime)),
                          if (showMistakes)
                            Expanded(child: _infoBox('ERRORS', '$mistakes')),
                          Expanded(
                            child: _infoBox(
                              'NOTES',
                              controller.notesMode ? 'ON' : 'OFF',
                            ),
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
                            gameTimer?.cancel();
                            isGameFinished = true;
                            StorageService.deleteSavedGame();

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
                    color: AppColors.white.withValues(alpha: 0.55),
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.elementSize(context, 40),
                          vertical: AppDimensions.elementSize(context, 30),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.9),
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
                            Text(
                              'PAUSED',
                              style: TextStyle(
                                fontSize: AppDimensions.fontSize(context, 28),
                                fontWeight: FontWeight.w800,
                                color: AppColors.black,
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions.spacing(context, 20),
                            ),

                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  isPaused = false;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppDimensions.elementSize(
                                    context,
                                    24,
                                  ),
                                  vertical: AppDimensions.elementSize(
                                    context,
                                    14,
                                  ),
                                ),
                              ),
                              child: Text(
                                'RESUME',
                                style: TextStyle(
                                  fontSize: AppDimensions.fontSize(context, 14),
                                  fontWeight: FontWeight.w900,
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
            ),
        ],
      ),
    );
  }
}
