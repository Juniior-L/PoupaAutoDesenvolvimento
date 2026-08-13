import 'package:flutter/material.dart';

class HomeAlertsList extends StatelessWidget {
  const HomeAlertsList({super.key});

  @override
  Widget build(BuildContext context) {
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
                "Alertas importantes",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF283B71),
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  "Ver todos",
                  style: TextStyle(color: Color(0xFF4A65C7), fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAlertItem(
            icon: Icons.warning_rounded,
            iconColor: Colors.red,
            title: "Manutenção prevista",
            subtitle: "Próxima revisão em 1.250 km",
          ),
          const Divider(height: 24, thickness: 1, color: Color(0xFFF0F0F0)),
          _buildAlertItem(
            icon: Icons.tire_repair, // Can use warning or other icon for tires
            iconColor: Colors.orange,
            title: "Pneus",
            subtitle: "Rodízio recomendado",
          ),
          const Divider(height: 24, thickness: 1, color: Color(0xFFF0F0F0)),
          _buildAlertItem(
            icon: Icons.thermostat,
            iconColor: const Color(0xFF283B71),
            title: "Arrefecimento",
            subtitle: "Verifique o nível do líquido",
            showArrow: true,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    bool showArrow = true,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        if (showArrow)
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      ],
    );
  }
}
