import 'package:flutter/material.dart';

class SymptomEntry {
  final String symptom;
  final String cause;
  final String severity;
  final String solution;

  const SymptomEntry({
    required this.symptom,
    required this.cause,
    required this.severity,
    required this.solution,
  });
}

class DiagnosticViewmodel extends ChangeNotifier {
  String _query = '';

  String get query => _query;

  static const List<SymptomEntry> _offlineDatabase = [
    SymptomEntry(
      symptom: 'Motor falhando',
      cause: 'Velas de ignição desgastadas ou cabos com defeito',
      severity: 'alta',
      solution: 'Substituir velas e verificar cabos de ignição imediatamente.',
    ),
    SymptomEntry(
      symptom: 'Fumaça preta no escapamento',
      cause: 'Mistura rica de combustível — bico injetor com defeito',
      severity: 'alta',
      solution: 'Limpar ou substituir bicos injetores. Verificar sensor MAP.',
    ),
    SymptomEntry(
      symptom: 'Fumaça branca no escapamento',
      cause: 'Queima de líquido de arrefecimento — junta do cabeçote',
      severity: 'crítica',
      solution: 'Parar o veículo e levar à oficina. Não usar até resolver.',
    ),
    SymptomEntry(
      symptom: 'Fumaça azul no escapamento',
      cause: 'Queima de óleo — anéis do pistão ou vedações gastas',
      severity: 'alta',
      solution: 'Verificar consumo de óleo. Fazer compressão do motor.',
    ),
    SymptomEntry(
      symptom: 'Barulho ao frear',
      cause: 'Pastilhas de freio gastas ou disco empenado',
      severity: 'crítica',
      solution: 'Substituir pastilhas e/ou discos imediatamente.',
    ),
    SymptomEntry(
      symptom: 'Volante treme ao frear',
      cause: 'Disco de freio empenado',
      severity: 'alta',
      solution: 'Tornear ou substituir os discos de freio.',
    ),
    SymptomEntry(
      symptom: 'Carro puxa para um lado',
      cause: 'Alinhamento descalibrado ou pneu calibrado errado',
      severity: 'média',
      solution: 'Fazer alinhamento e balanceamento. Verificar calibragem.',
    ),
    SymptomEntry(
      symptom: 'Vibração no volante',
      cause: 'Balanceamento incorreto ou cubo de roda com folga',
      severity: 'média',
      solution: 'Fazer balanceamento de rodas e verificar cubo.',
    ),
    SymptomEntry(
      symptom: 'Luz do motor acesa',
      cause: 'Falha em sensor ou sistema eletrônico',
      severity: 'alta',
      solution: 'Ler o código de falha com scanner OBD2 e resolver.',
    ),
    SymptomEntry(
      symptom: 'Temperatura alta',
      cause: 'Nível baixo de arrefecimento ou bomba d\'água com defeito',
      severity: 'crítica',
      solution: 'Desligar imediatamente e não abrir o radiador quente.',
    ),
    SymptomEntry(
      symptom: 'Bateria fraca',
      cause: 'Bateria antiga ou alternador com defeito',
      severity: 'alta',
      solution: 'Testar bateria e alternador. Substituir se necessário.',
    ),
    SymptomEntry(
      symptom: 'Cheiro de queimado',
      cause: 'Pastilhas de freio superaquecidas ou curto elétrico',
      severity: 'crítica',
      solution: 'Parar e inspecionar imediatamente. Evitar incêndio.',
    ),
    SymptomEntry(
      symptom: 'Vazamento de óleo',
      cause: 'Junta do carter ou vedações danificadas',
      severity: 'alta',
      solution: 'Identificar origem e substituir junta ou vedação.',
    ),
    SymptomEntry(
      symptom: 'Dificuldade para engatar marcha',
      cause: 'Embreagem desgastada ou cabo de embreagem frouxo',
      severity: 'alta',
      solution: 'Verificar embreagem e regular o cabo.',
    ),
    SymptomEntry(
      symptom: 'Ar condicionado não resfria',
      cause: 'Gás refrigerante baixo ou compressor com defeito',
      severity: 'baixa',
      solution: 'Recarregar o gás. Verificar compressor e condensador.',
    ),
    SymptomEntry(
      symptom: 'Barulho de motor ao acelerar',
      cause: 'Correia dentada desgastada ou tensor com defeito',
      severity: 'alta',
      solution: 'Verificar correia dentada. Substituir se necessário.',
    ),
    SymptomEntry(
      symptom: 'Suspensão estrala',
      cause: 'Buchas de bandeja gastas ou terminal de direção frouxo',
      severity: 'média',
      solution: 'Verificar buchas, terminais e amortecedores.',
    ),
    SymptomEntry(
      symptom: 'Consumo alto de combustível',
      cause: 'Velas gastas, filtros sujos ou injeção desregulada',
      severity: 'média',
      solution: 'Trocar velas, filtros de ar e combustível. Limpar injeção.',
    ),
    SymptomEntry(
      symptom: 'Pedal de freio mole',
      cause: 'Ar no sistema de freio ou fluido baixo',
      severity: 'crítica',
      solution: 'Sangrar o sistema de freio e verificar nível do fluido.',
    ),
    SymptomEntry(
      symptom: 'Direção pesada',
      cause: 'Nível baixo de fluido de direção hidráulica ou bomba com defeito',
      severity: 'média',
      solution: 'Verificar e completar fluido. Verificar bomba de direção.',
    ),
  ];

  List<SymptomEntry> get filtered {
    if (_query.trim().isEmpty) return _offlineDatabase;
    final q = _query.toLowerCase();
    return _offlineDatabase.where((e) {
      return e.symptom.toLowerCase().contains(q) ||
          e.cause.toLowerCase().contains(q) ||
          e.solution.toLowerCase().contains(q);
    }).toList();
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  Color severityColor(String severity) {
    switch (severity) {
      case 'crítica':
        return const Color(0xFFD32F2F);
      case 'alta':
        return const Color(0xFFEF6C00);
      case 'média':
        return const Color(0xFFF9A825);
      default:
        return const Color(0xFF388E3C);
    }
  }
}
