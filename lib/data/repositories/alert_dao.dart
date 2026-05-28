import 'package:atividade_prova/data/models/alert_model.dart';
import 'package:atividade_prova/data/repositories/base_dao.dart';
import 'package:firebase_database/firebase_database.dart';

class AlertDao extends BaseDao {
  DatabaseReference? get _alertRef => childRef('alerts');

  Future<void> save(Alert alert) async {
    final ref = _alertRef;
    if (ref == null) return;
    await ref.push().set(alert.toMap());
  }

  Future<void> edit(String id, Alert alert) async {
    final ref = _alertRef;
    if (ref == null) return;
    await ref.child(id).update(alert.toMap());
  }

  Future<void> remove(String id) async {
    final ref = _alertRef;
    if (ref == null) return;
    await ref.child(id).remove();
  }

  Future<List<Alert>> show() async {
    final ref = _alertRef;
    if (ref == null) return [];

    final snapshot = await ref.get();
    if (!snapshot.exists) return [];

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.entries.map((entry) {
      final value = Map<String, dynamic>.from(entry.value);
      value['id'] = entry.key;
      return Alert.fromMap(value);
    }).toList();
  }

  Stream<List<Alert>> getAlertStream() {
    final ref = _alertRef;
    if (ref == null) return const Stream.empty();

    return ref.onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data.entries.map((entry) {
        final value = Map<String, dynamic>.from(entry.value);
        value['id'] = entry.key;
        return Alert.fromMap(value);
      }).toList();
    });
  }

  Future<List<Alert>> showByVehicle(String vehicleId) async {
    final all = await show();
    return all.where((a) => a.vehicleId == vehicleId).toList();
  }
}
