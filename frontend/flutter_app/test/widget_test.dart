import 'package:flutter_test/flutter_test.dart';
import 'package:research_agent_ui/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    SharedPreferences.setMockInitialValues({});

    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-publishable-key',
    );
  });

  testWidgets('Researchly application launches', (WidgetTester tester) async {
    await tester.pumpWidget(const ResearchAgentApp());
    await tester.pump();

    expect(find.byType(ResearchAgentApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
