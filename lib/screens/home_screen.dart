import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/medicine_provider.dart';
import 'add_medicine_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    final items = provider.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Reminder'),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'No medicines yet. Tap + to add one.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 0),
              itemBuilder: (context, index) {
                final m = items[index];
                return ListTile(
                  title: Text(m.name),
                  subtitle: Text('${m.dose} • ${m.timeLabel}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.orange),
                    onPressed: () => provider.removeMedicine(m),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddMedicineScreen()),
          );
        },
      ),
    );
  }
}
