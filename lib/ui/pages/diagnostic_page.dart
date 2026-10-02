import 'package:atividade_prova/viewmodels/diagnostic_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DiagnosticPage extends StatelessWidget {
  const DiagnosticPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiagnosticViewmodel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Diagnóstico de Sintomas')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: colors.surface,
            child: TextField(
              onChanged: vm.search,
              decoration: InputDecoration(
                hintText: 'Descreva o sintoma...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: vm.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => vm.search(''),
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${vm.filtered.length} resultado(s)',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Expanded(
            child: vm.filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 64, color: colors.primary.withOpacity(0.3)),
                        const SizedBox(height: 12),
                        const Text('Nenhum sintoma encontrado'),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: vm.filtered.length,
                    itemBuilder: (ctx, i) {
                      final entry = vm.filtered[i];
                      return _buildSymptomCard(entry, vm, colors, theme);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomCard(
    SymptomEntry entry,
    DiagnosticViewmodel vm,
    ColorScheme colors,
    ThemeData theme,
  ) {
    final severityColor = vm.severityColor(entry.severity);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: severityColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.medical_services_outlined, color: severityColor),
        ),
        title: Text(
          entry.symptom,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Row(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: severityColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                entry.severity.toUpperCase(),
                style: TextStyle(
                  color: severityColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                _infoSection('🔍 Causa provável', entry.cause, colors),
                const SizedBox(height: 12),
                _infoSection('🔧 Solução recomendada', entry.solution, colors),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoSection(String title, String content, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: colors.primary, fontSize: 13)),
        const SizedBox(height: 4),
        Text(content, style: const TextStyle(fontSize: 14, height: 1.4)),
      ],
    );
  }
}
