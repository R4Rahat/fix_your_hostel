import 'package:client/core/utils/phone.dart';
import 'package:material_ui/material_ui.dart';

// Admin version of RaisedCard: same layout, plus what the admin needs.
class IssueCard extends StatelessWidget {
  const IssueCard({super.key, required this.complaint, required this.onTap});

  final Map<String, dynamic>? complaint;
  final VoidCallback onTap;

  // Each status has its own label and colour, same as RaisedCard.
  (String, Color) _statusStyle(String? status) => switch (status) {
    'pending' => ('Pending', Colors.orange),
    'in-progress' => ('In Progress', Colors.blue),
    'resolved' => ('Resolved', Colors.green),
    _ => ('Unknown', Colors.grey),
  };

 

  // Turns the server's date into dd/mm/yyyy.
  String _date(String? value) {
    final date = DateTime.tryParse(value ?? '')?.toLocal();
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final smallMuted = theme.textTheme.bodySmall?.copyWith(color: muted);

    final (statusLabel, statusColor) = _statusStyle(complaint?['status']);
  

    final student = complaint?['createdBy'];
    final name = student?['name'] ?? 'Unknown';
    final phone = student?['phone']?.toString() ?? '';
    final room = student?['roomNumber'];

    // Skip anything that is missing, then join the rest with dots.
    final location = [
      'Block ${student?['hostelBlock']}',
      if (room != null) 'Room $room',
      student?['rollNo'],
    ].nonNulls.join('  • ');

    final info = [
      complaint?['type'] == 'private' ? 'Private' : 'Public',
      complaint?['category'],
      _date(complaint?['createdAt']),
      if (complaint?['type'] == 'public')
        '${(complaint?['upvotes'] as List?)?.length ?? 0} upvotes',
    ].nonNulls.where((item) => item != '').join(' • ');

    Widget badge(String label, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: color),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: title and status
              Row(
                children: [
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
                  badge(statusLabel, statusColor),
                ],
              ),
              const SizedBox(height: 8),

              // Description preview
              Text(
                complaint?['description'] ?? 'No Description',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: 10),

              Text(info, style: smallMuted),
              const Divider(height: 20),

              // Who raised it, where they are, and a call button
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Raised by $name', style: smallMuted),
                        SizedBox(height: 5),
                        if (location.isNotEmpty)
                          Text(location, style: smallMuted),
                      ],
                    ),
                  ),
                  if (phone.isNotEmpty)
                    IconButton(
                      tooltip: 'Call student',
                      onPressed: () => callNumber(phone),
                      icon: const Icon(Icons.call),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
