import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:atividade_prova/main.dart' as app;

void main() {
  // Inicializa o binding dos testes de integração
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Database Integration Tests', () {
    testWidgets('App launches and shows Firebase connection structure', (WidgetTester tester) async {
      // Act: Roda a função main do app para startar a aplicação
      app.main();
      
      // Aguarda os frames carregarem
      await tester.pumpAndSettle();

      // Assert: Verifica se o app subiu corretamente verificando componentes base na tela
      // Isso prova que o Firebase.initializeApp() não crashou e a UI foi construída
      expect(find.byType(app.MyApp), findsOneWidget);
      
      // Como o banco de integração real exige autenticação (baseado no AuthService do BaseDao),
      // testes mais profundos de leitura/escrita no BD precisariam fazer o login 
      // automatizado ou apontar para o Firebase Emulator (Localhost).
      // Este é o esqueleto base "básico".
    });
  });
}
