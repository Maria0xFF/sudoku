import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../services/audio_service.dart';
import '../core/constants/app_dimensions.dart';

class GameControls extends StatelessWidget {
  final VoidCallback onNotes;
  final VoidCallback onErase;
  final VoidCallback onUndo;
  final VoidCallback onHint;

  final bool notesEnabled;

  const GameControls({
    super.key,
    required this.onNotes,
    required this.onErase,
    required this.onUndo,
    required this.onHint,
    required this.notesEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _controlButton(
            context: context,
            title: 'NOTES',
            icon: Icons.edit_outlined,
            onTap: onNotes,
            active: notesEnabled,
          ),
        ),
        Expanded(
          child: _controlButton(
            context: context,
            title: 'ERASE',
            icon: Icons.backspace_outlined,
            onTap: onErase,
          ),
        ),
        Expanded(
          child: _controlButton(
            context: context,
            title: 'UNDO',
            icon: Icons.undo,
            onTap: onUndo,
          ),
        ),
        Expanded(
          child: _controlButton(
            context: context,
            title: 'HINT',
            icon: Icons.lightbulb_outline,
            onTap: onHint,
          ),
        ),
      ],
    );
  }

  Widget _controlButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return GestureDetector(
      onTap: () {
        AudioService.playClick();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            height: AppDimensions.elementSize(context, 52),
            decoration: BoxDecoration(
              color: active ? AppColors.black : AppColors.white,
              border: Border.all(
                color: AppColors.black,
                width: AppDimensions.elementSize(context, 2),
              ),
              boxShadow: const [
                BoxShadow(color: AppColors.black, offset: Offset(3, 3)),
              ],
            ),
            child: Icon(
              icon,
              size: AppDimensions.elementSize(context, 26),
              color: active ? AppColors.white : AppColors.black,
            ),
          ),
          SizedBox(height: AppDimensions.spacing(context, 8)),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
