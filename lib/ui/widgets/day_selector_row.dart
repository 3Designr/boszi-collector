import 'package:flutter/material.dart';

class DaySelectorRow extends StatelessWidget {
  const DaySelectorRow({
    super.key,
    required this.selectedDayIndex,
    required this.onSelectAll,
    required this.onSelectDay,
  });

  final int? selectedDayIndex; // null = all days
  final VoidCallback onSelectAll;
  final void Function(int index) onSelectDay;

  static const _dayHu = ['Hétfő', 'Kedd', 'Szerda', 'Csütörtök', 'Péntek'];

  Widget _dayCell({
    required String text,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(top: 6), // ✅ push content from top
        alignment: Alignment.center, // ✅ TOP–MIDDLE alignment
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: selected ? const Color.fromRGBO(240, 240, 240, 0.1) : null,
        ),

        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          SizedBox(
            width: 100, // matches person column width
            child: InkWell(
              onTap: onSelectAll,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.only(top: 6),
                alignment: Alignment.topCenter,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: selectedDayIndex == null
                      ? Border.all(color: Colors.black, width: 2)
                      : null,
                ),
                child: Text(
                  'Minden nap',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: selectedDayIndex == null
                        ? TextDecoration.underline
                        : null,
                  ),
                ),
              ),
            ),
          ),
          for (int i = 0; i < _dayHu.length; i++)
            Expanded(
              child: _dayCell(
                text: _dayHu[i],
                selected: selectedDayIndex == i,
                onTap: () => onSelectDay(i),
              ),
            ),
        ],
      ),
    );
  }
}
