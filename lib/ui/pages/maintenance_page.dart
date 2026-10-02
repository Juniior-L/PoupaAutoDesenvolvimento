// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:atividade_prova/utils/parse_utils.dart';
import 'package:atividade_prova/viewmodels/maintenance_viewmodel.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class MaintenancePage extends StatefulWidget {
  const MaintenancePage({super.key});

  @override
  State<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends State<MaintenancePage> {
  static const _types = [
    {'key': 'oil', 'label': 'Troca de Óleo', 'icon': Icons.oil_barrel},
    {'key': 'coolant', 'label': 'Arrefecimento', 'icon': Icons.thermostat},
    {'key': 'brake', 'label': 'Freios', 'icon': Icons.disc_full},
    {'key': 'filter', 'label': 'Filtros', 'icon': Icons.air},
    {'key': 'belt', 'label': 'Correia', 'icon': Icons.settings},
    {'key': 'other', 'label': 'Outro', 'icon': Icons.build},
  ];

  @override
  Widget build(BuildContext context) {
    final maintVM = context.watch<MaintenanceViewmodel>();
    final vehicleVM = context.watch<VehicleViewmodel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vehicle = vehicleVM.selectedVehicle;

    return Scaffold(
      appBar: AppBar(title: const Text('Manutenções')),
      body: Column(
        children: [
          if (vehicle != null)
            _buildPredictionCard(context, vehicle.id!, maintVM, vehicleVM, colors, theme),
          Expanded(
            child: vehicle == null
                ? Center(
                    child: Text(
                      'Nenhum veículo selecionado',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : maintVM.getByVehicle(vehicle.id!).isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.build_circle_outlined, size: 64, color: colors.primary.withOpacity(0.3)),
                            const SizedBox(height: 12),
                            Text('Nenhuma manutenção registrada', style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: maintVM.getByVehicle(vehicle.id!).length,
                        itemBuilder: (ctx, i) {
                          final m = maintVM.getByVehicle(vehicle.id!)[i];
                          final typeData = _types.firstWhere(
                            (t) => t['key'] == m.type,
                            orElse: () => _types.last,
                          );
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(typeData['icon'] as IconData, color: colors.primary),
                              ),
                              title: Text(typeData['label'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                '${DateFormat('dd/MM/yyyy').format(m.date)} • ${m.kilometers.toStringAsFixed(0)} km',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'R\$ ${m.cost.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: colors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert),
                                    onSelected: (v) {
                                      if (v == 'delete') {
                                        maintVM.remove(m.id!);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(value: 'delete', child: Text('Excluir')),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: vehicle == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showAddSheet(context, vehicle.id!, maintVM),
              icon: const Icon(Icons.add),
              label: const Text('Registrar'),
            ),
    );
  }

  Widget _buildPredictionCard(
    BuildContext context,
    String vehicleId,
    MaintenanceViewmodel vm,
    VehicleViewmodel vehicleVM,
    ColorScheme colors,
    ThemeData theme,
  ) {
    final refuels = context.watch<VehicleViewmodel>().list;
    double currentKm = 0;
    if (refuels.isNotEmpty) {
      final vehicle = vehicleVM.selectedVehicle;
      if (vehicle != null) currentKm = 0;
    }
    final lastOil = vm.lastByType(vehicleId, 'oil');
    final lastCoolant = vm.lastByType(vehicleId, 'coolant');

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Previsão de Manutenção',
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _predCard(
                'Troca de Óleo',
                lastOil == null
                    ? 'Não registrado'
                    : 'Último: ${DateFormat('dd/MM').format(lastOil.date)}',
                Icons.oil_barrel,
                colors,
              ),
              const SizedBox(width: 12),
              _predCard(
                'Arrefecimento',
                lastCoolant == null
                    ? 'Não registrado'
                    : 'Último: ${DateFormat('dd/MM').format(lastCoolant.date)}',
                Icons.thermostat,
                colors,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _predCard(String title, String subtitle, IconData icon, ColorScheme colors) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context, String vehicleId, MaintenanceViewmodel vm) {
    final theme = Theme.of(context);
    final kmCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    String selectedType = 'oil';
    DateTime selectedDate = DateTime.now();
    final dateCtrl = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(selectedDate),
    );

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
                Text('Registrar Manutenção', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                const Text('Tipo', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _types.map((t) {
                    final selected = selectedType == t['key'];
                    return FilterChip(
                      selected: selected,
                      label: Text(t['label'] as String),
                      onSelected: (_) => setS(() => selectedType = t['key'] as String),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: dateCtrl,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Data',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                      initialDate: selectedDate,
                    );
                    if (d != null) {
                      setS(() {
                        selectedDate = d;
                        dateCtrl.text = DateFormat('dd/MM/yyyy').format(d);
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: kmCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  decoration: const InputDecoration(
                    labelText: 'Quilometragem',
                    prefixIcon: Icon(Icons.speed),
                    suffixText: 'km',
                  ),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: costCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  decoration: const InputDecoration(
                    labelText: 'Custo',
                    prefixIcon: Icon(Icons.attach_money),
                    suffixText: 'R\$',
                  ),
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
                        selectedType,
                        selectedDate,
                        parseNumber(kmCtrl.text),
                        parseNumber(costCtrl.text),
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
