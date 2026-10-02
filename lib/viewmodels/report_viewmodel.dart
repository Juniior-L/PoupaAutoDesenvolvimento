import 'package:atividade_prova/data/models/maintenance_model.dart';
import 'package:atividade_prova/data/models/refuel_model.dart';
import 'package:atividade_prova/data/models/vehicle_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MonthlyReport {
  final String month;
  final double refuelTotal;
  final double maintenanceTotal;
  final double totalKm;

  const MonthlyReport({
    required this.month,
    required this.refuelTotal,
    required this.maintenanceTotal,
    required this.totalKm,
  });

  double get total => refuelTotal + maintenanceTotal;
}

class ReportViewmodel extends ChangeNotifier {
  List<MonthlyReport> buildMonthlyReports(
    String vehicleId,
    List<Refuel> refuels,
    List<Maintenance> maintenances,
  ) {
    final vRefuels = refuels.where((r) => r.vehicleId == vehicleId).toList();
    final vMaints =
        maintenances.where((m) => m.vehicleId == vehicleId).toList();

    final Map<String, MonthlyReport> map = {};

    for (final r in vRefuels) {
      final key = DateFormat('MM/yyyy').format(r.date);
      final existing = map[key];
      if (existing == null) {
        map[key] = MonthlyReport(
          month: key,
          refuelTotal: r.value,
          maintenanceTotal: 0,
          totalKm: 0,
        );
      } else {
        map[key] = MonthlyReport(
          month: key,
          refuelTotal: existing.refuelTotal + r.value,
          maintenanceTotal: existing.maintenanceTotal,
          totalKm: existing.totalKm,
        );
      }
    }

    for (final m in vMaints) {
      final key = DateFormat('MM/yyyy').format(m.date);
      final existing = map[key];
      if (existing == null) {
        map[key] = MonthlyReport(
          month: key,
          refuelTotal: 0,
          maintenanceTotal: m.cost,
          totalKm: 0,
        );
      } else {
        map[key] = MonthlyReport(
          month: key,
          refuelTotal: existing.refuelTotal,
          maintenanceTotal: existing.maintenanceTotal + m.cost,
          totalKm: existing.totalKm,
        );
      }
    }

    final sorted = map.values.toList();
    sorted.sort((a, b) {
      final af = DateFormat('MM/yyyy').parse(a.month);
      final bf = DateFormat('MM/yyyy').parse(b.month);
      return bf.compareTo(af);
    });
    return sorted;
  }

  double totalSpent(
    String vehicleId,
    List<Refuel> refuels,
    List<Maintenance> maintenances,
  ) {
    final rf = refuels
        .where((r) => r.vehicleId == vehicleId)
        .fold(0.0, (s, r) => s + r.value);
    final mt = maintenances
        .where((m) => m.vehicleId == vehicleId)
        .fold(0.0, (s, m) => s + m.cost);
    return rf + mt;
  }

  double fipeDepreciation(Vehicle v) {
    final years = DateTime.now().year - v.year;
    const annualRate = 0.12;
    return v.fipeValue * (1 - (annualRate * years)).clamp(0.3, 1.0);
  }

  String buildPdfText(
    Vehicle vehicle,
    List<MonthlyReport> reports,
    List<Refuel> refuels,
    List<Maintenance> maintenances,
  ) {
    final sb = StringBuffer();
    sb.writeln('RELATÓRIO POUPA AUTO');
    sb.writeln('Gerado em: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}');
    sb.writeln('');
    sb.writeln('VEÍCULO: ${vehicle.brand} ${vehicle.model} (${vehicle.year})');
    sb.writeln('Placa: ${vehicle.plate}');
    sb.writeln('Valor FIPE: R\$ ${vehicle.fipeValue.toStringAsFixed(2)}');
    sb.writeln('Valor estimado atual: R\$ ${fipeDepreciation(vehicle).toStringAsFixed(2)}');
    sb.writeln('');
    sb.writeln('RESUMO MENSAL');
    sb.writeln('─' * 40);
    for (final r in reports) {
      sb.writeln(
        'Mês: ${r.month}  |  Combustível: R\$ ${r.refuelTotal.toStringAsFixed(2)}  |  Manutenção: R\$ ${r.maintenanceTotal.toStringAsFixed(2)}  |  Total: R\$ ${r.total.toStringAsFixed(2)}',
      );
    }
    sb.writeln('');
    sb.writeln('ABASTECIMENTOS');
    sb.writeln('─' * 40);
    for (final r in refuels.where((r) => r.vehicleId == vehicle.id)) {
      sb.writeln(
        '${DateFormat('dd/MM/yyyy').format(r.date)} - R\$ ${r.value.toStringAsFixed(2)} - ${r.liters.toStringAsFixed(2)} L - ${r.kilometers.toStringAsFixed(0)} km',
      );
    }
    sb.writeln('');
    sb.writeln('MANUTENÇÕES');
    sb.writeln('─' * 40);
    for (final m in maintenances.where((m) => m.vehicleId == vehicle.id)) {
      sb.writeln(
        '${DateFormat('dd/MM/yyyy').format(m.date)} - ${m.type} - R\$ ${m.cost.toStringAsFixed(2)} - ${m.kilometers.toStringAsFixed(0)} km',
      );
    }
    return sb.toString();
  }
}
