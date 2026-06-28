import 'package:flutter/material.dart';

import '../../data/person.dart';
import 'day_value_grid.dart';

import '../../../services/brother_printer_service.dart';
import '../../../services/label_renderer.dart';

class PersonRowCard extends StatelessWidget {
  const PersonRowCard({
    super.key,
    required this.person,
    required this.editMode,
    required this.selectedDayIndex,
    required this.onEdit,
    required this.serialNumber,
  });

  final Person person;
  final bool editMode;
  final int? selectedDayIndex; // null = all days visible
  final void Function(Person person) onEdit;
  final int serialNumber;

  static const _dayCount = 5;

  // ✅ PRICES
  static const int _priceL = 3;
  static const int _priceABC = 7;
  static const int _priceHalf = 5;
  static const double _priceSweets = 2.5;

  // ✅ DELIVERY FEE
  static const int _deliveryFee = 1;

  static const String _printerIp = '192.168.0.123';

  // ✅ Logo for label
  static const String? _logoAssetPath = 'assets/boszi_printer_logo.png';

  // ✅ Which DK roll to use:
  // - '22205' = black roll (DK-22205)
  // - '22251' = red/black roll (DK-22251)
  //
  // Later you can load this from settings (SQLite/AppDb) instead of hardcoding.
  static const String _dkRoll = '22251';

  // ✅ HU weekday labels for printing
  static const List<String> _huDays = [
    'Hétfő',
    'Kedd',
    'Szerda',
    'Csütörtök',
    'Péntek',
  ];

  bool _isDayVisible(int index) =>
      selectedDayIndex == null || selectedDayIndex == index;

  bool _hasAnyOrderForDay(Person p, int dayIndex) {
    return p.hasOrderOnDay(dayIndex);
  }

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

    if (_hasAnyOrderForDay(p, dayIndex)) {
      sum += _deliveryFee;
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

  String _formatMoney(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }

  int _clampDayIndex(int idx) => idx.clamp(0, _dayCount - 1);

  /// Build label lines for the currently selected day (filter).
  /// If no day selected, build weekly totals (fallback).
  ///
  /// Hungarian labels + Half portion rendering:
  /// - Soup => "Leves: N"
  /// - A/B/C => "A menü: N" (full) OR "A menü: Fél" (half)
  List<String> _buildOrderLines(Person p) {
    int leves = 0;

    int aFull = 0;
    int bFull = 0;
    int cFull = 0;
    int aHalfQty = 0;
    int bHalfQty = 0;
    int cHalfQty = 0;
    int sweetsQty = 0;

    if (selectedDayIndex != null) {
      final d = _clampDayIndex(selectedDayIndex!);

      leves = p.getValue(d, 0);

      aFull = p.getFullValue(d, 1);
      bFull = p.getFullValue(d, 2);
      cFull = p.getFullValue(d, 3);
      aHalfQty = p.getHalfQty(d, 1);
      bHalfQty = p.getHalfQty(d, 2);
      cHalfQty = p.getHalfQty(d, 3);
      sweetsQty = p.getSweets(d);
    } else {
      // Fallback: totals across the week
      // Note: if half appears on ANY day, we treat the label as "Fél"
      // because mixed full+half doesn't have a single perfect representation.
      // If you want a strict breakdown later, we can print "1 + Fél" etc.
      for (int d = 0; d < _dayCount; d++) {
        leves += p.getValue(d, 0);

        aFull += p.getFullValue(d, 1);
        bFull += p.getFullValue(d, 2);
        cFull += p.getFullValue(d, 3);
        aHalfQty += p.getHalfQty(d, 1);
        bHalfQty += p.getHalfQty(d, 2);
        cHalfQty += p.getHalfQty(d, 3);
        sweetsQty += p.getSweets(d);
      }
    }

    final lines = <String>[];

    if (leves > 0) {
      lines.add('Leves: $leves');
    }

    void addMenuLine(String label, int fullQty, int halfQty) {
      if (fullQty <= 0 && halfQty <= 0) return;
      if (fullQty > 0 && halfQty > 0) {
        lines.add('$label: $fullQty + $halfQty Fél');
        return;
      }
      if (halfQty > 0) {
        lines.add('$label: $halfQty Fél');
        return;
      }
      lines.add('$label: $fullQty');
    }

    addMenuLine('A menü', aFull, aHalfQty);
    addMenuLine('B menü', bFull, bHalfQty);
    addMenuLine('C menü', cFull, cHalfQty);
    if (sweetsQty > 0) {
      lines.add('Süti: $sweetsQty');
    }

    if (lines.isEmpty) {
      lines.add('Nincs tétel');
    }

    return lines;
  }

  Future<void> _printLabel(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    final name = person.name.trim();
    if (name.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Név hiányzik — nem tudok címkét nyomtatni.'),
        ),
      );
      return;
    }

