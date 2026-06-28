import 'package:flutter/material.dart';
// ✅ 1. IMPORT THE NEW PACKAGE
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../data/people_repository.dart';
import '../data/person.dart';
import 'app_drawer.dart';
import '../main.dart';
import 'dialogs/edit_person_orders_dialog.dart';
import 'widgets/home_top_bar.dart';
import 'widgets/day_selector_row.dart';
import 'widgets/person_row_card.dart';
import 'widgets/totals_summary_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Person>> _peopleFuture;

  // ✅ 2. REPLACE ScrollController with these two controllers
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();

  int? _selectedDayIndex;
  bool _editMode = false;

  @override
  void initState() {
    super.initState();
    _peopleFuture = PeopleRepository.instance.getAllPeople();
  }

  // No dispose() needed for these controllers

  // This is now only used by the manual refresh button
  Future<void> _reload() async {
    setState(() {
      _peopleFuture = PeopleRepository.instance.getAllPeople();
    });
  }

  // ✅ 3. CREATE A NEW METHOD TO HANDLE RELOADING AND SCROLLING
  Future<void> _reloadAndScroll(int index) async {
    // Trigger the FutureBuilder to re-fetch and rebuild
    setState(() {
      _peopleFuture = PeopleRepository.instance.getAllPeople();
    });

    // Wait for the data-fetching Future to complete
    await _peopleFuture;

    // After the data is loaded and the list is rebuilt, scroll to the correct index.
    // A minimal delay ensures the list has been fully rendered by the framework.
    Future.delayed(const Duration(milliseconds: 50), () {
      if (_itemScrollController.isAttached) {
        _itemScrollController.scrollTo(
          index: index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _selectAllDays() => setState(() => _selectedDayIndex = null);
  void _selectDay(int index) => setState(() => _selectedDayIndex = index);
  void _toggleEditMode() => setState(() => _editMode = !_editMode);

  // ✅ 4. MODIFY _openEditPopup TO PASS THE INDEX
  // The 'person' object is passed directly from the list builder.
  Future<void> _openEditPopup(Person person, int index) async {
    await EditPersonOrdersDialog.show(
      context: context,
      person: person,
      // The onSaved callback now calls our new method with the index
      onSaved: () => _reloadAndScroll(index),
    );
  }

  // ⭐ START OF NEW CODE: HUNGARIAN SORTING LOGIC ⭐

  /// Creates a sortable key for a Hungarian name.
  /// It replaces accented characters with their base letter followed by a number
  /// to enforce the correct a, á, e, é, etc., order.
  String _getHungarianSortKey(String name) {
    // Normalize to lowercase first
    String lowerCaseName = name.toLowerCase();

    // This map defines the replacement rule. 'a' becomes 'a1', 'á' becomes 'a2'.
    // This way, 'a1' (a) comes before 'a2' (á) in a standard sort.
    const Map<String, String> replacements = {
      'á': 'a2', 'é': 'e2', 'í': 'i2', 'ó': 'o2',
      'ö': 'o3', 'ő': 'o4', 'ú': 'u2', 'ü': 'u3',
      'ű': 'u4',
      // We also define the base characters to ensure they come first.
      'a': 'a1', 'e': 'e1', 'i': 'i1', 'o': 'o1', 'u': 'u1',
    };

    // Use a StringBuffer for efficient string building.
    final buffer = StringBuffer();
    for (int i = 0; i < lowerCaseName.length; i++) {
      final char = lowerCaseName[i];
      // If the character has a special rule, use it. Otherwise, use the character itself.
      buffer.write(replacements[char] ?? char);
    }
    return buffer.toString();
  }
  // ⭐ END OF NEW CODE ⭐


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: Routes.home),
      body: SafeArea(
        child: FutureBuilder<List<Person>>(
          future: _peopleFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !_itemScrollController.isAttached) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Hiba: ${snapshot.error}'));
            }

            final allPeople = snapshot.data ?? const <Person>[];
            var people = allPeople.where((p) => p.active).toList();
            if (_selectedDayIndex != null) {
              people = people.where((p) => p.hasOrderOnDay(_selectedDayIndex!)).toList();
            }

            // ⭐ USE THE NEW SORTING LOGIC HERE ⭐
            people.sort((a, b) {
              final keyA = _getHungarianSortKey(a.name);
              final keyB = _getHungarianSortKey(b.name);
              return keyA.compareTo(keyB);
            });

            return Column(
              children: [
                HomeTopBar(
                  editMode: _editMode,
                  onOpenMenu: () => Scaffold.of(context).openDrawer(),
                  onToggleEditMode: _toggleEditMode,
                  onRefresh: _reload, // Manual refresh still uses the simple reload
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DaySelectorRow(
                    selectedDayIndex: _selectedDayIndex,
                    onSelectAll: _selectAllDays,
                    onSelectDay: _selectDay,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 1),
                ),
                Expanded(
                  child: people.isEmpty
                      ? const Center(child: Text('Nincs aktív személy.'))
                  // ✅ 5. REPLACE ListView.separated WITH ScrollablePositionedList.separated
                      : ScrollablePositionedList.separated(
                    itemScrollController: _itemScrollController,
                    itemPositionsListener: _itemPositionsListener,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: people.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final p = people[index];
                      return PersonRowCard(
                        person: p,
                        editMode: _editMode,
                        selectedDayIndex: _selectedDayIndex,
                        // ✅ 6. UPDATE onEdit CALLBACK TO PASS THE INDEX
                        // Note: This requires a small change in PersonRowCard's onEdit parameter
                        onEdit: (person) => _openEditPopup(person, index),
                        serialNumber: index + 1,
                      );
                    },
                  ),
                ),
                TotalsSummaryBar(
                  people: people,
                  selectedDayIndex: _selectedDayIndex,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
