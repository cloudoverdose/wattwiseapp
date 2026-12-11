import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/repositories/in_memory_user_repository.dart';
import 'package:wattwise/services/auth_service.dart';
import 'package:wattwise/services/sha256_password_hasher.dart';

void main() {
  testWidgets('WattWiseApp starts on Login and switches language and theme',
      (WidgetTester tester) async {
    final state = AppState(
      authService: AuthService(
        InMemoryUserRepository(),
        Sha256PasswordHasher(),
      ),
    );
    await tester.pumpWidget(WattWiseApp(state: state));

    expect(find.text('Continue as guest'), findsOneWidget);
    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pump();
    expect(find.text('Lanjut sebagai Guest'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pump();
    expect(state.themeMode, ThemeMode.dark);
  });
}
