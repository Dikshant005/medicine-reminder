import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../repository/medicine_repository.dart';
import '../services/notification_service.dart';

class MedicineProvider extends ChangeNotifier {
  final MedicineRepository _repo;
  final NotificationService _notifications;

  MedicineProvider(this._repo) : _notifications = NotificationService() {
    _items = _repo.getAllSorted();
    Future.microtask(_rescheduleExisting);
  }

  late List<Medicine> _items;
  List<Medicine> get items => List.unmodifiable(_items);

  Future<void> addMedicine({
    required String name,
    required String dose,
    required TimeOfDay time,
  }) async {
    final medicine = Medicine(name: name, dose: dose, hour: time.hour, minute: time.minute);
    final saved = await _repo.add(medicine);
    _items = _repo.getAllSorted();
    await _notifications.scheduleDaily(saved, allowExactAlarmPermissionPrompt: true);
    notifyListeners();
  }

  Future<void> removeMedicine(Medicine medicine) async {
    if (medicine.id != null) {
      await _notifications.cancel(medicine.id!);
      await _repo.remove(medicine.id!);
      _items = _repo.getAllSorted();
      notifyListeners();
    }
  }

  Future<void> _rescheduleExisting() async {
    for (final m in _items) {
      if (m.id != null) {
        await _notifications.scheduleDaily(m, allowExactAlarmPermissionPrompt: false);
      }
    }
  }
}
