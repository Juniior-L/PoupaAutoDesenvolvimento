// ignore_for_file: deprecated_member_use

import 'package:atividade_prova/ui/widgets/active_vehicle_card.dart';
import 'package:atividade_prova/ui/widgets/chart.dart';
import 'package:atividade_prova/ui/widgets/home_action_grid.dart';
import 'package:atividade_prova/ui/widgets/home_alerts_list.dart';
import 'package:atividade_prova/viewmodels/maintenance_viewmodel.dart';
import 'package:atividade_prova/viewmodels/refuel_viewmodel.dart';
import 'package:atividade_prova/viewmodels/tire_viewmodel.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final refuelVM = context.watch<RefuelViewmodel>();
    final vehicleVM = context.watch<VehicleViewmodel>();
    final maintVM = context.watch<MaintenanceViewmodel>();
    final tireVM = context.watch<TireViewmodel>();

    final selectedVehicle = vehicleVM.selectedVehicle;
    final vehicleId = selectedVehicle?.id;

    final List<FlSpot> spots =
        vehicleId == null ? [] : refuelVM.getSpots(vehicleId);

    final currentKm = vehicleId == null ? 0.0 : refuelVM.totalKm(vehicleId);
    int alertCount = 0;
    if (vehicleId != null) {
      if (maintVM.needsOilChange(vehicleId, currentKm)) alertCount++;
      if (maintVM.needsCoolantCheck(vehicleId, currentKm)) alertCount++;
      if (tireVM.needsRotation(vehicleId)) alertCount++;
      if (tireVM.needsReplacement(vehicleId)) alertCount++;
    }

    final userName = authVM.currentUser?.displayName?.split(' ').first
        ?? authVM.currentUser?.email?.split('@').first
        ?? 'Motorista';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF283B71)),
          onPressed: () {
            // Future menu action or drawer
          },
        ),
        title: const Text(
          "Poupa Auto",
          style: TextStyle(
            color: Color(0xFF283B71),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none,
                    color: Color(0xFF283B71), size: 28),
                onPressed: () {},
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Visibility(
                  visible: alertCount > 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 14,
                      minHeight: 14,
                    ),
                    child: Text(
                      '$alertCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, $userName 👋',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF283B71),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Aqui está o resumo do seu veículo',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Active Vehicle Card
            ActiveVehicleCard(
              model: selectedVehicle?.model ?? "Nenhum",
              plate: selectedVehicle?.plate ?? "---",
              costPerKm: selectedVehicle == null
                  ? "R\$ 0,00"
                  : "R\$ ${refuelVM.avgKmPerLiter(selectedVehicle.id!).toStringAsFixed(2)}",
              kmPerLiter: selectedVehicle == null
                  ? "0,0"
                  : refuelVM
                      .avgKmPerLiter(selectedVehicle.id!)
                      .toStringAsFixed(1),
              totalSpent: selectedVehicle == null
                  ? "R\$ 0,00"
                  : "R\$ ${refuelVM.getTotalMonth(selectedVehicle.id!).toStringAsFixed(2)}",
            ),

            const SizedBox(height: 16),
            // Carousel Dots (mocked)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: Color(0xFF283B71), shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      shape: BoxShape.circle),
                ),
              ],
            ),

            const SizedBox(height: 24),
            // Alerts List
            const HomeAlertsList(),

            const SizedBox(height: 24),
            // Action Grid
            const HomeActionGrid(),

            // Financial Summary (RefuelChart wrapper)
            const SizedBox(height: 24),
            const Text(
              "Resumo financeiro",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF283B71)),
            ),
            RefuelChart(spots: spots),
            const SizedBox(height: 40), // extra padding at bottom
          ],
        ),
      ),

      // Custom Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == 1) {
              Navigator.pushNamed(context, '/vehicleList');
            } else if (index == 4) {
              authVM.signOut(
                  context); // just to keep the logout functional for testing
            } else {
              setState(() => _currentIndex = index);
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFF283B71),
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Início"),
            BottomNavigationBarItem(
                icon: Icon(Icons.directions_car), label: "Veículos"),
            BottomNavigationBarItem(
                icon: Icon(Icons.add_circle, color: Colors.transparent),
                label: ""),
            BottomNavigationBarItem(
                icon: Icon(Icons.notifications), label: "Alertas"),
            BottomNavigationBarItem(
                icon: Icon(Icons.more_horiz), label: "Sair"),
          ],
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/newRefuel');
        },
        backgroundColor: const Color(0xFF283B71),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}
