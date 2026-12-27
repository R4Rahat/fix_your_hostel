// client/lib/screens/hosteller/change_password.dart
import 'package:client/services/user.dart';
import 'package:material_ui/material_ui.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);

    final error = await UserApi.changePassword(_current.text, _new.text);

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? 'Password changed')));
    if (error == null) Navigator.pop(context);
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?) validator,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: true, // hides the password
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(
              _current,
              'Current password',
              (v) => (v ?? '').isEmpty ? 'Enter your current password' : null,
            ),
            _field(
              _new,
              'New password',
              (v) => (v ?? '').length < 6 ? 'Use at least 6 characters' : null,
            ),
            _field(
              _confirm,
              'Confirm new password',
              (v) => v != _new.text ? 'Passwords do not match' : null,
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Change Password'),
            ),
          ],
        ),
      ),
    );
  }
}
