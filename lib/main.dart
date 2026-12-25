import 'package:material_ui/material_ui.dart';

import 'data/medicine_database.dart';
import 'models/medicine.dart';
import 'models/status.dart';
import 'services/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Reminders.init();
  runApp(const MaterialApp(home: Home()));
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Medicine> medicines = [];
  String search = '';

  @override
  void initState() {
    super.initState();
    load();
    Reminders.askPermission();
  }

  Future<void> load() async {
    final list = await MedicineDatabase.all();
    if (mounted) setState(() => medicines = list);
  }

  Future<void> open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    await load();
  }

  @override
  Widget build(BuildContext context) {
    final shown = medicines
        .where((m) => m.name.toLowerCase().contains(search.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Almari'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => open(const SettingsScreen()),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => search = v.trim()),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No medicines found.'))
                : ListView(
                    children: [
                      for (final m in shown)
                        ListTile(
                          title: Text(m.name),
                          subtitle: Text([
                            'Expires ${m.expiry}',
                            ...statusOf(m, DateTime.now()),
                          ].join(' • ')),
                          trailing: Text('${m.quantity} ${m.unit}'),
                          tileColor: statusOf(m, DateTime.now()).isEmpty
                              ? null
                              : Colors.orange.withValues(alpha: 0.15),
                          onTap: () => open(DetailsScreen(medicine: m)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => open(const FormScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.medicine});
  final Medicine medicine;

  Future<void> edit(BuildContext context) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(medicine: medicine)),
    );
    if (saved == true && context.mounted) Navigator.pop(context);
  }

  Future<void> remove(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Delete ${medicine.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await MedicineDatabase.delete(medicine.id!);
    await Reminders.cancel(medicine.id!);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(medicine.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Expires: ${medicine.expiry}'),
          Text('Quantity: ${medicine.quantity} ${medicine.unit}'),
          Text('Low stock at: ${medicine.lowStockAt}'),
          Text('For: ${medicine.person}'),
          Text('Notes: ${medicine.notes}'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => edit(context),
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () => remove(context),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.medicine});
  final Medicine? medicine;
  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final formKey = GlobalKey<FormState>();
  late final old = widget.medicine;
  late final name = TextEditingController(text: old?.name);
  late final expiry = TextEditingController(text: old?.expiry);
  late final quantity = TextEditingController(text: old?.quantity.toString());
  late final unit = TextEditingController(text: old?.unit ?? 'tablets');
  late final low = TextEditingController(text: old?.lowStockAt.toString() ?? '2');
  late final person = TextEditingController(text: old?.person);
  late final notes = TextEditingController(text: old?.notes);

  @override
  void dispose() {
    for (final c in [name, expiry, quantity, unit, low, person, notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(expiry.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) expiry.text = date.toIso8601String().substring(0, 10);
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
        final medicine = Medicine(
      id: old?.id,
      name: name.text.trim(),
      expiry: expiry.text,
      quantity: double.parse(quantity.text),
      unit: unit.text.trim(),
      lowStockAt: double.parse(low.text),
      person: person.text.trim(),
      notes: notes.text.trim(),
    );
    final id = await MedicineDatabase.save(medicine);
    await Reminders.update(medicine, id);
    if (mounted) Navigator.pop(context, true);
  }

  Widget field(TextEditingController c, String label,
      {String? Function(String?)? check, VoidCallback? onTap}) {
    return TextFormField(
      controller: c,
      validator: check,
      onTap: onTap,
      readOnly: onTap != null,
      decoration: InputDecoration(labelText: label),
    );
  }

  String? number(String? v) {
    final n = double.tryParse(v ?? '');
    return n == null || n < 0 ? 'Enter 0 or more' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(old == null ? 'Add medicine' : 'Edit medicine'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              field(name, 'Name',
                  check: (v) => v!.trim().isEmpty ? 'Enter a name' : null),
              field(expiry, 'Expiry date',
                  onTap: pickDate,
                  check: (v) => v!.isEmpty ? 'Pick a date' : null),
              field(quantity, 'Quantity', check: number),
              field(unit, 'Unit'),
              field(low, 'Low stock at', check: number),
              field(person, 'For whom'),
              field(notes, 'Notes'),
              const SizedBox(height: 16),
              FilledButton(onPressed: save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
            body: const Center(
        child: FilledButton(
          onPressed: Reminders.test,
          child: Text('Test reminder in 1 minute'),
        ),
      ),
    );
  }
}