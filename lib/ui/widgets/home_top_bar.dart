import 'package:flutter/material.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.editMode,
    required this.onOpenMenu,
    required this.onToggleEditMode,
    required this.onRefresh,
  });

  final bool editMode;
  final VoidCallback onOpenMenu;
  final VoidCallback onToggleEditMode;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 1, 12, 1),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menü',
            onPressed: onOpenMenu,
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 44,
            child: TextButton(
              onPressed: onToggleEditMode,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                foregroundColor: editMode ? Colors.white : null,
                backgroundColor: editMode ? Colors.red : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Szerkesztés',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Frissítés',
            onPressed: onRefresh,
          ),
        ],
      ),
    );
  }
}
