// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class HomeActionGrid extends StatelessWidget {
  const HomeActionGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      {'icon': Icons.local_gas_station, 'label': 'Abastecimentos', 'route': '/refuelList'},
      {'icon': Icons.build, 'label': 'Manutenções', 'route': '/maintenance'},
      {'icon': Icons.tire_repair, 'label': 'Pneus', 'route': '/tires'},
      {'icon': Icons.oil_barrel, 'label': 'Óleo do motor', 'route': '/maintenance'},
      {'icon': Icons.thermostat, 'label': 'Arrefecimento', 'route': '/maintenance'},
      {'icon': Icons.medical_services, 'label': 'Diagnóstico', 'route': '/diagnostic'},
      {'icon': Icons.bar_chart, 'label': 'Relatórios', 'route': '/reports'},
      {'icon': Icons.directions_car, 'label': 'Veículos', 'route': '/vehicleList'},
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        return _buildActionItem(
          context: context,
          icon: actions[index]['icon'] as IconData,
          label: actions[index]['label'] as String,
          route: actions[index]['route'] as String,
        );
      },
    );
  }

  Widget _buildActionItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String route,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF283B71), size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
