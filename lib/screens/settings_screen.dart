import 'package:flutter/material.dart';

import 'about_screen.dart';
import '../core/constants/app_colors.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../core/constants/app_dimensions.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundEffects = true;
  bool showTimer = true;
  bool showMistakes = true;
  bool confirmRestart = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await StorageService.loadSettings();

    if (!mounted) return;

    setState(() {
      soundEffects = settings['soundEffects'] ?? true;
      showTimer = settings['showTimer'] ?? true;
      showMistakes = settings['showMistakes'] ?? true;
      confirmRestart = settings['confirmRestart'] ?? true;
    });
  }

  Widget _settingTile({
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: AppDimensions.spacing(context, 16)),
      padding: EdgeInsets.all(AppDimensions.spacing(context, 16)),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.black, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.black, offset: Offset(4, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppDimensions.fontSize(context, 16),
                    fontWeight: FontWeight.w900,
                    color: AppColors.black,
                  ),
                ),
                SizedBox(height: AppDimensions.spacing(context, 5)),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: AppDimensions.fontSize(context, 12),
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.white,
            activeTrackColor: AppColors.black,
            inactiveThumbColor: AppColors.black,
            inactiveTrackColor: AppColors.white,
            onChanged: onChanged,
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
        title: Text(
          'SETTINGS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: AppDimensions.fontSize(context, 22),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.pagePadding(context),
                vertical: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GAME PREFERENCES',
                    style: TextStyle(
                      fontSize: AppDimensions.fontSize(context, 20),
                      height: 1.1,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 30),

                  _settingTile(
                    title: 'SOUND EFFECTS',
                    description: 'Enable or disable game sounds.',
                    value: soundEffects,

                    onChanged: (value) {
                      setState(() => soundEffects = value);

                      AudioService.soundEnabled = value;

                      StorageService.saveSettings(
                        soundEffects: soundEffects,
                        showTimer: showTimer,
                        showMistakes: showMistakes,
                        confirmRestart: confirmRestart,
                      );
                    },
                  ),

                  _settingTile(
                    title: 'SHOW TIMER',
                    description: 'Display the game timer.',
                    value: showTimer,
                    onChanged: (value) {
                      setState(() => showTimer = value);

                      StorageService.saveSettings(
                        soundEffects: soundEffects,
                        showTimer: showTimer,
                        showMistakes: showMistakes,
                        confirmRestart: confirmRestart,
                      );
                    },
                  ),

                  _settingTile(
                    title: 'SHOW MISTAKES',
                    description: 'Display the number of mistakes.',
                    value: showMistakes,
                    onChanged: (value) {
                      setState(() => showMistakes = value);

                      StorageService.saveSettings(
                        soundEffects: soundEffects,
                        showTimer: showTimer,
                        showMistakes: showMistakes,
                        confirmRestart: confirmRestart,
                      );
                    },
                  ),

                  _settingTile(
                    title: 'CONFIRM RESTART',
                    description: 'Ask before restarting a puzzle.',
                    value: confirmRestart,
                    onChanged: (value) {
                      setState(() => confirmRestart = value);

                      StorageService.saveSettings(
                        soundEffects: soundEffects,
                        showTimer: showTimer,
                        showMistakes: showMistakes,
                        confirmRestart: confirmRestart,
                      );
                    },
                  ),

                  const SizedBox(height: 25),

                  const Divider(color: AppColors.black, thickness: 2),

                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AboutScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border.all(color: AppColors.black, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.black,
                            offset: Offset(4, 4),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ABOUT',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.black,
                            ),
                          ),
                          Icon(Icons.arrow_forward, color: AppColors.black),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
