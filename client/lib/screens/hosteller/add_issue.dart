import 'package:client/class/issues.dart';
import 'package:client/screens/dialog_box.dart';
import 'package:client/screens/hosteller/widgets/form_widgets.dart';
import 'package:client/screens/hosteller/widgets/image_input.dart';
import 'package:client/services/api.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:io';

class AddIssue extends StatefulWidget {
  const AddIssue({super.key});

  @override
  State<AddIssue> createState() {
    return _AddIssue();
  }
}

class _AddIssue extends State<AddIssue> {
  bool isLoading = false;
  File? selectedImage;
  final _form = GlobalKey<FormState>();
  Categories? selectedCategory;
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
    if (selectedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please add the image')));
      return;
    }
    setState(() {
      isLoading = true;
    });

    final response = await Api.addComplaint({
      "title": titleController.text.trim(),
      "description": descriptionController.text.trim(),
      "type": "private",
      "image": selectedImage,
      "category": selectedCategory?.name,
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
        appBar: AppBar(title: const Text('Report an Issue')),
        body: FormPage(
          isLoading: isLoading,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FormHeader(
                  icon: Icons.build_circle_outlined,
                  title: 'Something needs fixing?',
                  subtitle: 'Only you and the hostel admin can see this.',
                ),
                const SectionLabel('Title'),
                TextFormField(
                  controller: titleController,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: formDecoration(context, 'e.g. Fan not working'),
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
                    'What is wrong, and where?',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Description cannot be empty';
                    }
                    return null;
                  },
                ),
                const SectionLabel('Category'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in Categories.values)
                      ChoiceChip(
                        label: Text(category.label),
                        selected: selectedCategory == category,
                        onSelected: (_) {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                      ),
                  ],
                ),
                const SectionLabel('Photo (required)'),
                ImageInput(
                  image: selectedImage,
                  hint: 'A clear photo helps fix it faster',
                  onChanged: (value) {
                    setState(() {
                      selectedImage = value;
                    });
                  },
                ),
                FormActions(
                  label: 'Submit Issue',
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