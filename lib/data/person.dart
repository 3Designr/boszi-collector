class Person {
  final int id;
  final String name;
  final String gender;
  final bool active;

  final String? address;
  final String? phone;

  // values (base: 5 days x 4 slots)
  final int monL, monA, monB, monC;
  final int tueL, tueA, tueB, tueC;
  final int wedL, wedA, wedB, wedC, wedS;
  final int thuL, thuA, thuB, thuC;
  final int friL, friA, friB, friC, friS;

  // split quantities for A/B/C (legacy qty+flag is still supported as fallback)
  final int monAFull, monBFull, monCFull;
  final int tueAFull, tueBFull, tueCFull;
  final int wedAFull, wedBFull, wedCFull;
  final int thuAFull, thuBFull, thuCFull;
  final int friAFull, friBFull, friCFull;

  final int monAHalfQty, monBHalfQty, monCHalfQty;
  final int tueAHalfQty, tueBHalfQty, tueCHalfQty;
  final int wedAHalfQty, wedBHalfQty, wedCHalfQty;
  final int thuAHalfQty, thuBHalfQty, thuCHalfQty;
  final int friAHalfQty, friBHalfQty, friCHalfQty;

  // half flags (A/B/C only; L never half)
  final bool monAHalf, monBHalf, monCHalf;
  final bool tueAHalf, tueBHalf, tueCHalf;
  final bool wedAHalf, wedBHalf, wedCHalf;
  final bool thuAHalf, thuBHalf, thuCHalf;
  final bool friAHalf, friBHalf, friCHalf;

  const Person({
    required this.id,
    required this.name,
    required this.gender,
    required this.active,
    required this.address,
    required this.phone,

    required this.monL,
    required this.monA,
    required this.monB,
    required this.monC,
    required this.tueL,
    required this.tueA,
    required this.tueB,
    required this.tueC,
    required this.wedL,
    required this.wedA,
    required this.wedB,
    required this.wedC,
    required this.wedS,
    required this.thuL,
    required this.thuA,
    required this.thuB,
    required this.thuC,
    required this.friL,
    required this.friA,
    required this.friB,
    required this.friC,
    required this.friS,

    required this.monAFull,
    required this.monBFull,
    required this.monCFull,
    required this.tueAFull,
    required this.tueBFull,
    required this.tueCFull,
    required this.wedAFull,
    required this.wedBFull,
    required this.wedCFull,
    required this.thuAFull,
    required this.thuBFull,
    required this.thuCFull,
    required this.friAFull,
    required this.friBFull,
    required this.friCFull,

    required this.monAHalfQty,
    required this.monBHalfQty,
    required this.monCHalfQty,
    required this.tueAHalfQty,
    required this.tueBHalfQty,
    required this.tueCHalfQty,
    required this.wedAHalfQty,
    required this.wedBHalfQty,
    required this.wedCHalfQty,
    required this.thuAHalfQty,
    required this.thuBHalfQty,
    required this.thuCHalfQty,
    required this.friAHalfQty,
    required this.friBHalfQty,
    required this.friCHalfQty,

    required this.monAHalf,
    required this.monBHalf,
    required this.monCHalf,
    required this.tueAHalf,
    required this.tueBHalf,
    required this.tueCHalf,
    required this.wedAHalf,
    required this.wedBHalf,
    required this.wedCHalf,
    required this.thuAHalf,
    required this.thuBHalf,
    required this.thuCHalf,
    required this.friAHalf,
    required this.friBHalf,
    required this.friCHalf,
  });

  factory Person.fromMap(Map<String, Object?> m) {
    int i(String k) => (m[k] as int?) ?? 0;
    bool b(String k) => ((m[k] as int?) ?? 0) == 1;

    int fullQty(String day, String menu) {
      final full = i('${day}_${menu}_full');
      final halfQty = i('${day}_${menu}_half_qty');
      if (full > 0 || halfQty > 0) return full;

      // Legacy fallback when split columns are empty.
      final base = i('${day}_${menu}');
      final isHalf = b('${day}_${menu}_half');
      return isHalf ? 0 : base;
    }

    int halfQty(String day, String menu) {
      final full = i('${day}_${menu}_full');
      final halfQty = i('${day}_${menu}_half_qty');
      if (full > 0 || halfQty > 0) return halfQty;

      // Legacy fallback when split columns are empty.
      final base = i('${day}_${menu}');
      final isHalf = b('${day}_${menu}_half');
      return isHalf ? base : 0;
    }

    final monAFull = fullQty('mon', 'a');
    final monBFull = fullQty('mon', 'b');
    final monCFull = fullQty('mon', 'c');
    final tueAFull = fullQty('tue', 'a');
    final tueBFull = fullQty('tue', 'b');
    final tueCFull = fullQty('tue', 'c');
    final wedAFull = fullQty('wed', 'a');
    final wedBFull = fullQty('wed', 'b');
    final wedCFull = fullQty('wed', 'c');
    final thuAFull = fullQty('thu', 'a');
    final thuBFull = fullQty('thu', 'b');
    final thuCFull = fullQty('thu', 'c');
    final friAFull = fullQty('fri', 'a');
    final friBFull = fullQty('fri', 'b');
    final friCFull = fullQty('fri', 'c');

    final monAHalfQty = halfQty('mon', 'a');
    final monBHalfQty = halfQty('mon', 'b');
    final monCHalfQty = halfQty('mon', 'c');
    final tueAHalfQty = halfQty('tue', 'a');
    final tueBHalfQty = halfQty('tue', 'b');
    final tueCHalfQty = halfQty('tue', 'c');
    final wedAHalfQty = halfQty('wed', 'a');
    final wedBHalfQty = halfQty('wed', 'b');
    final wedCHalfQty = halfQty('wed', 'c');
    final thuAHalfQty = halfQty('thu', 'a');
    final thuBHalfQty = halfQty('thu', 'b');
    final thuCHalfQty = halfQty('thu', 'c');
    final friAHalfQty = halfQty('fri', 'a');
    final friBHalfQty = halfQty('fri', 'b');
    final friCHalfQty = halfQty('fri', 'c');

    return Person(
      id: (m['id'] as int?) ?? 0,
      name: (m['name'] as String?) ?? '',
      gender: (m['gender'] as String?) ?? 'male',
      active: ((m['active'] as int?) ?? 1) == 1,

      address: m['address'] as String?,
      phone: m['phone'] as String?,

      monL: i('mon_l'),
      monA: monAFull + monAHalfQty,
      monB: monBFull + monBHalfQty,
      monC: monCFull + monCHalfQty,
      tueL: i('tue_l'),
      tueA: tueAFull + tueAHalfQty,
      tueB: tueBFull + tueBHalfQty,
      tueC: tueCFull + tueCHalfQty,
      wedL: i('wed_l'),
      wedA: wedAFull + wedAHalfQty,
      wedB: wedBFull + wedBHalfQty,
      wedC: wedCFull + wedCHalfQty,
      wedS: i('wed_s'),
      thuL: i('thu_l'),
      thuA: thuAFull + thuAHalfQty,
      thuB: thuBFull + thuBHalfQty,
      thuC: thuCFull + thuCHalfQty,
      friL: i('fri_l'),
      friA: friAFull + friAHalfQty,
      friB: friBFull + friBHalfQty,
      friC: friCFull + friCHalfQty,
      friS: i('fri_s'),

      monAFull: monAFull,
      monBFull: monBFull,
      monCFull: monCFull,
      tueAFull: tueAFull,
      tueBFull: tueBFull,
      tueCFull: tueCFull,
      wedAFull: wedAFull,
      wedBFull: wedBFull,
      wedCFull: wedCFull,
      thuAFull: thuAFull,
      thuBFull: thuBFull,
      thuCFull: thuCFull,
      friAFull: friAFull,
      friBFull: friBFull,
      friCFull: friCFull,

      monAHalfQty: monAHalfQty,
      monBHalfQty: monBHalfQty,
      monCHalfQty: monCHalfQty,
      tueAHalfQty: tueAHalfQty,
      tueBHalfQty: tueBHalfQty,
      tueCHalfQty: tueCHalfQty,
      wedAHalfQty: wedAHalfQty,
      wedBHalfQty: wedBHalfQty,
      wedCHalfQty: wedCHalfQty,
      thuAHalfQty: thuAHalfQty,
      thuBHalfQty: thuBHalfQty,
      thuCHalfQty: thuCHalfQty,
      friAHalfQty: friAHalfQty,
      friBHalfQty: friBHalfQty,
      friCHalfQty: friCHalfQty,

      monAHalf: monAHalfQty > 0,
      monBHalf: monBHalfQty > 0,
      monCHalf: monCHalfQty > 0,
      tueAHalf: tueAHalfQty > 0,
      tueBHalf: tueBHalfQty > 0,
      tueCHalf: tueCHalfQty > 0,
      wedAHalf: wedAHalfQty > 0,
      wedBHalf: wedBHalfQty > 0,
      wedCHalf: wedCHalfQty > 0,
      thuAHalf: thuAHalfQty > 0,
      thuBHalf: thuBHalfQty > 0,
      thuCHalf: thuCHalfQty > 0,
      friAHalf: friAHalfQty > 0,
      friBHalf: friBHalfQty > 0,
      friCHalf: friCHalfQty > 0,
    );
  }

  int getValue(int dayIndex, int slotIndex) {
    switch (dayIndex) {
      case 0:
        return [monL, monA, monB, monC][slotIndex];
      case 1:
        return [tueL, tueA, tueB, tueC][slotIndex];
      case 2:
        return [wedL, wedA, wedB, wedC][slotIndex];
      case 3:
        return [thuL, thuA, thuB, thuC][slotIndex];
      case 4:
        return [friL, friA, friB, friC][slotIndex];
      default:
        return 0;
    }
  }

  int getFullValue(int dayIndex, int slotIndex) {
    if (slotIndex == 0) return getValue(dayIndex, slotIndex);
    switch (dayIndex) {
      case 0:
        return [0, monAFull, monBFull, monCFull][slotIndex];
      case 1:
        return [0, tueAFull, tueBFull, tueCFull][slotIndex];
      case 2:
        return [0, wedAFull, wedBFull, wedCFull][slotIndex];
      case 3:
        return [0, thuAFull, thuBFull, thuCFull][slotIndex];
      case 4:
        return [0, friAFull, friBFull, friCFull][slotIndex];
      default:
        return 0;
    }
  }

  int getHalfQty(int dayIndex, int slotIndex) {
    if (slotIndex == 0) return 0;
    switch (dayIndex) {
      case 0:
        return [0, monAHalfQty, monBHalfQty, monCHalfQty][slotIndex];
      case 1:
        return [0, tueAHalfQty, tueBHalfQty, tueCHalfQty][slotIndex];
      case 2:
        return [0, wedAHalfQty, wedBHalfQty, wedCHalfQty][slotIndex];
      case 3:
        return [0, thuAHalfQty, thuBHalfQty, thuCHalfQty][slotIndex];
      case 4:
        return [0, friAHalfQty, friBHalfQty, friCHalfQty][slotIndex];
      default:
        return 0;
    }
  }

  bool isHalf(int dayIndex, int slotIndex) {
    if (slotIndex == 0) return false; // L never half

    // Treat as pure half only when there are half portions and no full portions.
    return getHalfQty(dayIndex, slotIndex) > 0 &&
        getFullValue(dayIndex, slotIndex) == 0;
  }

  int getSweets(int dayIndex) {
    switch (dayIndex) {
      case 2:
        return wedS;
      case 4:
        return friS;
      default:
        return 0;
    }
  }

  /// Effective value shown to the user:
  /// if half-flag ON (A/B/C), use value * 0.5
  double getEffectiveValue(int dayIndex, int slotIndex) {
    if (slotIndex == 0) {
      return getValue(dayIndex, slotIndex).toDouble();
    }
    final full = getFullValue(dayIndex, slotIndex).toDouble();
    final half = getHalfQty(dayIndex, slotIndex).toDouble();
    return full + (half * 0.5);
  }

  // ✅ ADDED THIS NEW METHOD
  bool hasOrderOnDay(int dayIndex) {
    for (int slot = 0; slot < 4; slot++) {
      if (getValue(dayIndex, slot) > 0) {
        return true; // Found an order, no need to check further
      }
    }
    if (getSweets(dayIndex) > 0) {
      return true;
    }
    return false; // No orders found for this day
  }
}
