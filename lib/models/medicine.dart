import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class Medicine {
  @HiveField(0)
  int? id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String dose;

  @HiveField(3)
  final int hour;

  @HiveField(4)
  final int minute; 

  Medicine({
    this.id,
    required this.name,
    required this.dose,
    required this.hour,
    required this.minute,
  });

  String get timeLabel {
    final h = hour % 24;
    final m = minute % 60;
    final period = h >= 12 ? 'PM' : 'AM';
    final displayHour = h == 0
        ? 12
        : (h > 12 ? h - 12 : h);
    final mm = m.toString().padLeft(2, '0');
    return '$displayHour:$mm $period';
  }

  Medicine copyWith({
    int? id,
    String? name,
    String? dose,
    int? hour,
    int? minute,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }
}

class MedicineAdapter extends TypeAdapter<Medicine> {
  @override
  final int typeId = 1;

  @override
  Medicine read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Medicine(
      id: fields[0] as int?,
      name: fields[1] as String,
      dose: fields[2] as String,
      hour: fields[3] as int,
      minute: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Medicine obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.dose)
      ..writeByte(3)
      ..write(obj.hour)
      ..writeByte(4)
      ..write(obj.minute);
  }
}
