// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:atividade_prova/l10n/app_localizations.dart';
import 'package:atividade_prova/ui/widgets/form_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';

class NewVehiclePage extends StatefulWidget {
  const NewVehiclePage({super.key});

  @override
  State<NewVehiclePage> createState() => _NewVehiclePageState();
}

class _NewVehiclePageState extends State<NewVehiclePage> {
  final brandController = TextEditingController();
  final modelController = TextEditingController();
  final yearController = TextEditingController();
  final plateController = TextEditingController();
  final fipeValueController = TextEditingController();

  bool _saving = false;
  bool _brandError = false;
  bool _modelError = false;
  bool _yearError = false;
  bool _plateError = false;

  @override
  void dispose() {
    brandController.dispose();
    modelController.dispose();
    yearController.dispose();
    plateController.dispose();
    fipeValueController.dispose();
    super.dispose();
  }

  bool _validate() {
    final brandOk = brandController.text.trim().isNotEmpty;
    final modelOk = modelController.text.trim().isNotEmpty;
    final yearOk = yearController.text.trim().isNotEmpty;
    final plateOk = plateController.text.trim().isNotEmpty;

    setState(() {
      _brandError = !brandOk;
      _modelError = !modelOk;
      _yearError = !yearOk;
      _plateError = !plateOk;
    });

    return brandOk && modelOk && yearOk && plateOk;
  }

  void _clearError(String field) {
    if (field == 'brand' && _brandError) setState(() => _brandError = false);
    if (field == 'model' && _modelError) setState(() => _modelError = false);
    if (field == 'year' && _yearError) setState(() => _yearError = false);
    if (field == 'plate' && _plateError) setState(() => _plateError = false);
  }

  @override
  Widget build(BuildContext context) {
    final vehicleVM = context.read<VehicleViewmodel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(t.addVehicle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.addVehicle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(t.fillCarefull, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 32),

            FormInputField(
              label: t.brand,
              controller: brandController,
              theme: theme,
              icon: Icons.branding_watermark_rounded,
              hasError: _brandError,
              onTap: () => _clearError('brand'),
            ),

            FormInputField(
              label: t.model,
              controller: modelController,
              theme: theme,
              icon: Icons.directions_car_rounded,
              hasError: _modelError,
              onTap: () => _clearError('model'),
            ),

            FormInputField(
              label: t.year,
              controller: yearController,
              theme: theme,
              icon: Icons.calendar_month_rounded,
              keyboardType: TextInputType.number,
              hasError: _yearError,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onTap: () => _clearError('year'),
            ),

            FormInputField(
              label: t.licensePlate,
              controller: plateController,
              theme: theme,
              icon: Icons.credit_card_rounded,
              textCapitalization: TextCapitalization.characters,
              hasError: _plateError,
              onTap: () => _clearError('plate'),
            ),

            FormInputField(
              label: t.fipeValue,
              controller: fipeValueController,
              theme: theme,
              icon: Icons.attach_money_rounded,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              suffixText: 'R\$',
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: _saving
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(t.save),
                      onPressed: () async {
                        if (!_validate()) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(t.fillFields),
                              backgroundColor: theme.colorScheme.error,
                            ),
                          );
                          return;
                        }

                        setState(() => _saving = true);

                        await vehicleVM.save(
                          brandController.text.trim(),
                          modelController.text.trim(),
                          int.tryParse(yearController.text.trim()) ?? 0,
                          plateController.text.trim(),
                          double.tryParse(fipeValueController.text.trim()) ??
                              0.0,
                        );

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(t.vehicleSaved)),
                        );

                        Navigator.pop(context);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
