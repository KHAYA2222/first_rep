import 'package:firebase_auth/firebase_auth.dart';
import 'package:first_rep/features/auth/data/auth_service.dart';
import 'package:first_rep/features/auth/presentation/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthService implements AuthService {
  String? action;
  String? email;
  String? password;
  bool failSignIn = false;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    if (failSignIn) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Invalid credentials',
      );
    }
    action = 'sign-in';
    this.email = email;
    this.password = password;
  }

  @override
  Future<void> createAccount(String email, String password) async {
    action = 'create';
    this.email = email;
    this.password = password;
  }

  @override
  Future<void> signInWithGoogle() async => action = 'google';

  @override
  Future<void> resetPassword(String email) async {
    action = 'reset';
    this.email = email;
  }

  @override
  Future<void> signOut() async {}

  @override
  Stream<String?> get userIds => const Stream.empty();
}

void main() {
  late FakeAuthService auth;

  setUp(() => auth = FakeAuthService());

  Future<void> showScreen(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: SignInScreen(authService: auth)));
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('validates input and signs in with trimmed email', (
    tester,
  ) async {
    await showScreen(tester);
    await tapVisible(tester, find.text('Sign in'));
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      ' user@example.com ',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'long-password');
    await tapVisible(tester, find.text('Sign in'));
    expect(auth.action, 'sign-in');
    expect(auth.email, 'user@example.com');
    expect(auth.password, 'long-password');
  });

  testWidgets('creates an account and reports authentication errors', (
    tester,
  ) async {
    await showScreen(tester);
    await tapVisible(tester, find.text('Need an account? Create one'));
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'long-password');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    expect(auth.action, 'create');

    await tapVisible(tester, find.text('Already have an account? Sign in'));
    auth.failSignIn = true;
    await tapVisible(tester, find.text('Sign in'));
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('supports Google sign-in and password reset', (tester) async {
    await showScreen(tester);
    await tapVisible(tester, find.text('Continue with Google'));
    expect(auth.action, 'google');
    await tapVisible(tester, find.text('Forgot password?'));
    expect(
      find.text('Enter your email address to reset your password.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tapVisible(tester, find.text('Forgot password?'));
    expect(auth.action, 'reset');
    expect(auth.email, 'user@example.com');
    expect(
      find.text(
        'If an account exists for this email, a reset link has been sent.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('password visibility can be toggled on a compact screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await showScreen(tester);

    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isTrue,
    );
    await tapVisible(tester, find.byTooltip('Show password'));
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isFalse,
    );
    await tapVisible(tester, find.byTooltip('Hide password'));
    expect(
      tester.widget<EditableText>(find.byType(EditableText).at(1)).obscureText,
      isTrue,
    );
    await tapVisible(tester, find.text('Need an account? Create one'));
    expect(find.text('Create your account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
