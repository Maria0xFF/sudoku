import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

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
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _controlButton(
          title: 'NOTES',
          icon: Icons.edit_outlined,
          onTap: onNotes,
          active: notesEnabled,
        ),
        _controlButton(
          title: 'ERASE',
          icon: Icons.backspace_outlined,
          onTap: onErase,
        ),
        _controlButton(title: 'UNDO', icon: Icons.undo, onTap: onUndo),
        _controlButton(
          title: 'HINT',
          icon: Icons.lightbulb_outline,
          onTap: onHint,
        ),
      ],
    );
  }

  Widget _controlButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 52,
            decoration: BoxDecoration(
              color: active ? AppColors.black : AppColors.white,
              border: Border.all(color: AppColors.black, width: 2),
              boxShadow: const [
                BoxShadow(color: AppColors.black, offset: Offset(3, 3)),
              ],
            ),
            child: Icon(
              icon,
              size: 26,
              color: active ? AppColors.white : AppColors.black,
            ),
          ),
          const SizedBox(height: 8),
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
