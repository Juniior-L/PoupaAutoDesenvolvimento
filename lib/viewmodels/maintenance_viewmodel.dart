import 'dart:async';
import 'package:atividade_prova/data/models/maintenance_model.dart';
import 'package:atividade_prova/data/repositories/maintenance_dao.dart';
import 'package:flutter/material.dart';

class MaintenanceViewmodel extends ChangeNotifier {
  final _dao = MaintenanceDao();
  bool isListening = false;
  StreamSubscription? _subscription;

  List<Maintenance> list = [];
  bool loading = true;

  MaintenanceViewmodel() {
    startListening();
  }

  List<Maintenance> getByVehicle(String vehicleId) {
    return list.where((m) => m.vehicleId == vehicleId).toList();
  }

  Maintenance? lastByType(String vehicleId, String type) {
    final items = getByVehicle(vehicleId).where((m) => m.type == type).toList();
    if (items.isEmpty) return null;
    items.sort((a, b) => b.date.compareTo(a.date));
    return items.first;
  }

  double totalCost(String vehicleId) {
    return getByVehicle(vehicleId).fold(0.0, (sum, m) => sum + m.cost);
  }

  bool needsOilChange(String vehicleId, double currentKm) {
    final last = lastByType(vehicleId, 'oil');
    if (last == null) return false;
    return (currentKm - last.kilometers) >= 5000;
  }

  bool needsCoolantCheck(String vehicleId, double currentKm) {
    final last = lastByType(vehicleId, 'coolant');
    if (last == null) return false;
    return (currentKm - last.kilometers) >= 10000;
  }

  double kmSinceOil(String vehicleId, double currentKm) {
    final last = lastByType(vehicleId, 'oil');
    if (last == null) return 0;
    return currentKm - last.kilometers;
  }

  double kmUntilNextOil(String vehicleId, double currentKm) {
    final km = kmSinceOil(vehicleId, currentKm);
    return (5000 - km).clamp(0, 5000);
  }

  void startListening() {
    if (isListening) return;
    _subscription = _dao.getMaintenanceStream().listen((data) {
      list = data;
      loading = false;
      notifyListeners();
    });
    isListening = true;
  }

  void stopListening() {
    if (!isListening) return;
    _subscription?.cancel();
    _subscription = null;
    list = [];
    isListening = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }

  Future<void> save(
    String vehicleId,
    String type,
    DateTime date,
    double kilometers,
    double cost,
  ) async {
    await _dao.save(
      Maintenance(
        vehicleId: vehicleId,
        type: type,
        date: date,
        kilometers: kilometers,
        cost: cost,
      ),
    );
  }

  Future<void> edit(
    String id,
    String vehicleId,
    String type,
    DateTime date,
    double kilometers,
    double cost,
  ) async {
    await _dao.edit(
      id,
      Maintenance(
        vehicleId: vehicleId,
        type: type,
        date: date,
        kilometers: kilometers,
        cost: cost,
      ),
    );
  }

  Future<void> remove(String id) async {
    await _dao.remove(id);
  }
}
