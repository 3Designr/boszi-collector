import 'package:flutter/material.dart';
import '../data/app_db.dart'; // ✅ IMPORT YOUR DATABASE
import 'app_drawer.dart';
import '../main.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  // Lists for UI generation
  final List<String> weekdays = ['Hétfő', 'Kedd', 'Szerda', 'Csütörtök', 'Péntek'];
  final List<String> menuItems = ['Leves:', 'A menü', 'B menü', 'C menü'];

  // State variable to hold the menu data.
  Map<String, String> _weeklyMenu = {};
  // State variable to track which specific item is being edited.
  String? _editingKey;
  // Controller for the active text field.
  final TextEditingController _textController = TextEditingController();

  // A reference to your database instance
  final _db = AppDb.instance;

  @override
  void initState() {
    super.initState();
    // Load the saved menu data when the page opens.
    _loadMenu();
  }

  // --- Database Methods (using your AppDb) ---

  String _generateDbKey(String day, String menu) {
    return '$day-$menu';
  }

  Future<void> _loadMenu() async {
    final loadedMenu = await _db.getAllMenuItems();
    if (mounted) { // Check if the widget is still in the tree
      setState(() {
        _weeklyMenu = loadedMenu;
      });
    }
  }

  Future<void> _saveMenuItem(String key, String value) async {
    await _db.setMenuItem(key, value);
    setState(() {
      _weeklyMenu[key] = value;
      _stopEditing();
    });
  }

  // --- UI State Methods ---

  void _startEditing(String key, String currentValue) {
    setState(() {
      _editingKey = key;
      _textController.text = currentValue;
    });
  }

  void _stopEditing() {
    setState(() {
      _editingKey = null;
      _textController.clear();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: Routes.menu),
      appBar: AppBar(
        title: const Text('Menü'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        itemCount: weekdays.length,
        itemBuilder: (context, index) {
          return _buildDayMenuCard(weekdays[index]);
        },
      ),
    );
  }

  Widget _buildDayMenuCard(String dayName) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                dayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
            ),
            const Divider(height: 30),
            Column(
              children: menuItems.map((menuItem) {
                final key = _generateDbKey(dayName, menuItem);
                final currentValue = _weeklyMenu[key] ?? '';
                final isEditing = _editingKey == key;
                return _buildMenuItemRow(key, menuItem, currentValue, isEditing);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItemRow(String key, String label, String value, bool isEditing) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: isEditing
                ? // --- EDITING STATE ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    autofocus: true,
                    decoration: const InputDecoration(isDense: true),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () => _saveMenuItem(key, _textController.text),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: _stopEditing,
                ),
              ],
            )
                : // --- VIEWING STATE ---
            Row(
              children: [
                Expanded(
                  child: Text(
                    value.isEmpty ? '...' : value,
                    style: TextStyle(
                      fontSize: 16,
                      color: value.isEmpty ? Colors.grey : null,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _startEditing(key, value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
