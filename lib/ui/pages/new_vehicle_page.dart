// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:atividade_prova/data/services/fipe_service.dart';
import 'package:atividade_prova/l10n/app_localizations.dart';
import 'package:atividade_prova/ui/widgets/form_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';

class NewVehiclePage extends StatefulWidget {
  final String? editId;
  const NewVehiclePage({super.key, this.editId});

  @override
  State<NewVehiclePage> createState() => _NewVehiclePageState();
}

class _NewVehiclePageState extends State<NewVehiclePage> {
  final _fipe = FipeService();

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

  List<Map<String, dynamic>> _brands = [];
  List<Map<String, dynamic>> _models = [];
  List<Map<String, dynamic>> _years = [];

  String? _selectedBrandCode;
  String? _selectedModelCode;
  String? _selectedYearCode;

  bool _loadingBrands = false;
  bool _loadingModels = false;
  bool _loadingYears = false;
  bool _loadingPrice = false;

  @override
  void initState() {
    super.initState();
    _fetchBrands();
  }

  @override
  void dispose() {
    brandController.dispose();
    modelController.dispose();
    yearController.dispose();
    plateController.dispose();
    fipeValueController.dispose();
    super.dispose();
  }

  Future<void> _fetchBrands() async {
    setState(() => _loadingBrands = true);
    final data = await _fipe.getBrands('carros');
    if (mounted) setState(() { _brands = data; _loadingBrands = false; });
  }

  Future<void> _fetchModels(String brandCode) async {
    setState(() { _loadingModels = true; _models = []; _selectedModelCode = null; _years = []; _selectedYearCode = null; fipeValueController.clear(); });
    final data = await _fipe.getModels('carros', brandCode);
    if (mounted) setState(() { _models = data; _loadingModels = false; });
  }

  Future<void> _fetchYears(String modelCode) async {
    setState(() { _loadingYears = true; _years = []; _selectedYearCode = null; fipeValueController.clear(); });
    final data = await _fipe.getYears('carros', _selectedBrandCode!, modelCode);
    if (mounted) setState(() { _years = data; _loadingYears = false; });
  }

  Future<void> _fetchPrice(String yearCode) async {
    setState(() => _loadingPrice = true);
    final data = await _fipe.getPrice('carros', _selectedBrandCode!, _selectedModelCode!, yearCode);
    if (mounted) {
      if (data != null) {
        final price = _fipe.parseFipePrice(data['Valor'] ?? '');
        fipeValueController.text = price.toStringAsFixed(2);
        final yearStr = data['AnoModelo']?.toString() ?? '';
        if (yearStr.isNotEmpty) yearController.text = yearStr;
      }
      setState(() => _loadingPrice = false);
    }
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
    final isEditing = widget.editId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? t.editVehicle : t.addVehicle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? t.editVehicle : t.addVehicle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(t.fillCarefull, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),

            _buildFipeSection(theme, colors, t),

            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),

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
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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

                        final fipeVal = double.tryParse(
                          fipeValueController.text.trim().replaceAll(',', '.'),
                        ) ?? 0.0;

                        if (isEditing) {
                          await vehicleVM.edit(
                            widget.editId!,
                            brandController.text.trim(),
                            modelController.text.trim(),
                            int.tryParse(yearController.text.trim()) ?? 0,
                            plateController.text.trim(),
                            fipeVal,
                          );
                        } else {
                          await vehicleVM.save(
                            brandController.text.trim(),
                            modelController.text.trim(),
                            int.tryParse(yearController.text.trim()) ?? 0,
                            plateController.text.trim(),
                            fipeVal,
                          );
                        }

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

  Widget _buildFipeSection(ThemeData theme, ColorScheme colors, AppLocalizations t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.search, color: colors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                'Consultar Tabela FIPE',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Preencha automaticamente via FIPE ou insira manualmente abaixo',
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 16),

          if (_loadingBrands)
            const Center(child: CircularProgressIndicator())
          else
            _buildDropdown(
              hint: 'Selecione a Marca',
              value: _selectedBrandCode,
              items: _brands.map((b) => DropdownMenuItem(
                value: b['codigo'].toString(),
                child: Text(b['nome'] ?? '', overflow: TextOverflow.ellipsis),
              )).toList(),
              onChanged: (v) {
                setState(() { _selectedBrandCode = v; });
                if (v != null) {
                  _fetchModels(v);
                  brandController.text = _brands.firstWhere((b) => b['codigo'].toString() == v)['nome'] ?? '';
                }
              },
              icon: Icons.branding_watermark_outlined,
              colors: colors,
            ),

          if (_loadingModels)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_models.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDropdown(
              hint: 'Selecione o Modelo',
              value: _selectedModelCode,
              items: _models.map((m) => DropdownMenuItem(
                value: m['codigo'].toString(),
                child: Text(m['nome'] ?? '', overflow: TextOverflow.ellipsis),
              )).toList(),
              onChanged: (v) {
                setState(() { _selectedModelCode = v; });
                if (v != null) {
                  _fetchYears(v);
                  modelController.text = _models.firstWhere((m) => m['codigo'].toString() == v)['nome'] ?? '';
                }
              },
              icon: Icons.directions_car_outlined,
              colors: colors,
            ),
          ],

          if (_loadingYears)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_years.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDropdown(
              hint: 'Selecione o Ano',
              value: _selectedYearCode,
              items: _years.map((y) => DropdownMenuItem(
                value: y['codigo'].toString(),
                child: Text(y['nome'] ?? '', overflow: TextOverflow.ellipsis),
              )).toList(),
              onChanged: (v) {
                setState(() { _selectedYearCode = v; });
                if (v != null) _fetchPrice(v);
              },
              icon: Icons.calendar_today_outlined,
              colors: colors,
            ),
          ],

          if (_loadingPrice)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 12),
                  Text('Buscando valor FIPE...'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    required IconData icon,
    required ColorScheme colors,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                hint: Text(hint, style: const TextStyle(fontSize: 14)),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
