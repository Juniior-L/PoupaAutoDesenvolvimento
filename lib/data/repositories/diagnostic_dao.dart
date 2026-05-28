import 'package:atividade_prova/data/models/diagnostic_model.dart';
import 'package:atividade_prova/data/repositories/base_dao.dart';
import 'package:firebase_database/firebase_database.dart';

class DiagnosticDao extends BaseDao {
  DatabaseReference? get _diagnosticRef => childRef('diagnostics');

  Future<void> save(Diagnostic diagnostic) async {
    final ref = _diagnosticRef;
    if (ref == null) return;
    await ref.push().set(diagnostic.toMap());
  }

  Future<void> edit(String id, Diagnostic diagnostic) async {
    final ref = _diagnosticRef;
    if (ref == null) return;
    await ref.child(id).update(diagnostic.toMap());
  }

  Future<void> remove(String id) async {
    final ref = _diagnosticRef;
    if (ref == null) return;
    await ref.child(id).remove();
  }

  Future<List<Diagnostic>> show() async {
    final ref = _diagnosticRef;
    if (ref == null) return [];

    final snapshot = await ref.get();
    if (!snapshot.exists) return [];

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.entries.map((entry) {
      final value = Map<String, dynamic>.from(entry.value);
      value['id'] = entry.key;
      return Diagnostic.fromMap(value);
    }).toList();
  }

  Stream<List<Diagnostic>> getDiagnosticStream() {
    final ref = _diagnosticRef;
    if (ref == null) return const Stream.empty();

    return ref.onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data.entries.map((entry) {
        final value = Map<String, dynamic>.from(entry.value);
        value['id'] = entry.key;
        return Diagnostic.fromMap(value);
      }).toList();
    });
  }

  Future<List<Diagnostic>> showByVehicle(String vehicleId) async {
    final all = await show();
    return all.where((d) => d.vehicleId == vehicleId).toList();
  }
}
