import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/people_repository.dart';
import '../../data/person.dart';

class EditPersonOrdersDialog {
  static const _dayHu = ['Hétfő', 'Kedd', 'Szerda', 'Csütörtök', 'Péntek'];
  static const _slots = ['L', 'A', 'B', 'C'];
  static const _dayKey = ['mon', 'tue', 'wed', 'thu', 'fri'];
  static const _sweetsDays = {2, 4}; // Szerda, Péntek

  static List<String> _slotsForDay(int dayIndex) {
    if (_sweetsDays.contains(dayIndex)) {
      return [..._slots, 'S'];
    }
    return _slots;
  }

  static int _slotValue(Person person, int dayIndex, String slot) {
    switch (slot) {
      case 'L':
        return person.getValue(dayIndex, 0);
      case 'A':
        return person.getFullValue(dayIndex, 1);
      case 'B':
        return person.getFullValue(dayIndex, 2);
      case 'C':
        return person.getFullValue(dayIndex, 3);
      case 'S':
        return person.getSweets(dayIndex);
      default:
        return 0;
    }
  }

  static int _halfValue(Person person, int dayIndex, String slot) {
    switch (slot) {
      case 'A':
        return person.getHalfQty(dayIndex, 1);
      case 'B':
        return person.getHalfQty(dayIndex, 2);
      case 'C':
        return person.getHalfQty(dayIndex, 3);
      default:
        return 0;
    }
  }

  static Future<void> show({
    required BuildContext context,
    required Person person,
    required VoidCallback onSaved,
  }) async {
    final values = List.generate(
      5,
      (d) => {
        for (final slot in _slotsForDay(d)) slot: _slotValue(person, d, slot),
      },
    );
    final halfValues = List.generate(
      5,
      (d) => {
        'A': _halfValue(person, d, 'A'),
        'B': _halfValue(person, d, 'B'),
        'C': _halfValue(person, d, 'C'),
      },
    );

    void playTick() => SystemSound.play(SystemSoundType.click);

    int clamp(int v) => v < 0 ? 0 : (v > 10 ? 10 : v);

    void resetAll(StateSetter setLocal) {
      setLocal(() {
        for (var d = 0; d < 5; d++) {
          for (final slot in _slotsForDay(d)) {
            values[d][slot] = 0;
          }
          for (final slot in const ['A', 'B', 'C']) {
            halfValues[d][slot] = 0;
          }
        }
      });
    }

    // 🔧 LAYOUT SETTINGS
    const EdgeInsets boxPadding = EdgeInsets.symmetric(horizontal: 4, vertical: 2);
    const double colW = 46;
    const double arrowSize = 42;
    const double arrowBtnW = 44;
    const double arrowBtnH = 44;
    const double numberFont = 24;
    const double labelFont = 13;
    const double dayTitleFont = 22;
    const double gapAfterTitle = 6;
    const double gapBetweenBoxAndHalfRow = 8;
    const double dialogInset = 8;

    double dayBoxWidth(int dayIndex) {
      return _sweetsDays.contains(dayIndex) ? 260 : 220;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            Widget qtyStepper({
              required String label,
              required int value,
              required VoidCallback? onInc,
              required VoidCallback? onDec,
            }) {
              return SizedBox(
                width: colW,
                child: Column(
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: labelFont,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_up),
                      iconSize: arrowSize,
                      constraints: const BoxConstraints.tightFor(
                        width: arrowBtnW,
                        height: arrowBtnH,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: onInc,
                    ),
                    Text(
                      '$value',
                      style: const TextStyle(
                        fontSize: numberFont,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_down),
                      iconSize: arrowSize,
                      constraints: const BoxConstraints.tightFor(
                        width: arrowBtnW,
                        height: arrowBtnH,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: onDec,
                    ),
                  ],
                ),
              );
            }

            Widget outsideHalfRow(int dayIndex) {
              const halfSlots = ['A', 'B', 'C'];

              return Container(
                width: dayBoxWidth(dayIndex),
                padding: boxPadding,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final slot in halfSlots)
                      qtyStepper(
                        label: slot,
                        value: halfValues[dayIndex][slot] ?? 0,
                        onInc: () {
                          playTick();
                          setLocal(() {
                            final v = halfValues[dayIndex][slot] ?? 0;
                            halfValues[dayIndex][slot] = clamp(v + 1);
                          });
                        },
                        onDec: () {
                          playTick();
                          setLocal(() {
                            final v = halfValues[dayIndex][slot] ?? 0;
                            halfValues[dayIndex][slot] = clamp(v - 1);
                          });
                        },
                      ),
                  ],
                ),
              );
            }

            Widget dayBox(int dayIndex) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: dayBoxWidth(dayIndex),
                    padding: boxPadding,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _dayHu[dayIndex],
                          style: const TextStyle(
                            fontSize: dayTitleFont,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: gapAfterTitle),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _slotsForDay(dayIndex).map((slot) {
                              final v = values[dayIndex][slot] ?? 0;
                              return qtyStepper(
                                label: slot,
                                value: v,
                                onInc: () {
                                  playTick();
                                  setLocal(() {
                                    values[dayIndex][slot] = clamp(v + 1);
                                  });
                                },
                                onDec: () {
                                  playTick();
                                  setLocal(() {
                                    values[dayIndex][slot] = clamp(v - 1);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: gapBetweenBoxAndHalfRow),
                  outsideHalfRow(dayIndex),
                ],
              );
            }

            return AlertDialog(
              insetPadding: const EdgeInsets.all(dialogInset),
              title: Text('Szerkesztés: ${person.name}'),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.96,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      5,
                      (i) => Padding(
                        padding: EdgeInsets.only(right: i == 4 ? 0 : 6),
                        child: dayBox(i),
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => resetAll(setLocal),
                  child: const Text('Reset (0)'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Mégse'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final map = <String, int>{
                      for (int d = 0; d < 5; d++)
                        for (final slot in _slotsForDay(d))
                          '${_dayKey[d]}_${slot.toLowerCase()}':
                              (slot == 'A' || slot == 'B' || slot == 'C')
                                  ? (values[d][slot] ?? 0) + (halfValues[d][slot] ?? 0)
                                  : (values[d][slot] ?? 0),
                      for (int d = 0; d < 5; d++)
                        for (final slot in const ['A', 'B', 'C'])
                          '${_dayKey[d]}_${slot.toLowerCase()}_full': values[d][slot] ?? 0,
                      for (int d = 0; d < 5; d++)
                        for (final slot in const ['A', 'B', 'C'])
                          '${_dayKey[d]}_${slot.toLowerCase()}_half_qty': halfValues[d][slot] ?? 0,
                      for (int d = 0; d < 5; d++)
                        for (final slot in const ['A', 'B', 'C'])
                          '${_dayKey[d]}_${slot.toLowerCase()}_half':
                              ((halfValues[d][slot] ?? 0) > 0 && (values[d][slot] ?? 0) == 0) ? 1 : 0,
                    };

                    await PeopleRepository.instance.updateOrderValues(
                      personId: person.id,
                      values: map,
                    );

                    Navigator.of(context).pop();
                    onSaved();
                  },
                  child: const Text('Mentés'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
