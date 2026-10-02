// ignore_for_file: deprecated_member_use

import 'package:atividade_prova/viewmodels/maintenance_viewmodel.dart';
import 'package:atividade_prova/viewmodels/refuel_viewmodel.dart';
import 'package:atividade_prova/viewmodels/tire_viewmodel.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeAlertsList extends StatelessWidget {
  const HomeAlertsList({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicleVM = context.watch<VehicleViewmodel>();
    final maintVM = context.watch<MaintenanceViewmodel>();
    final tireVM = context.watch<TireViewmodel>();
    final refuelVM = context.watch<RefuelViewmodel>();

    final vehicle = vehicleVM.selectedVehicle;

    List<_AlertItem> alerts = [];

    if (vehicle != null) {
      final currentKm = _currentKm(vehicle.id!, refuelVM);

      if (maintVM.needsOilChange(vehicle.id!, currentKm)) {
        alerts.add(_AlertItem(
          icon: Icons.oil_barrel,
          iconColor: Colors.red,
          title: 'Troca de Óleo',
          subtitle: 'Intervalos de 5.000 km atingidos',
          route: '/maintenance',
        ));
      }

      if (maintVM.needsCoolantCheck(vehicle.id!, currentKm)) {
        alerts.add(_AlertItem(
          icon: Icons.thermostat,
          iconColor: const Color(0xFF283B71),
          title: 'Arrefecimento',
          subtitle: 'Verifique o nível do líquido',
          route: '/maintenance',
        ));
      }

      if (tireVM.needsReplacement(vehicle.id!)) {
        alerts.add(_AlertItem(
          icon: Icons.tire_repair,
          iconColor: Colors.red,
          title: 'Pneus',
          subtitle: 'Substituição necessária',
          route: '/tires',
        ));
      } else if (tireVM.needsRotation(vehicle.id!)) {
        alerts.add(_AlertItem(
          icon: Icons.tire_repair,
          iconColor: Colors.orange,
          title: 'Pneus',
          subtitle: 'Rodízio recomendado',
          route: '/tires',
        ));
      }

      final oilKmLeft = maintVM.kmUntilNextOil(vehicle.id!, currentKm);
      if (oilKmLeft < 1000 && oilKmLeft > 0) {
        alerts.add(_AlertItem(
          icon: Icons.warning_rounded,
          iconColor: Colors.orange,
          title: 'Manutenção prevista',
          subtitle: 'Próxima revisão em ${oilKmLeft.toStringAsFixed(0)} km',
          route: '/maintenance',
        ));
      }
    }

    if (alerts.isEmpty) {
      alerts = [
        _AlertItem(
          icon: Icons.check_circle,
          iconColor: Colors.green,
          title: 'Tudo em ordem',
          subtitle: 'Nenhum alerta no momento',
          route: '/maintenance',
        ),
      ];
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Alertas importantes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF283B71),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/maintenance'),
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Ver todos',
                  style: TextStyle(color: Color(0xFF4A65C7), fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...alerts.asMap().entries.map((entry) {
            final idx = entry.key;
            final alert = entry.value;
            return Column(
              children: [
                _buildAlertItem(context, alert),
                if (idx < alerts.length - 1)
                  const Divider(height: 24, thickness: 1, color: Color(0xFFF0F0F0)),
              ],
            );
          }),
        ],
      ),
    );
  }

  double _currentKm(String vehicleId, RefuelViewmodel refuelVM) {
    return refuelVM.totalKm(vehicleId);
  }

  Widget _buildAlertItem(BuildContext context, _AlertItem alert) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, alert.route),
      child: Row(
        children: [
          Icon(alert.icon, color: alert.iconColor, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  alert.subtitle,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ],
      ),
    );
  }
}

class _AlertItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String route;

  const _AlertItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.route,
  });
}
