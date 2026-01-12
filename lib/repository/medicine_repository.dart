import 'package:hive_flutter/hive_flutter.dart';
import '../models/medicine.dart';

class MedicineRepository {
  static const String boxName = 'medicines';

  late final Box<Medicine> _box;

  static Future<MedicineRepository> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(MedicineAdapter());
    }
    final box = await Hive.openBox<Medicine>(boxName);
    return MedicineRepository._(box);
  }

  MedicineRepository._(this._box);

  List<Medicine> getAllSorted() {
    final items = _box.values.toList();
    items.sort((a, b) {
      final aMinutes = a.hour * 60 + a.minute;
      final bMinutes = b.hour * 60 + b.minute;
      return aMinutes.compareTo(bMinutes);
    });
    return items;
  }

  Future<Medicine> add(Medicine medicine) async {
    final key = await _box.add(medicine);
    final updated = medicine.copyWith(id: key);
    await _box.put(key, updated);
    return updated;
  }

  Future<void> remove(int id) async {
    await _box.delete(id);
  }

  Future<void> update(Medicine medicine) async {
    if (medicine.id == null) return;
    await _box.put(medicine.id, medicine);
  }
}
