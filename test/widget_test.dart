import 'package:edu_app/services/locale_service.dart';
import 'package:edu_app/theme/app_theme.dart';
import 'package:edu_app/widgets/stream_error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('StreamErrorView shows message and retry', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LocaleService(),
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: StreamErrorView(
              message: 'Load failed',
              onRetry: () => retried = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Load failed'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.refresh));
    expect(retried, isTrue);
  });
}
