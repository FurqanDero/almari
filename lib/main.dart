import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

class Medicine {
  const Medicine(this.name, this.expiry, this.quantity, this.person);
  final String name, expiry, person;
  final int quantity;
}

const medicines = [
  Medicine('Panadol', '03/2027', 10, 'Ammi'),
  Medicine('Brufen', '01/2027', 4, 'Abbu'),
  Medicine('ORS', '08/2028', 6, 'Everyone'),
];

void open(BuildContext context, Widget screen) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Almari'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => open(context, const SettingsScreen()),
          ),
        ],
      ),
      body: ListView(
        children: [
          for (final m in medicines)
            ListTile(
              title: Text(m.name),
              subtitle: Text('Expires ${m.expiry}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => open(context, DetailsScreen(medicine: m)),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => open(context, const FormScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.medicine});
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(medicine.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Expires: ${medicine.expiry}'),
          Text('Quantity: ${medicine.quantity}'),
          Text('For: ${medicine.person}'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => open(context, FormScreen(medicine: medicine)),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}

class FormScreen extends StatelessWidget {
  const FormScreen({super.key, this.medicine});
  final Medicine? medicine;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(medicine == null ? 'Add medicine' : 'Edit medicine'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            initialValue: medicine?.name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          TextFormField(
            initialValue: medicine?.expiry,
            decoration: const InputDecoration(labelText: 'Expiry (MM/YYYY)'),
          ),
          TextFormField(
            initialValue: medicine?.quantity.toString(),
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Quantity'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Save'),
          ),
        ],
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
      body: ListView(
        children: const [
          ListTile(title: Text('Remind me'), subtitle: Text('30 days before')),
          ListTile(title: Text('Reminder time'), subtitle: Text('9:00 AM')),
        ],
      ),
    );
  }
}