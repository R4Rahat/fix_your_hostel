import 'package:client/core/constants/breakpoints.dart';
import 'package:client/features/complaints/presentation/complaints_provider.dart';
import 'package:client/screens/hosteller/ComplaintDetails/complaint_details.dart';
import 'package:client/screens/hosteller/widgets/empty_list.dart';
import 'package:client/screens/hosteller/widgets/progress_indicator.dart';
import 'package:client/screens/hosteller/widgets/raise_card.dart';
import 'package:client/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/features/complaints/data/complaint_repository.dart';
import 'package:client/features/complaints/domain/complaint.dart';
import 'package:client/core/storage/user_storage.dart';

class MyIssues extends ConsumerStatefulWidget {
  const MyIssues({super.key});

  @override
  ConsumerState<MyIssues> createState() => _MyIssuesState();
}

class _MyIssuesState extends ConsumerState<MyIssues> {
  List<String> selectedBlocks = [];
  String selectedVisibility = "all";
  String selectedStatus = "all";

  bool isUserLoading = true;

  Map<String, dynamic>? user;
  @override
  void initState() {
    loadUser();
    super.initState();
  }

  Future<void> loadUser() async {
    var userData = await UserStorage.getUser();
    setState(() {
      user = userData;
      isUserLoading = false;
    });
    print("user data loged :${userData.toString()}");
  }

  List<Complaint> _myComplaints(List<Complaint> all) => all
      .where(
        (c) =>
            c.reporter.id == user?['id'] &&
            (selectedStatus == 'all' || c.status == selectedStatus),
      )
      .toList();

  Future<void> _refresh() async {
    try {
      ref.invalidate(complaintsProvider); // mark the old list as stale
      await ref.read(complaintsProvider.future);
    } catch (_) {
      // The error is already shown on screen by "when" below.
    }
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => page));
    // invalidate = "this data is old, fetch it again"
    if (mounted) ref.invalidate(complaintsProvider);
  }

  DropdownMenuItem<String> _buildItem(
    String value,
    String text,
    IconData icon,
  ) {
    return DropdownMenuItem(
      value: value,
      child: Row(
        children: [Icon(icon, size: 18), const SizedBox(width: 10), Text(text)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show a centered boxed loader while user or complaints are loading
    final complaintState = ref.watch(complaintsProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: AppBar(
        title: Text('My Issues'),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(30),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedStatus,
                icon: const Icon(Icons.expand_more, size: 20),
                borderRadius: BorderRadius.circular(12),
                dropdownColor: Theme.of(context).colorScheme.surface,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w500),

                items: [
                  _buildItem("all", "All", Icons.list),
                  _buildItem("pending", "Pending", Icons.hourglass_bottom),
                  _buildItem("in-progress", "in-progress", Icons.sync),
                  _buildItem("resolved", "Resolved", Icons.check_circle),
                ],

                onChanged: (value) {
                  setState(() {
                    selectedStatus = value!;
                  });
                },
              ),
            ),
          ),
          SizedBox(width: 20),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: Breakpoints.maxContentWidth,
              ),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                children: [
                  ...complaintState.when(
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
                      final complaints = _myComplaints(all);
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
