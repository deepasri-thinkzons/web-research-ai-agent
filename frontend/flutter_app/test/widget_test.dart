import 'package:flutter_test/flutter_test.dart';
import 'package:research_agent_ui/main.dart';

void main() {
  testWidgets('Research Agent dashboard launches', (WidgetTester tester) async {
    await tester.pumpWidget(const ResearchAgentApp());

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Welcome to your research workspace'), findsOneWidget);
  });
}
