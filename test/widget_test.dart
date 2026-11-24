import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_document_request/main.dart';

void main() {
  testWidgets('Student login screen displays correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudentDocumentApp());

    expect(find.text('STUDENT PORTAL'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Student ID'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('LOG IN'), findsOneWidget);
    expect(find.text('New student? Create an account'), findsOneWidget);
  });

  testWidgets('Login shows validation when fields are empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudentDocumentApp());

    final loginButton = find.text('LOG IN');

    // Scroll until the login button is visible.
    await tester.ensureVisible(loginButton);
    await tester.pumpAndSettle();

    // Tap the login button.
    await tester.tap(loginButton);
    await tester.pump();

    // Verify the validation message.
    expect(
      find.text('Please enter your Student ID and password.'),
      findsOneWidget,
    );
  });

  testWidgets('Password visibility button works', (WidgetTester tester) async {
    await tester.pumpWidget(const StudentDocumentApp());

    expect(find.byIcon(Icons.visibility_off), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();

    expect(find.byIcon(Icons.visibility), findsOneWidget);
  });
}
