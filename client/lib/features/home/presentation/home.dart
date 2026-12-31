// client/lib/features/home/presentation/home.dart
import 'package:client/core/constants/breakpoints.dart';
import 'package:client/features/complaints/presentation/add_complaint.dart';
import 'package:client/features/complaints/presentation/add_issue.dart';
import 'package:client/features/complaints/presentation/complaint_details/complaint_details.dart';
import 'package:client/core/widgets/empty_list.dart';
import 'package:client/features/home/presentation/widgets/issue_button.dart';
import 'package:client/core/widgets/progress_indicator.dart';
import 'package:client/features/complaints/presentation/widgets/raise_card.dart';
import 'package:client/features/complaints/data/complaint_repository.dart';
import 'package:client/features/complaints/domain/complaint.dart';
import 'package:client/features/complaints/presentation/complaints_provider.dart';
import 'package:client/core/storage/user_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  Map<String, dynamic>? user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // The saved user comes from local storage. Complaints come from the provider.
  Future<void> _loadUser() async {
    final userData = await UserStorage.getUser();
    if (!mounted) return;
    setState(() => user = userData);
  }

  // Pull to refresh: fetch the list again and wait for it to finish.
  Future<void> _refresh() async {
    try {
      ref.invalidate(complaintsProvider); // mark the old list as stale
      await ref.read(complaintsProvider.future);
    } catch (_) {
      // The error is already shown on screen by "when" below.
    }
  }

  // One function for every "open a screen, then refresh" action.
  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => page));
    // invalidate = "this data is old, fetch it again"
    if (mounted) ref.invalidate(complaintsProvider);
  }

  // Only public, unresolved complaints from my own block.
  List<Complaint> _blockComplaints(List<Complaint> all) => all
      .where(
        (c) =>
            !c.isPrivate &&
            c.status != 'resolved' &&
            c.reporter.hostelBlock == user?['hostelBlock'],
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // watch = rebuild this screen when the data changes
    final complaintsState = ref.watch(complaintsProvider);
    final name = user?['name']?.toString() ?? '';

    return Scaffold(
      body: SafeArea(
        // Pull down to reload the list.
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: Center(
            child: ConstrainedBox(
              // Stops the content stretching too wide on tablets.
              constraints: const BoxConstraints(
                maxWidth: Breakpoints.maxContentWidth,
              ),
              // ListView scrolls by itself, so no SingleChildScrollView needed.
              child: ListView(
                // Lets pull-to-refresh work even when the list is short.
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  // Greeting
                  Text(
                    name.isEmpty ? 'Hello' : 'Hello, $name',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'What would you like to report?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // The two main actions, sharing the width equally.
                  Row(
                    children: [
                      Expanded(
                        child: IssueButton(
                          buttonTitle: 'My Room',
                          buttonIcon: Icons.bed_outlined,
                          onTap: () => _open(const AddIssue()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: IssueButton(
                          buttonTitle: 'Hostel',
                          buttonIcon: Icons.apartment,
                          onTap: () => _open(const AddComplaint()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Open issues in your block',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Show exactly one of: loading, error, empty message, or cards.
                  ...complaintsState.when(
                    loading: () => const [
                      Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: ProgressIndicatoring()),
                      ),
                    ],
                    error: (error, _) => [
                      Padding(
                        padding: const EdgeInsets.only(top: 80),
                        child: EmptyList(
                          message: error is ComplaintException
                              ? error.message
                              : 'Something went wrong',
                        ),
                      ),
                    ],
                    data: (all) {
                      final complaints = _blockComplaints(all);
                      if (complaints.isEmpty) {
                        return const [
                          Padding(
                            padding: EdgeInsets.only(top: 80),
                            child: EmptyList(message: 'No open issues'),
                          ),
                        ];
                      }
                      return [
                        for (final complaint in complaints)
                          RaisedCard(
                            // the old widgets still expect a Map
                            complaint: complaint.raw,
                            onTap: () => _open(
                              ComplaintDetails(complaint: complaint.raw),
                            ),
                          ),
                      ];
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
