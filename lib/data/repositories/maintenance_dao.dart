import 'package:atividade_prova/data/models/maintenance_model.dart';
import 'package:atividade_prova/data/repositories/base_dao.dart';
import 'package:firebase_database/firebase_database.dart';

class MaintenanceDao extends BaseDao {
  DatabaseReference? get _maintenanceRef => childRef('maintenances');

  Future<void> save(Maintenance maintenance) async {
    final ref = _maintenanceRef;
    if (ref == null) return;
    await ref.push().set(maintenance.toMap());
  }

  Future<void> edit(String id, Maintenance maintenance) async {
    final ref = _maintenanceRef;
    if (ref == null) return;
    await ref.child(id).update(maintenance.toMap());
  }

  Future<void> remove(String id) async {
    final ref = _maintenanceRef;
    if (ref == null) return;
    await ref.child(id).remove();
  }

  Future<List<Maintenance>> show() async {
    final ref = _maintenanceRef;
    if (ref == null) return [];

    final snapshot = await ref.get();
    if (!snapshot.exists) return [];

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.entries.map((entry) {
      final value = Map<String, dynamic>.from(entry.value);
      value['id'] = entry.key;
      return Maintenance.fromMap(value);
    }).toList();
  }

  Stream<List<Maintenance>> getMaintenanceStream() {
    final ref = _maintenanceRef;
    if (ref == null) return const Stream.empty();

    return ref.onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data.entries.map((entry) {
        final value = Map<String, dynamic>.from(entry.value);
        value['id'] = entry.key;
        return Maintenance.fromMap(value);
      }).toList();
    });
  }

  Future<List<Maintenance>> showByVehicle(String vehicleId) async {
    final all = await show();
    return all.where((m) => m.vehicleId == vehicleId).toList();
  }

  Future<List<Maintenance>> showByTire(String tireId) async {
    final all = await show();
    return all.where((m) => m.tireId == tireId).toList();
  }
}
