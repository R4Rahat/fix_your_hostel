import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:client/features/account/data/account_repository.dart';

class EditProfile extends ConsumerStatefulWidget {
  const EditProfile({super.key, required this.user});

  // the saved user, used to fill the fields with current values
  final Map<String, dynamic> user;

  @override
  ConsumerState<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends ConsumerState<EditProfile> {
  final _form = GlobalKey<FormState>();

  // "late" lets us read widget.user when setting the starting text
  late final _name = TextEditingController(text: widget.user['name']);
  late final _phone = TextEditingController(text: widget.user['phone']);
  late final _block = TextEditingController(text: widget.user['hostelBlock']);
  late final _room = TextEditingController(text: widget.user['roomNumber']);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _block.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(accountRepositoryProvider).updateProfile({
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'hostelBlock': _block.text.trim(),
        'roomNumber': _room.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated')));
      Navigator.pop(context);
    } on AccountException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // one helper, so the four fields are not written out four times
  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) => (value == null || value.trim().isEmpty)
            ? '$label cannot be empty'
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Details')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_name, 'Name'),
            _field(_phone, 'Phone', keyboard: TextInputType.phone),
            _field(_block, 'Hostel Block'),
            _field(_room, 'Room Number'),
            const SizedBox(height: 10),
            FilledButton(
              // null disables the button while saving
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
