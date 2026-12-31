import 'package:client/features/home/presentation/admin_tabs.dart';
import 'package:client/features/home/presentation/hosteller_tabs.dart';
import 'package:client/features/auth/presentation/register.dart';
import 'package:client/core/storage/user_storage.dart';
import 'package:material_ui/material_ui.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late final Future<Map<String, dynamic>?> _user = UserStorage.getUser();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _user,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user?['role'] == 'admin') return Tabs();
        if (user?['isApproved'] == true) return HostellerTabs();
        return Register();
      },
    );
  }
}
