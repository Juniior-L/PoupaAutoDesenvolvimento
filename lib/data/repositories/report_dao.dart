import 'package:atividade_prova/data/models/report_model.dart';
import 'package:atividade_prova/data/repositories/base_dao.dart';
import 'package:firebase_database/firebase_database.dart';

class ReportDao extends BaseDao {
  DatabaseReference? get _reportRef => childRef('reports');

  Future<void> save(Report report) async {
    final ref = _reportRef;
    if (ref == null) return;
    await ref.push().set(report.toMap());
  }

  Future<void> edit(String id, Report report) async {
    final ref = _reportRef;
    if (ref == null) return;
    await ref.child(id).update(report.toMap());
  }

  Future<void> remove(String id) async {
    final ref = _reportRef;
    if (ref == null) return;
    await ref.child(id).remove();
  }

  Future<List<Report>> show() async {
    final ref = _reportRef;
    if (ref == null) return [];

    final snapshot = await ref.get();
    if (!snapshot.exists) return [];

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.entries.map((entry) {
      final value = Map<String, dynamic>.from(entry.value);
      value['id'] = entry.key;
      return Report.fromMap(value);
    }).toList();
  }

  Stream<List<Report>> getReportStream() {
    final ref = _reportRef;
    if (ref == null) return const Stream.empty();

    return ref.onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data.entries.map((entry) {
        final value = Map<String, dynamic>.from(entry.value);
        value['id'] = entry.key;
        return Report.fromMap(value);
      }).toList();
    });
  }

  Future<List<Report>> showByVehicle(String vehicleId) async {
    final all = await show();
    return all.where((r) => r.vehicleId == vehicleId).toList();
  }
}
