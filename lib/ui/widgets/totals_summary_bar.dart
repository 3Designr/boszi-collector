import 'package:flutter/material.dart';
import '../../data/person.dart';

class TotalsSummaryBar extends StatelessWidget {
  const TotalsSummaryBar({
    super.key,
    required this.people,
    required this.selectedDayIndex,
  });

  final List<Person> people;
  final int? selectedDayIndex;

  // --- ALL CALCULATION LOGIC IS NOW SELF-CONTAINED ---

  static const int _priceL = 3;
  static const int _priceABC = 7;
  static const int _priceHalf = 5;
  static const double _priceSweets = 2.5;
  static const int _dayCount = 5;

  double _dayPrice(Person p, int dayIndex) {
    double sum = 0;
    final lVal = p.getValue(dayIndex, 0);
    if (lVal > 0) sum += lVal * _priceL;
    for (int slot = 1; slot <= 3; slot++) {
      final fullQty = p.getFullValue(dayIndex, slot);
      final halfQty = p.getHalfQty(dayIndex, slot);
      if (fullQty > 0) {
        sum += fullQty * _priceABC;
      }
      if (halfQty > 0) {
        sum += halfQty * _priceHalf;
      }
    }
    final sweets = p.getSweets(dayIndex);
    if (sweets > 0) {
      sum += sweets * _priceSweets;
    }
    return sum;
  }

  double _weekPrice(Person p) {
    double sum = 0;
    for (int d = 0; d < _dayCount; d++) {
      sum += _dayPrice(p, d);
    }
    return sum;
  }

  double _allPeopleTotalPrice() {
    if (selectedDayIndex == null) {
      return people.fold<double>(0, (acc, p) => acc + _weekPrice(p));
    }
    final d = selectedDayIndex!;
    return people.fold<double>(0, (acc, p) => acc + _dayPrice(p, d));
  }

  String _formatMoney(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }

  int _sumSlotForDay(int dayIndex, int slotIndex) {
    return people.fold<int>(0, (acc, p) => acc + p.getValue(dayIndex, slotIndex));
  }

  int _sumSweetsForDay(int dayIndex) {
    return people.fold<int>(0, (acc, p) => acc + p.getSweets(dayIndex));
  }

  int _sumWholeSlotForDay(int dayIndex, int slotIndex) {
    return people.fold<int>(0, (acc, p) => acc + p.getFullValue(dayIndex, slotIndex));
  }

  int _sumHalfSlotForDay(int dayIndex, int slotIndex) {
    return people.fold<int>(0, (acc, p) => acc + p.getHalfQty(dayIndex, slotIndex));
  }

  // --- WIDGET BUILDER METHODS ---

  Widget _wholeHalfText({
    required BuildContext context,
    required int whole,
    required int half,
    required double fontSize,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    if (whole == 0 && half == 0) return const SizedBox();
    if (half == 0) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          whole.toString(),
          style: TextStyle(fontSize: fontSize, color: onSurface),
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
        ),
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            whole.toString(),
            style: TextStyle(fontSize: fontSize, color: onSurface),
            maxLines: 1,
            softWrap: false,
          ),
          const SizedBox(width: 4),
          Text(
            half.toString(),
            style: TextStyle(fontSize: fontSize - 5, color: Colors.red),
            maxLines: 1,
            softWrap: false,
          ),
        ],
      ),
    );
  }

  Widget _totalsDayGrid(BuildContext context, int dayIndex) {
    const double cellH = 46;
    const double radius = 12.0;
    final bool hasSweets = dayIndex == 2 || dayIndex == 4;
    const double headerFont = 20;
    final double valueFont = hasSweets ? 22 : 26;

    final l = _sumSlotForDay(dayIndex, 0);
    final aWhole = _sumWholeSlotForDay(dayIndex, 1);
    final aHalf = _sumHalfSlotForDay(dayIndex, 1);
    final bWhole = _sumWholeSlotForDay(dayIndex, 2);
    final bHalf = _sumHalfSlotForDay(dayIndex, 2);
    final cWhole = _sumWholeSlotForDay(dayIndex, 3);
    final cHalf = _sumHalfSlotForDay(dayIndex, 3);
    final sweets = _sumSweetsForDay(dayIndex);

    String fmt(int v) => v == 0 ? '' : v.toString();

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color.fromRGBO(94, 94, 94, 1.0), width: 0.6),
        ),
        child: SizedBox(
          height: cellH * 2,
          width: double.infinity,
          child: Table(
            border: const TableBorder(
              verticalInside: BorderSide(color: Color.fromRGBO(94, 94, 94, 1.0), width: 0.6),
              horizontalInside: BorderSide(color: Color.fromRGBO(94, 94, 94, 1.0), width: 0.6),
            ),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                children: [
                  SizedBox(height: cellH, child: Center(child: Text('L', style: TextStyle(fontSize: headerFont)))),
                  SizedBox(height: cellH, child: Center(child: Text('A', style: TextStyle(fontSize: headerFont)))),
                  SizedBox(height: cellH, child: Center(child: Text('B', style: TextStyle(fontSize: headerFont)))),
                  SizedBox(height: cellH, child: Center(child: Text('C', style: TextStyle(fontSize: headerFont)))),
                  if (hasSweets)
                    SizedBox(height: cellH, child: Center(child: Text('S', style: TextStyle(fontSize: headerFont)))),
                ],
              ),
              TableRow(
                children: [
                  SizedBox(
                    height: cellH,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          fmt(l),
                          style: TextStyle(fontSize: valueFont, color: Theme.of(context).colorScheme.onSurface),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: cellH, child: Center(child: _wholeHalfText(context: context, whole: aWhole, half: aHalf, fontSize: valueFont))),
                  SizedBox(height: cellH, child: Center(child: _wholeHalfText(context: context, whole: bWhole, half: bHalf, fontSize: valueFont))),
                  SizedBox(height: cellH, child: Center(child: _wholeHalfText(context: context, whole: cWhole, half: cHalf, fontSize: valueFont))),
                  if (hasSweets)
                    SizedBox(
                      height: cellH,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            fmt(sweets),
                            style: TextStyle(fontSize: valueFont, color: Theme.of(context).colorScheme.onSurface),
                            maxLines: 1,
                            softWrap: false,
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

  Widget _totalsDaySlot(BuildContext context, int dayIndex) {
    final bool isVisible = selectedDayIndex == null || selectedDayIndex == dayIndex;
    return Expanded(
      child: isVisible
          ? Padding(
              padding: const EdgeInsets.only(left: 5, right: 5),
              child: _totalsDayGrid(context, dayIndex),
            )
          : const SizedBox(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Divider(height: 1),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(9, 0, 16, 0),
          child: SizedBox(
            height: 92,
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '(${people.length} fő)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '£${_formatMoney(_allPeopleTotalPrice())}',
                          style: const TextStyle(fontSize: 18),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ],
                  ),
                ),

                for (int d = 0; d < _dayCount; d++) _totalsDaySlot(context, d),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
