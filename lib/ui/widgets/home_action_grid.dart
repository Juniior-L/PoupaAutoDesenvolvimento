import 'package:flutter/material.dart';

class HomeActionGrid extends StatelessWidget {
  const HomeActionGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      {"icon": Icons.local_gas_station, "label": "Abastecimentos"},
      {"icon": Icons.build, "label": "Manutenções"},
      {"icon": Icons.tire_repair, "label": "Pneus"},
      {"icon": Icons.oil_barrel, "label": "Óleo do motor"},
      {"icon": Icons.thermostat, "label": "Arrefecimento"},
      {"icon": Icons.medical_services, "label": "Diagnóstico"},
      {"icon": Icons.bar_chart, "label": "Relatórios"},
      {"icon": Icons.smart_toy, "label": "Copiloto"},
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
          icon: actions[index]["icon"] as IconData,
          label: actions[index]["label"] as String,
        );
      },
    );
  }

  Widget _buildActionItem({required IconData icon, required String label}) {
    return Container(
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
    );
  }
}
