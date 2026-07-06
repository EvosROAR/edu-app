import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/locale_service.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';

/// Blocks admin CMS screens unless `admins/{uid}` exists in Firestore.
/// Firestore rules still enforce writes — this is defense-in-depth for UI.
class AdminGate extends StatelessWidget {
  final Widget child;

  const AdminGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.read<AuthService>().currentUser?.uid;
    if (uid == null) {
      return Scaffold(
        body: Center(child: Text(l10n.adminSignInRequired)),
      );
    }

    final admin = context.read<AdminService>();
    return StreamBuilder<bool>(
      stream: admin.watchIsAdmin(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.data != true) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.adminShort)),
            body: Center(child: Text(l10n.adminAccessDenied)),
          );
        }
        return child;
      },
    );
  }
}

/// Pushes [screen] wrapped in [AdminGate].
void pushAdminScreen(BuildContext context, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => AdminGate(child: screen)),
  );
}