    final lines = _buildOrderLines(person);

    // ✅ Day label goes UNDER separator (only when a day is selected)
    final String? dayLabel = (selectedDayIndex == null)
        ? null
        : _huDays[_clampDayIndex(selectedDayIndex!)];

    try {
      // Order matters: set IP -> set roll -> render -> print
      await BrotherPrinterService.instance.setPrinterIp(_printerIp);

      // Tell native which DK roll is loaded (22205 black / 22251 red-black)
      await BrotherPrinterService.instance.setLabelType(_dkRoll);

      final png = await LabelRenderer.renderPng(
        name: name,
        dayLabel: dayLabel,
        lines: lines,
        logoAssetPath: _logoAssetPath,
      );

      await BrotherPrinterService.instance.printPng(png);

      if (!context.mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Címke nyomtatva.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Nyomtatási hiba: $e')),
      );
    }
  }

  Widget _avatarFor(Person person) {
    final assetPath = person.gender == 'female'
        ? 'assets/avatars/female.webp'
        : 'assets/avatars/male.webp';

    final int cacheSize = (36 * 2 * 2.0).round();

    return CircleAvatar(
      radius: 36,
      backgroundColor: Colors.transparent,
      backgroundImage: ResizeImage(
        AssetImage(assetPath),
        width: cacheSize,
        height: cacheSize,
      ),
    );
  }

  Widget _dayGridSlot(Person p, int dayIndex) {
    return Expanded(
      child: _isDayVisible(dayIndex)
          ? Padding(
              padding: const EdgeInsets.only(
                left: 5,
                right: 5,
                top: 0,
                bottom: 20,
              ),
              child: DayValueGrid(person: p, dayIndex: dayIndex),
            )
          : const SizedBox(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double personColW = 80;

    final double totalPrice = selectedDayIndex == null
        ? _weekPrice(person)
        : _dayPrice(person, _clampDayIndex(selectedDayIndex!));

    final nameText = Text(
      person.name,
      maxLines: 1,
      softWrap: false,
      textAlign: TextAlign.center,
      overflow: TextOverflow.visible,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.1,
      ),
    );

    return Card(
      child: Stack(
        children: [
          Positioned(
            top: 6,
            left: 8,
            child: Text(
              '$serialNumber.',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Positioned(
            top: 6,
            left: 35,
            child: Text(
              '£${_formatMoney(totalPrice)}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            child: SizedBox(
              height: 130,
              child: Row(
                children: [
                  SizedBox(
                    width: personColW,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: 35,
                          child: InkWell(
                            onTap: () async {
                              if (editMode) {
                                onEdit(person);
                              } else {
                                await _printLabel(context);
                              }
                            },
                            customBorder: const CircleBorder(),
                            child: _avatarFor(person),
                          ),
                        ),
                        Positioned(
                          bottom: 5,
                          left: 5,
                          right: 0,
                          child: nameText,
                        ),
                      ],
                    ),
                  ),
                  for (int d = 0; d < _dayCount; d++) _dayGridSlot(person, d),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}