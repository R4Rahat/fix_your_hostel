import 'package:client/features/complaints/presentation/admin_complaints.dart';
import 'package:client/features/approvals/presentation/approval.dart';
import 'package:client/features/home/presentation/admin_widgets/home_components.dart';
import 'package:client/features/complaints/presentation/complaint_details/complaint_details.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/theme/app_colors.dart';
import 'package:client/core/storage/user_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:client/features/complaints/data/complaint_repository.dart';

class AdminHome extends ConsumerStatefulWidget {
  const AdminHome({super.key});

  @override
  ConsumerState<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends ConsumerState<AdminHome> {
  Map<String, dynamic>? admin;
  bool isAdminLoading = true;
  bool isComplaintsLoading = true;
  List<dynamic> _complaints = [];

  int getCount(String status) {
    int count = 0;
    for (final complaint in _complaints) {
      if (complaint?['status'] == status) {
        count++;
      }
    }
    return count;
  }

  void toComplaintDetails(Map<String, dynamic> complaint) async {
    final response = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => ComplaintDetails(complaint: complaint),
      ),
    );
    if (response == true) {
      fetchComplaints();
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAdmin();
    fetchComplaints();
  }

  Future<void> fetchAdmin() async {
    final adminData = await UserStorage.getUser();
    setState(() {
      admin = adminData;
      isAdminLoading = false;
    });
  }

  void fetchComplaints() async {
    try {
      final data = await ref.read(complaintRepositoryProvider).getComplaints();
      if (!mounted) return;
      setState(() {
        _complaints = data.map((c) => c.raw).toList();
        isComplaintsLoading = false;
      });
    } on ComplaintException catch (e) {
      if (!mounted) return;
      setState(() => isComplaintsLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final topComplaints =
        _complaints
            .where((c) => c['type'] == "public" && c['status'] == "pending")
            .toList()
          ..sort((a, b) {
            int votesA = (a['upvotes'] as List?)?.length ?? 0;
            int votesB = (b['upvotes'] as List?)?.length ?? 0;
            return votesB.compareTo(votesA);
          });

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AdminHomeAppBar(admin: admin),
      body: SafeArea(
        top: false,
        child: (isAdminLoading || isComplaintsLoading)
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;
                  final horizontalPadding = constraints.maxWidth >= 1200
                      ? 24.0
                      : 16.0;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Operational Status Eyebrow, Welcome Hero & Block Filter
                            AdminHeroHeader(
                              adminName: admin?['name']?.toString() ?? ' ',
                            ),
                            const SizedBox(height: 14),

                            // Metric KPI Grid (adapts: 4 in a row on wide, 2x2 on mobile)
                            AdminKpiGrid(
                              totalIssues: _complaints.length,
                              inProgressCount: getCount('in-progress'),
                              resolvedCount: getCount('resolved'),
                              pendingCount: getCount('pending'),
                              onComplaintsUpdated: fetchComplaints,
                            ),
                            const SizedBox(height: 22),

                            if (isWide)
                              // Dual-column desktop/tablet layout
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Left Column: Priority Grievances Feed
                                  Expanded(
                                    flex: 7,
                                    child: PriorityGrievancesSection(
                                      complaints: topComplaints,
                                      onComplaintTap: toComplaintDetails,
                                    ),
                                  ),
                                  const SizedBox(width: 24),

                                  // Right Column: Quick Administrative Actions & Duty Card
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AdminQuickActions(
                                          totalComplaints: _complaints.length,
                                          onViewAllComplaints: () async {
                                            final response =
                                                await Navigator.of(
                                                  context,
                                                ).push(
                                                  MaterialPageRoute(
                                                    builder: (ctx) =>
                                                        const AdminComplaint(),
                                                  ),
                                                );
                                            if (response == true) {
                                              fetchComplaints();
                                            }
                                          },
                                          onApproveRequests: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (ctx) =>
                                                    const Approval(),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 14),
                                        const EmergencyDutyCard(),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            else
                              // Mobile/Compact single column layout
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Priority Grievances Feed Section
                                  PriorityGrievancesSection(
                                    complaints: topComplaints,
                                    onComplaintTap: toComplaintDetails,
                                  ),
                                  const SizedBox(height: 16),

                                  // Quick Administrative Actions & Broadcast Button
                                  AdminQuickActions(
                                    totalComplaints: _complaints.length,
                                    onViewAllComplaints: () async {
                                      final response =
                                          await Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (ctx) =>
                                                  const AdminComplaint(),
                                            ),
                                          );
                                      if (response == true) {
                                        fetchComplaints();
                                      }
                                    },
                                    onApproveRequests: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (ctx) => const Approval(),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                ],
                              ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
