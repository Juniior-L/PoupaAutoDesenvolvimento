import 'package:atividade_prova/data/models/receipt_model.dart';
import 'package:atividade_prova/data/repositories/base_dao.dart';
import 'package:firebase_database/firebase_database.dart';

class ReceiptDao extends BaseDao {
  DatabaseReference? get _receiptRef => childRef('receipts');

  Future<void> save(Receipt receipt) async {
    final ref = _receiptRef;
    if (ref == null) return;
    await ref.push().set(receipt.toMap());
  }

  Future<void> edit(String id, Receipt receipt) async {
    final ref = _receiptRef;
    if (ref == null) return;
    await ref.child(id).update(receipt.toMap());
  }

  Future<void> remove(String id) async {
    final ref = _receiptRef;
    if (ref == null) return;
    await ref.child(id).remove();
  }

  Future<List<Receipt>> show() async {
    final ref = _receiptRef;
    if (ref == null) return [];

    final snapshot = await ref.get();
    if (!snapshot.exists) return [];

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.entries.map((entry) {
      final value = Map<String, dynamic>.from(entry.value);
      value['id'] = entry.key;
      return Receipt.fromMap(value);
    }).toList();
  }

  Stream<List<Receipt>> getReceiptStream() {
    final ref = _receiptRef;
    if (ref == null) return const Stream.empty();

    return ref.onValue.map((event) {
      if (event.snapshot.value == null) return [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data.entries.map((entry) {
        final value = Map<String, dynamic>.from(entry.value);
        value['id'] = entry.key;
        return Receipt.fromMap(value);
      }).toList();
    });
  }

  Future<List<Receipt>> showByRefuel(String refuelId) async {
    final all = await show();
    return all.where((r) => r.refuelId == refuelId).toList();
  }
}
