import 'dart:io';

import 'package:client/screens/dialog_box.dart';
import 'package:client/screens/hosteller/widgets/form_widgets.dart';
import 'package:client/screens/hosteller/widgets/image_input.dart';
import 'package:client/services/api.dart';
import 'package:material_ui/material_ui.dart';

class AddComplaint extends StatefulWidget {
  const AddComplaint({super.key});

  @override
  State<AddComplaint> createState() => _AddComplaintState();
}

class _AddComplaintState extends State<AddComplaint> {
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
    setState(() {
      isLoading = true;
    });
    final response = await Api.addComplaint({
      "title": titleController.text.trim(),
      "description": descriptionController.text.trim(),
      "image": selectedImage,
      "type": isPrivate ? "private" : "public",
    });
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
    if (response != null) {
      showDialog(
        context: context,
        builder: (context) {
          return DialogBox(
            message: "Complaint Submitted Successfully",
            onTap: () {
              Navigator.pop(context, true);
              Navigator.pop(context, true);
            },
          );
        },
      );
    } else {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit complaint. Please try again.'),
        ),
      );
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
