import 'package:flutter/material.dart';
import '../../data/person.dart';

// ✅ COLOR DECLARATIONS
const Color normalValueColor = Color.fromRGBO(255, 193, 7, 1.0); // yellow
const Color halfValueColor = Colors.red; // half stays distinct (not yellow)

class DayValueGrid extends StatelessWidget {
  const DayValueGrid({
    super.key,
    required this.person,
    required this.dayIndex,
  });

  final Person person;
  final int dayIndex;

  bool get _hasSweetsColumn => dayIndex == 2 || dayIndex == 4;

  List<String> get _slots => _hasSweetsColumn
      ? const ['L', 'A', 'B', 'C', 'S']
      : const ['L', 'A', 'B', 'C'];

  static const _slotImages = {
    'L': 'assets/food/Soup.png',
    'A': 'assets/food/Menu-A.png',
    'B': 'assets/food/Menu-B.png',
    'C': 'assets/food/Menu-C.png',
    'S': 'assets/food/Sweet.png',
  };

  int _slotValue(String slot) {
    switch (slot) {
      case 'L':
        return person.getValue(dayIndex, 0);
      case 'A':
        return person.getValue(dayIndex, 1);
      case 'B':
        return person.getValue(dayIndex, 2);
      case 'C':
        return person.getValue(dayIndex, 3);
      case 'S':
        return person.getSweets(dayIndex);
      default:
        return 0;
    }
  }

  int _slotIndex(String slot) {
    switch (slot) {
      case 'L':
        return 0;
      case 'A':
        return 1;
      case 'B':
        return 2;
      case 'C':
        return 3;
      default:
        return -1;
    }
  }

  Widget _valueCell(String slot, double valueFont) {
    final slotIndex = _slotIndex(slot);

    // L and S do not have split full/half portions.
    if (slotIndex == 0 || slot == 'S') {
      final raw = _slotValue(slot);
      if (raw == 0) return const SizedBox();
      return Text(
        raw.toString(),
        style: TextStyle(
          fontSize: valueFont,
          color: normalValueColor,
        ),
      );
    }

    final fullQty = person.getFullValue(dayIndex, slotIndex);
    final halfQty = person.getHalfQty(dayIndex, slotIndex);

    if (fullQty == 0 && halfQty == 0) return const SizedBox();
    if (halfQty == 0) {
      return Text(
        fullQty.toString(),
        style: TextStyle(
          fontSize: valueFont,
          color: normalValueColor,
        ),
      );
    }
    if (fullQty == 0) {
      return Text(
        halfQty.toString(),
        style: TextStyle(
          fontSize: valueFont - 5,
          color: halfValueColor,
        ),
      );
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: valueFont),
        children: [
          TextSpan(text: '$fullQty ', style: const TextStyle(color: normalValueColor)),
          TextSpan(
            text: halfQty.toString(),
            style: TextStyle(
              color: halfValueColor,
              fontSize: valueFont - 5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double cellH = 46; // rectangle
    final double valueFont = _hasSweetsColumn ? 22 : 26;

    const borderColor = Color.fromRGBO(94, 94, 94, 1.0);
    const borderWidth = 0.6;
    const radius = 12.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: SizedBox(
          height: cellH * 2,
          width: double.infinity,
          child: Table(
            border: const TableBorder(
              verticalInside:
              BorderSide(color: borderColor, width: borderWidth),
              horizontalInside:
              BorderSide(color: borderColor, width: borderWidth),
            ),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              // HEADER ROW - MODIFIED
              TableRow(
                children: _slots.map((slot) {
                  return SizedBox(
                    height: cellH,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(1.0),
                        child: Transform.scale(
                          scale: slot == 'S' ? 0.85 : 1.0,
                          child: Image.asset(
                            _slotImages[slot]!,
                            semanticLabel: 'Menu item header',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              // VALUE ROW
              TableRow(
                children: _slots.map((slot) {
                  return SizedBox(
                    height: cellH,
                    child: Center(
                      child: _valueCell(slot, valueFont),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
