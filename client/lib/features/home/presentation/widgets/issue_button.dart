// client/lib/features/home/presentation/widgets/issue_button.dart
import 'package:material_ui/material_ui.dart';

class IssueButton extends StatelessWidget {
  const IssueButton({
    super.key,
    required this.buttonTitle,
    required this.onTap,
    required this.buttonIcon,
  });

  final String buttonTitle;
  final void Function() onTap;
  final IconData buttonIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // No width here: the parent's Expanded decides how wide the button is.
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
          child: Column(
            children: [
              // Colour comes from the theme, so it shows in light mode too.
              Icon(buttonIcon, size: 28, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                buttonTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
