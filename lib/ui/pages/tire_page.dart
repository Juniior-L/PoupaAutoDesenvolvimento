// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:atividade_prova/viewmodels/tire_viewmodel.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class TirePage extends StatelessWidget {
  const TirePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tireVM = context.watch<TireViewmodel>();
    final vehicleVM = context.watch<VehicleViewmodel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vehicle = vehicleVM.selectedVehicle;

    return Scaffold(
      appBar: AppBar(title: const Text('Controle de Pneus')),
      body: vehicle == null
          ? Center(child: Text('Nenhum veículo selecionado', style: theme.textTheme.bodyMedium))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(context, vehicle.id!, tireVM, colors, theme),
                  const SizedBox(height: 20),
                  Text('Histórico de Pneus', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ...tireVM.getByVehicle(vehicle.id!).map((t) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.tire_repair, color: colors.primary),
                      ),
                      title: Text('${t.currentKilometers.toStringAsFixed(0)} km rodados'),
                      subtitle: Text('Status: ${t.status}'),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: colors.error),
                        onPressed: () => tireVM.remove(t.id!),
                      ),
                    ),
                  )),
                ],
              ),
            ),
      floatingActionButton: vehicle == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showAddSheet(context, vehicle.id!, tireVM),
              icon: const Icon(Icons.add),
              label: const Text('Registrar Pneu'),
            ),
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    String vehicleId,
    TireViewmodel vm,
    ColorScheme colors,
    ThemeData theme,
  ) {
    final tire = vm.activeByVehicle(vehicleId);
    final needsRotation = vm.needsRotation(vehicleId);
    final needsReplacement = vm.needsReplacement(vehicleId);
    final kmUntilRotation = vm.kmUntilRotation(vehicleId);

    Color cardColor = colors.primary;
    if (needsReplacement) cardColor = Colors.red.shade700;
    else if (needsRotation) cardColor = Colors.orange.shade700;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tire_repair, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Text(
                'Status dos Pneus',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (tire == null)
            const Text('Nenhum pneu registrado', style: TextStyle(color: Colors.white70))
          else ...[
            _infoRow('Km rodados', '${tire.currentKilometers.toStringAsFixed(0)} km'),
            _infoRow('Status', tire.status),
            _infoRow('Rodízio em', '${kmUntilRotation.toStringAsFixed(0)} km'),
            const SizedBox(height: 12),
            if (needsReplacement)
              _alertBadge('⚠️ Substituição necessária!', Colors.red.shade100, Colors.red.shade900)
            else if (needsRotation)
              _alertBadge('🔄 Rodízio recomendado', Colors.orange.shade100, Colors.orange.shade900)
            else
              _alertBadge('✅ Pneus em bom estado', Colors.green.shade100, Colors.green.shade900),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _alertBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  void _showAddSheet(BuildContext context, String vehicleId, TireViewmodel vm) {
    final theme = Theme.of(context);
    final kmCtrl = TextEditingController();
    String status = 'bom';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) => Padding(
            padding: EdgeInsets.only(
              left: 24, right: 24, top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Registrar Pneu', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                TextFormField(
                  controller: kmCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Quilometragem atual',
                    prefixIcon: Icon(Icons.speed),
                    suffixText: 'km',
                  ),
                ),
                const SizedBox(height: 16),

                const Text('Status', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['bom', 'desgastado', 'substituído'].map((s) {
                    return FilterChip(
                      selected: status == s,
                      label: Text(s),
                      onSelected: (_) => setS(() => status = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Salvar'),
                    onPressed: () async {
                      await vm.save(
                        vehicleId,
                        double.tryParse(kmCtrl.text) ?? 0,
                        status,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
