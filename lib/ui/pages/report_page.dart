// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:atividade_prova/viewmodels/maintenance_viewmodel.dart';
import 'package:atividade_prova/viewmodels/refuel_viewmodel.dart';
import 'package:atividade_prova/viewmodels/report_viewmodel.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicleVM = context.watch<VehicleViewmodel>();
    final refuelVM = context.watch<RefuelViewmodel>();
    final maintVM = context.watch<MaintenanceViewmodel>();
    final reportVM = context.watch<ReportViewmodel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final vehicle = vehicleVM.selectedVehicle;

    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Relatórios')),
        body: const Center(child: Text('Nenhum veículo selecionado')),
      );
    }

    final reports = reportVM.buildMonthlyReports(
      vehicle.id!,
      refuelVM.list,
      maintVM.list,
    );

    final total = reportVM.totalSpent(vehicle.id!, refuelVM.list, maintVM.list);
    final fipeEstimated = reportVM.fipeDepreciation(vehicle);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Exportar relatório',
            onPressed: () async {
              final text = reportVM.buildPdfText(
                vehicle,
                reports,
                refuelVM.list,
                maintVM.list,
              );
              await Share.share(text, subject: 'Relatório Poupa Auto — ${vehicle.model}');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVehicleSummaryCard(vehicle, total, fipeEstimated, colors, theme),
            const SizedBox(height: 20),
            Text('Gastos por Mês', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (reports.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.bar_chart, size: 64, color: colors.primary.withOpacity(0.3)),
                      const SizedBox(height: 12),
                      const Text('Nenhum dado para exibir'),
                    ],
                  ),
                ),
              )
            else
              ...reports.map((r) => _buildMonthCard(r, colors, theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleSummaryCard(
    vehicle,
    double total,
    double fipeEstimated,
    ColorScheme colors,
    ThemeData theme,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.primary.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${vehicle.brand} ${vehicle.model}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          Text(
            '${vehicle.plate} • ${vehicle.year}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  'Total Gasto',
                  'R\$ ${total.toStringAsFixed(2)}',
                  Icons.account_balance_wallet,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryItem(
                  'Valor FIPE Atual',
                  'R\$ ${fipeEstimated.toStringAsFixed(0)}',
                  Icons.trending_down,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryItem(
                  'FIPE Original',
                  'R\$ ${vehicle.fipeValue.toStringAsFixed(0)}',
                  Icons.directions_car,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildMonthCard(MonthlyReport r, ColorScheme colors, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  r.month,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'R\$ ${r.total.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _progressRow('Combustível', r.refuelTotal, r.total, Colors.blue.shade400),
            const SizedBox(height: 8),
            _progressRow('Manutenção', r.maintenanceTotal, r.total, Colors.orange.shade400),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(String label, double value, double total, Color barColor) {
    final pct = total > 0 ? (value / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            Text('R\$ ${value.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: barColor.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
