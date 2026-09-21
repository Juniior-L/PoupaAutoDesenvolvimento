// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:atividade_prova/l10n/app_localizations.dart';
import 'package:atividade_prova/ui/widgets/form_input_field.dart';
import 'package:atividade_prova/utils/parse_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:atividade_prova/viewmodels/refuel_viewmodel.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';

class NewRefuelPage extends StatefulWidget {
  const NewRefuelPage({super.key});

  @override
  State<NewRefuelPage> createState() => _NewRefuelPageState();
}

class _NewRefuelPageState extends State<NewRefuelPage> {
  final kilometersController = TextEditingController();
  final valueController = TextEditingController();
  final litersController = TextEditingController();
  final dateController = TextEditingController();

  DateTime? selectedDate;
  String? selectedVehicleId;
  bool _saving = false;
  bool _vehicleError = false;
  bool _kmError = false;
  bool _valueError = false;
  bool _litersError = false;
  bool _dateError = false;

  @override
  void dispose() {
    kilometersController.dispose();
    valueController.dispose();
    litersController.dispose();
    dateController.dispose();
    super.dispose();
  }

  bool _validate() {
    final vehicleOk = selectedVehicleId != null;
    final kmOk = kilometersController.text.isNotEmpty;
    final valueOk = valueController.text.isNotEmpty;
    final litersOk = litersController.text.isNotEmpty;
    final dateOk = dateController.text.isNotEmpty;

    setState(() {
      _vehicleError = !vehicleOk;
      _kmError = !kmOk;
      _valueError = !valueOk;
      _litersError = !litersOk;
      _dateError = !dateOk;
    });

    return vehicleOk && kmOk && valueOk && litersOk && dateOk;
  }

  void _clearError(String field) {
    if (field == 'km' && _kmError) setState(() => _kmError = false);
    if (field == 'value' && _valueError) setState(() => _valueError = false);
    if (field == 'liters' && _litersError) setState(() => _litersError = false);
    if (field == 'date' && _dateError) setState(() => _dateError = false);
  }

  @override
  Widget build(BuildContext context) {
    final vehicleVM = context.watch<VehicleViewmodel>();
    final refuelVM = context.read<RefuelViewmodel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(t.addRefuel)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.registerRefuel,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(t.fillCarefull, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 28),

            _vehicleDropdown(vehicleVM, theme, t),

            const SizedBox(height: 16),

            FormInputField(
              label: t.odometer,
              controller: kilometersController,
              theme: theme,
              icon: Icons.speed_rounded,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              suffixText: 'km',
              hasError: _kmError,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onTap: () => _clearError('km'),
            ),

            FormInputField(
              label: t.totalValue,
              controller: valueController,
              theme: theme,
              icon: Icons.attach_money_rounded,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              suffixText: 'R\$',
              hasError: _valueError,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onTap: () => _clearError('value'),
            ),

            FormInputField(
              label: t.liters,
              controller: litersController,
              theme: theme,
              icon: Icons.water_drop_rounded,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              suffixText: 'L',
              hasError: _litersError,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onTap: () => _clearError('liters'),
            ),

            FormInputField(
              label: t.date,
              controller: dateController,
              theme: theme,
              icon: Icons.calendar_month_rounded,
              readOnly: true,
              hasError: _dateError,
              onTap: () async {
                _clearError('date');
                final date = await showDatePicker(
                  context: context,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  initialDate: DateTime.now(),
                );
                if (date != null) {
                  selectedDate = date;
                  dateController.text = DateFormat('dd/MM/yyyy').format(date);
                }
              },
            ),

            const SizedBox(height: 28),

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
                            SnackBar(content: Text(t.fillFields)),
                          );
                          return;
                        }

                        setState(() => _saving = true);

                        final kilometers =
                            parseNumber(kilometersController.text);
                        final value = parseNumber(valueController.text);
                        final liters = parseNumber(litersController.text);
                        final kmPerLiter =
                            liters > 0 ? kilometers / liters : 0.0;
                        final costPerKm =
                            kilometers > 0 ? value / kilometers : 0.0;

                        await refuelVM.save(
                          selectedVehicleId!,
                          selectedDate ?? DateTime.now(),
                          value,
                          liters,
                          kilometers,
                          kmPerLiter,
                          costPerKm,
                          0,
                        );

                        if (!mounted) return;
                        Navigator.pop(context);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vehicleDropdown(
    VehicleViewmodel vehicleVM,
    ThemeData theme,
    AppLocalizations t,
  ) {
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _vehicleError
              ? colors.error.withOpacity(0.7)
              : Colors.black.withOpacity(0.06),
          width: _vehicleError ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.directions_car_rounded,
            size: 22,
            color: _vehicleError ? colors.error : colors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedVehicleId,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                hint: Text(
                  t.selectVehicle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _vehicleError ? colors.error : null,
                  ),
                ),
                items: vehicleVM.list
                    .map(
                      (v) => DropdownMenuItem(
                        value: v.id,
                        child: Text('${v.model} (${v.plate})'),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() {
                  selectedVehicleId = value;
                  _vehicleError = false;
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
