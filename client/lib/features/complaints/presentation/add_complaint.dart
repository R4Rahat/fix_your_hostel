import 'dart:io';
import 'package:client/core/widgets/dialog_box.dart';
import 'package:client/features/complaints/presentation/widgets/form_widgets.dart';
import 'package:client/features/complaints/presentation/widgets/image_input.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:client/features/complaints/data/complaint_repository.dart';
class AddComplaint extends ConsumerStatefulWidget {
  const AddComplaint({super.key});

  @override
  ConsumerState<AddComplaint> createState() => _AddComplaintState();
}

class _AddComplaintState extends ConsumerState<AddComplaint> {
  bool isLoading = false;
  File? selectedImage;

  final _form = GlobalKey<FormState>();
  bool isPrivate = false;
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  void _submit() async {
    var isValid = _form.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields correctly.'),
        ),
      );
      return;
    }
     setState(() => isLoading = true);
try {
  await ref.read(complaintRepositoryProvider).createComplaint(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        type: isPrivate?'private':'public',
        image: selectedImage,
      );
  if (!mounted) return;
  showDialog(
    context: context,
    builder: (context) => DialogBox(
      message: 'Complaint Submitted Successfully',
      onTap: () {
        Navigator.pop(context, true);
        Navigator.pop(context, true);
      },
    ),
  );
} on ComplaintException catch (e) {
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.message)),
  );
} finally {
  if (mounted) setState(() => isLoading = false);
}
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
        appBar: AppBar(title: const Text('Raise a Complaint')),
        body: FormPage(
          isLoading: isLoading,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FormHeader(
                  icon: Icons.campaign_outlined,
                  title: 'Tell us what happened',
                  subtitle: 'Choose who can see your complaint below.',
                ),
                const SectionLabel('Title'),
                TextFormField(
                  controller: titleController,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: formDecoration(context, 'Enter a short title'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title cannot be empty';
                    }
                    return null;
                  },
                ),
                const SectionLabel('Description'),
                TextFormField(
                  controller: descriptionController,
                  maxLength: 200,
                  minLines: 4,
                  maxLines: 8,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: formDecoration(
                    context,
                    'Describe the complaint in detail',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Description cannot be empty';
                    }
                    return null;
                  },
                ),
                const SectionLabel('Who can see this?'),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.public),
                        label: Text('Public'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.lock_outline),
                        label: Text('Private'),
                      ),
                    ],
                    selected: {isPrivate},
                    onSelectionChanged: (selection) {
                      setState(() {
                        isPrivate = selection.first;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isPrivate
                      ? 'Visible only to you and the hostel admin.'
                      : 'Visible to all hostellers and the admin.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SectionLabel('Photo (optional)'),
                ImageInput(
                  image: selectedImage,
                  onChanged: (value) {
                    setState(() {
                      selectedImage = value;
                    });
                  },
                ),
                FormActions(
                  label: 'Submit Complaint',
                  isLoading: isLoading,
                  onSubmit: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
