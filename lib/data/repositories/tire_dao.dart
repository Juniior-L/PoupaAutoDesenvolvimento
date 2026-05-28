import 'package:atividade_prova/data/models/tire_model.dart';
import 'package:atividade_prova/data/repositories/base_dao.dart';
import 'package:firebase_database/firebase_database.dart';

class TireDao extends BaseDao {
  DatabaseReference? get _tireRef => childRef('tires');

  Future<void> save(Tire tire) async {
    final ref = _tireRef;
    if (ref == null) return;
    await ref.push().set(tire.toMap());
  }

  Future<void> edit(String id, Tire tire) async {
    final ref = _tireRef;
    if (ref == null) return;
    await ref.child(id).update(tire.toMap());
  }

  Future<void> remove(String id) async {
    final ref = _tireRef;
    if (ref == null) return;
    await ref.child(id).remove();
  }

  Future<List<Tire>> show() async {
    final ref = _tireRef;
    if (ref == null) return [];

    final snapshot = await ref.get();
    if (!snapshot.exists) return [];

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.entries.map((entry) {
      final value = Map<String, dynamic>.from(entry.value);
      value['id'] = entry.key;
      return Tire.fromMap(value);
    }).toList();
  }

  Stream<List<Tire>> getTireStream() {
    final ref = _tireRef;
    if (ref == null) return const Stream.empty();

    return ref.onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data.entries.map((entry) {
        final value = Map<String, dynamic>.from(entry.value);
        value['id'] = entry.key;
        return Tire.fromMap(value);
      }).toList();
    });
  }

  Future<List<Tire>> showByVehicle(String vehicleId) async {
    final all = await show();
    return all.where((p) => p.vehicleId == vehicleId).toList();
  }
}
