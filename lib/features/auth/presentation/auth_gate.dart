import 'package:flutter/material.dart';

import '../../roadmap/presentation/roadmap_screen.dart';
import '../data/auth_service.dart';
import 'sign_in_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.authService});

  final AuthService? authService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _auth = widget.authService ?? AuthService();
  late final Stream<String?> _userIds = _auth.userIds;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: _userIds,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Authentication error: ${snapshot.error}'),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final userId = snapshot.data;
        if (userId == null) return SignInScreen(authService: _auth);
        return RoadmapScreen(key: ValueKey(userId), onSignOut: _auth.signOut);
      },
    );
  }
}
