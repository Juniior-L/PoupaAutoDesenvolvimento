import 'dart:async';
import 'package:atividade_prova/data/models/tire_model.dart';
import 'package:atividade_prova/data/repositories/tire_dao.dart';
import 'package:flutter/material.dart';

class TireViewmodel extends ChangeNotifier {
  final _dao = TireDao();
  bool isListening = false;
  StreamSubscription? _subscription;

  List<Tire> list = [];
  bool loading = true;

  static const double rotationIntervalKm = 10000;
  static const double replacementIntervalKm = 40000;

  TireViewmodel() {
    startListening();
  }

  List<Tire> getByVehicle(String vehicleId) {
    return list.where((t) => t.vehicleId == vehicleId).toList();
  }

  Tire? activeByVehicle(String vehicleId) {
    final items = getByVehicle(vehicleId);
    if (items.isEmpty) return null;
    items.sort((a, b) => b.currentKilometers.compareTo(a.currentKilometers));
    return items.first;
  }

  bool needsRotation(String vehicleId) {
    final tire = activeByVehicle(vehicleId);
    if (tire == null) return false;
    return tire.currentKilometers % rotationIntervalKm >=
        (rotationIntervalKm * 0.9);
  }

  bool needsReplacement(String vehicleId) {
    final tire = activeByVehicle(vehicleId);
    if (tire == null) return false;
    return tire.currentKilometers >= replacementIntervalKm;
  }

  double kmUntilRotation(String vehicleId) {
    final tire = activeByVehicle(vehicleId);
    if (tire == null) return rotationIntervalKm;
    final remainder = tire.currentKilometers % rotationIntervalKm;
    return (rotationIntervalKm - remainder).clamp(0, rotationIntervalKm);
  }

  void startListening() {
    if (isListening) return;
    _subscription = _dao.getTireStream().listen((data) {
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
    double currentKilometers,
    String status,
  ) async {
    await _dao.save(
      Tire(
        vehicleId: vehicleId,
        currentKilometers: currentKilometers,
        status: status,
      ),
    );
  }

  Future<void> edit(
    String id,
    String vehicleId,
    double currentKilometers,
    String status,
  ) async {
    await _dao.edit(
      id,
      Tire(
        vehicleId: vehicleId,
        currentKilometers: currentKilometers,
        status: status,
      ),
    );
  }

  Future<void> remove(String id) async {
    await _dao.remove(id);
  }
}
