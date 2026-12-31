import 'package:client/core/constants/breakpoints.dart';
import 'package:client/features/approvals/presentation/widgets/approval_components.dart';
import 'package:client/core/widgets/dialog_box.dart';
import 'package:client/core/widgets/progress_indicator.dart';
import 'package:client/features/approvals/data/approval_repository.dart';
import 'package:client/features/approvals/domain/pending_user.dart';
import 'package:client/features/approvals/presentation/pending_user_provider.dart';
import 'package:client/core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class Approval extends ConsumerStatefulWidget {
  const Approval({super.key});

  @override
  ConsumerState<Approval> createState() => _ApprovalState();
}

class _ApprovalState extends ConsumerState<Approval> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      ref.invalidate(pendingUsersProvider);
      await ref.read(pendingUsersProvider.future);
    } catch (_) {
      // The error is shown on screen by "when" in build.
    }
  }

  // Approve and reject share the same steps, so they use one function.
  Future<void> _act(Future<void> Function() action, String success) async {
    try {
      await action();
      if (!mounted) return;
      ref.invalidate(pendingUsersProvider); // fetch the new list
      showDialog(
        context: context,
        builder: (context) => DialogBox(
          message: success,
          onTap: () => Navigator.pop(context),
        ),
      );
    } on ApprovalException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  List<String> _availableFilters(List<PendingUser> users) {
    final blocks = <String>{};
    for (final u in users) {
      final block = u.hostelBlock.trim();
      if (block.isNotEmpty) blocks.add(block);
    }
    return ['All', ...blocks];
  }

  Map<String, int> _filterCounts(List<PendingUser> users) {
    final counts = <String, int>{'All': users.length};
    for (final u in users) {
      final block = u.hostelBlock.trim();
      if (block.isNotEmpty) counts[block] = (counts[block] ?? 0) + 1;
    }
    return counts;
  }

  List<PendingUser> _filteredUsers(List<PendingUser> users) {
    final query = _searchController.text.trim().toLowerCase();
    return users.where((u) {
      final matchesSearch =
          query.isEmpty ||
          [u.name, u.email, u.rollNo, u.hostelBlock, u.roomNumber].any(
            (field) => field.toLowerCase().contains(query),
          );
      final matchesBlock =
          _selectedFilter == 'All' || u.hostelBlock.trim() == _selectedFilter;
      return matchesSearch && matchesBlock;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final usersState = ref.watch(pendingUsersProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: ApprovalAppBar(onRefresh: _refresh),
      body: usersState.when(
        loading: () => const Center(child: ProgressIndicatoring()),
        error: (error, _) => Center(
          child: Text(
            error is ApprovalException ? error.message : 'Something went wrong',
          ),
        ),
        data: (users) {
          final visible = _filteredUsers(users);
          return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surfaceContainer,
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Breakpoints.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Queue Operational Strip
                        ApprovalQueueBanner(
                          pendingCount: users.length,
                          subtitle: 'Hostel Block Intake & Verification',
                        ),
                        const SizedBox(height: 16),

                        // Search & Filter Controls
                        ApprovalSearchAndFilter(
                          searchController: _searchController,
                          onSearchChanged: (val) {
                            setState(() {});
                          },
                          selectedFilter: _selectedFilter,
                          availableFilters: _availableFilters(users),
                          filterCounts: _filterCounts(users),
                          onFilterSelected: (filter) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        if (visible.isEmpty)
                          ApprovalEmptyState(
                            isFiltered:
                                users.isNotEmpty,
                            onRefresh: _refresh,
                          )
                        else
                          ListView.builder(
                            itemCount: visible.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final student = visible[index];
                              return StudentApprovalCard(
                                key: ValueKey(student.id),
                                student: student.raw,
                                onApprove: () => _act(
                                  () => ref
                                      .read(approvalRepositoryProvider)
                                      .approve(student.id),
                                  'User has been approved successfully!!',
                                ),
                                onReject: () => _act(
                                  () => ref
                                      .read(approvalRepositoryProvider)
                                      .reject(student.id),
                                  'User has been deleted successfully!!',
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            );
        },
      ),
    );
  }
}