// client/lib/features/complaints/presentation/widgets/raise_card.dart
import 'package:material_ui/material_ui.dart';

class RaisedCard extends StatelessWidget {
  const RaisedCard({super.key, required this.complaint, required this.onTap});

  final Map<String, dynamic>? complaint;
  final void Function() onTap;

  // Each status has its own label and colour, decided in one place.
  (String, Color) _statusStyle(String? status) => switch (status) {
    'pending' => ('Pending', Colors.orange),
    'in-progress' => ('In Progress', Colors.blue),
    'resolved' => ('Resolved', Colors.green),
    _ => ('Unknown', Colors.grey),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    // A "record": two values returned together.
    final (label, color) = _statusStyle(complaint?['status']);

    // Card gives the background and rounded corners for us.
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the corners
      child: InkWell(
        onTap: onTap, // InkWell is like GestureDetector, with a ripple
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: title on the left, status on the right
              Row(
                children: [
                  // Expanded takes the leftover space, so long titles
                  // end with "..." and never overflow.
                  Expanded(
                    child: Text(
                      complaint?['title'] ?? 'No Title',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Row 2: a short preview of the description
              Text(
                complaint?['description'] ?? 'No Description',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: 10),

              // Row 3: who raised it. "?." avoids a crash if it is missing.
              Text(
                'Raised by ${complaint?['createdBy']?['name'] ?? 'Unknown'}',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
