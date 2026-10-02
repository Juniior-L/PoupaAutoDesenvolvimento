import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class FipeService {
  static const String _base = 'https://parallelum.com.br/fipe/api/v1';

  Future<List<Map<String, dynamic>>> getBrands(String vehicleType) async {
    try {
      final res = await http.get(Uri.parse('$_base/$vehicleType/marcas'));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        return data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('FIPE getBrands error: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getModels(
    String vehicleType,
    String brandCode,
  ) async {
    try {
      final res = await http.get(
        Uri.parse('$_base/$vehicleType/marcas/$brandCode/modelos'),
      );
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final modelos = data['modelos'] as List;
        return modelos.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('FIPE getModels error: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getYears(
    String vehicleType,
    String brandCode,
    String modelCode,
  ) async {
    try {
      final res = await http.get(
        Uri.parse(
          '$_base/$vehicleType/marcas/$brandCode/modelos/$modelCode/anos',
        ),
      );
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        return data.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('FIPE getYears error: $e');
    }
    return [];
  }

  Future<Map<String, dynamic>?> getPrice(
    String vehicleType,
    String brandCode,
    String modelCode,
    String yearCode,
  ) async {
    try {
      final res = await http.get(
        Uri.parse(
          '$_base/$vehicleType/marcas/$brandCode/modelos/$modelCode/anos/$yearCode',
        ),
      );
      if (res.statusCode == 200) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('FIPE getPrice error: $e');
    }
    return null;
  }

  double parseFipePrice(String valorStr) {
    final cleaned = valorStr
        .replaceAll('R\$', '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    return double.tryParse(cleaned) ?? 0.0;
  }
}
