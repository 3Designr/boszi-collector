import 'package:flutter/material.dart';
import '../data/people_repository.dart';
import '../data/person.dart';
import 'app_drawer.dart';
import '../main.dart';

enum PeopleFilter { active, inactive }

class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _newNameController = TextEditingController();
  late Future<List<Person>> _peopleFuture;

  PeopleFilter _filter = PeopleFilter.active;

  @override
  void initState() {
    super.initState();
    _peopleFuture = PeopleRepository.instance.getAllPeople();
  }

  @override
  void dispose() {
    _newNameController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _peopleFuture = PeopleRepository.instance.getAllPeople();
    });
  }

  Future<void> _add() async {
    final name = _newNameController.text.trim();
    if (name.isEmpty) return;

    try {
      await PeopleRepository.instance.addPerson(name);
      _newNameController.clear();
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hozzáadva: $name')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nem sikerült hozzáadni: $e')),
      );
    }
  }

  Future<void> _delete(Person person) async {
    await PeopleRepository.instance.deletePerson(person.id);
    await _reload();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Törölve: ${person.name}')),
    );
  }

  Future<void> _openEditDialog(Person person) async {
    final nameCtrl = TextEditingController(text: person.name);
    final addressCtrl = TextEditingController(text: person.address ?? '');
    final phoneCtrl = TextEditingController(text: person.phone ?? '');

    bool isActive = person.active;
    String gender = person.gender; // 'male'|'female'

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              scrollable: true,
              title: const Text('Személy adatainak szerkesztése'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Név'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(labelText: 'Cím'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Telefonszám'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),

                    // ✅ Gender selection
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Nem',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'female',
                              label: Text('Nő'),
                            ),
                            ButtonSegment(
                              value: 'male',
                              label: Text('Férfi'),
                            ),
                          ],
                          selected: {gender},
                          onSelectionChanged: (set) {
                            setStateDialog(() {
                              gender = set.first;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: isActive,
                            onChanged: (v) {
                              setStateDialog(() {
                                isActive = v ?? true;
                              });
                            },
                          ),
                          const Text('Aktív'),
                        ],
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Mégse'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () async {
                              await PeopleRepository.instance.updatePerson(
                                id: person.id,
                                name: nameCtrl.text,
                                address: addressCtrl.text,
                                phone: phoneCtrl.text,
                                active: isActive,
                                gender: gender,
                              );
                              Navigator.pop(dialogContext);
                              await _reload();
                            },
                            child: const Text('Mentés'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<Person> _applyFilter(List<Person> all) {
    final wantActive = _filter == PeopleFilter.active;
    return all.where((p) => p.active == wantActive).toList();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        drawer: const AppDrawer(currentRoute: Routes.people),
        appBar: AppBar(
          title: const Text('Személyek — Nevek kezelése'),
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Frissítés',
              onPressed: _reload,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Új név hozzáadása',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _newNameController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _add(),
                          decoration: const InputDecoration(
                            labelText: 'Név',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _add,
                            child: const Text('Hozzáadás'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Szerkesztéshez kattints a név sorára (cím, telefon, nem, aktív).',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 6,
                child: FutureBuilder<List<Person>>(
                  future: _peopleFuture,
                  builder: (context, snapshot) {
                    final all = snapshot.data ?? [];
                    final filtered = _applyFilter(all);

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Hiba: ${snapshot.error}'));
                    }

                    return Card(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SegmentedButton<PeopleFilter>(
                                    segments: const [
                                      ButtonSegment(
                                        value: PeopleFilter.active,
                                        label: Text('Aktívak'),
                                      ),
                                      ButtonSegment(
                                        value: PeopleFilter.inactive,
                                        label: Text('Inaktívak'),
                                      ),
                                    ],
                                    selected: {_filter},
                                    onSelectionChanged: (set) {
                                      setState(() {
                                        _filter = set.first;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: filtered.isEmpty
                                ? Center(
                              child: Text(
                                _filter == PeopleFilter.active
                                    ? 'Nincs aktív személy.'
                                    : 'Nincs inaktív személy.',
                              ),
                            )
                                : ListView.separated(
                              padding: const EdgeInsets.all(12),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final p = filtered[i];
                                final genderHu = p.gender == 'male' ? 'Férfi' : 'Nő';
                                return Card(
                                  child: ListTile(
                                    leading: Icon(
                                      p.active
                                          ? Icons.check_circle_outline
                                          : Icons.remove_circle_outline,
                                    ),
                                    title: Text(p.name),
                                    subtitle: Text('Azonosító: ${p.id} • $genderHu'),
                                    trailing: IconButton(
                                      tooltip: 'Törlés',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _delete(p),
                                    ),
                                    onTap: () => _openEditDialog(p),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
