import 'package:client/core/constants/breakpoints.dart';
import 'package:client/features/complaints/presentation/widgets/issue_card.dart';
import 'package:client/features/complaints/presentation/complaint_details/complaint_details.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/features/complaints/data/complaint_repository.dart';
import 'package:client/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminComplaint extends ConsumerStatefulWidget {
  const AdminComplaint({super.key, this.initialStatus = 'all'});

  final String initialStatus;

  @override
  ConsumerState<AdminComplaint> createState() => _AdminComplaintState();
}

class _AdminComplaintState extends ConsumerState<AdminComplaint> {
  bool isComplaintsLoading = true;
  bool hasUpdated = false;
  List<dynamic> _complaints = [];

  List<String> selectedBlocks = [];
  String selectedVisibility = 'all';
  String selectedSort = 'recent';
  late String selectedStatus;

  final List<String> blocks = ['Block A', 'Block B', 'Block C', 'Block D'];
  String _blockKey(String? b) =>
      (b ?? '').toLowerCase().replaceAll('block', '').trim();

  List<dynamic> get _visibleComplaints {
    final wanted = selectedBlocks.map(_blockKey).toSet();
    final list = _complaints
        .where(
          (c) =>
              wanted.isEmpty ||
              wanted.contains(_blockKey(c['createdBy']?['hostelBlock'])),
        )
        .toList();

    int votes(c) => (c['upvotes'] as List?)?.length ?? 0;
    DateTime date(c) => DateTime.parse(c['createdAt']);

    list.sort(
      (a, b) => switch (selectedSort) {
        'votes' => votes(b).compareTo(votes(a)),
        'oldest' => date(a).compareTo(date(b)),
        _ => date(b).compareTo(date(a)),
      },
    );
    return list;
  }

  void fetchComplaints() async {
    setState(() {
      isComplaintsLoading = true;
    });
    try {
      final data = await ref
          .read(complaintRepositoryProvider)
          .getComplaints(
            type: selectedVisibility == 'all' ? null : selectedVisibility,
            status: selectedStatus == 'all' ? null : selectedStatus,
          );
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
  void initState() {
    super.initState();
    selectedStatus = widget.initialStatus;
    fetchComplaints();
  }

  void toComplaintDetails(Map<String, dynamic> complaint) async {
    final response = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => ComplaintDetails(complaint: complaint),
      ),
    );
    if (response == true) {
      setState(() => hasUpdated = true);
      fetchComplaints();
    }
  }

  // ── Quick filter chip tapped ──
  void _onChipStatusTap(String status) {
    setState(() => selectedStatus = status);
    fetchComplaints();
  }

  // ── Counts for chips ──
  int _countByStatus(String status) => status == 'all'
      ? _complaints.length
      : _complaints
            .where((c) => (c['status'] as String?)?.toLowerCase() == status)
            .length;

  int get _activeCount => _complaints.where((c) {
    final s = (c['status'] as String?)?.toLowerCase() ?? '';
    return s == 'pending' || s == 'in-progress';
  }).length;

  // ── Shared filter controls (used by both mobile sheet & wide sidebar) ──
  Widget _buildFilterSections({
    required void Function(VoidCallback) applyUpdate,
    required bool refetchOnChange,
  }) {
    Widget sectionLabel(String label) => Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 12,
        letterSpacing: 0.5,
        color: AppColors.onSurfaceVariant,
      ),
    );

    Widget chipRow<T>(
      List<T> items,
      T selected,
      String Function(T) label,
      void Function(T) onSelect,
    ) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items.map((item) {
          final isSelected = item == selected;
          return GestureDetector(
            onTap: () {
              applyUpdate(() => onSelect(item));
              if (refetchOnChange) fetchComplaints();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryAccent.withValues(alpha: 0.18)
                    : AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryAccent.withValues(alpha: 0.5)
                      : AppColors.outlineVariant.withValues(alpha: 0.3),
                  width: 0.9,
                ),
              ),
              child: Text(
                label(item),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          );
        }).toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Hostel Block ──
        sectionLabel('HOSTEL BLOCK'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: blocks.map((block) {
            final isSelected = selectedBlocks.contains(block);
            return GestureDetector(
              onTap: () {
                applyUpdate(() {
                  if (isSelected) {
                    selectedBlocks.remove(block);
                  } else {
                    selectedBlocks.add(block);
                  }
                });
                if (refetchOnChange) fetchComplaints();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryAccent.withValues(alpha: 0.18)
                      : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryAccent.withValues(alpha: 0.5)
                        : AppColors.outlineVariant.withValues(alpha: 0.3),
                    width: 0.9,
                  ),
                ),
                child: Text(
                  block,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 22),

        // ── Visibility ──
        sectionLabel('VISIBILITY'),
        const SizedBox(height: 10),
        chipRow(
          ['all', 'public', 'private'],
          selectedVisibility,
          (v) => v == 'all'
              ? 'All'
              : v == 'public'
              ? 'Public'
              : 'Private',
          (v) => selectedVisibility = v,
        ),
        const SizedBox(height: 22),

        // ── Status ──
        sectionLabel('STATUS'),
        const SizedBox(height: 10),
        chipRow(
          ['all', 'pending', 'in-progress', 'resolved'],
          selectedStatus,
          (v) => v == 'all'
              ? 'All'
              : v == 'in-progress'
              ? 'in-progress'
              : v[0].toUpperCase() + v.substring(1),
          (v) => selectedStatus = v,
        ),
        const SizedBox(height: 22),

        // ── Sort ──
        sectionLabel('SORT BY'),
        const SizedBox(height: 10),
        chipRow(
          ['recent', 'votes', 'oldest'],
          selectedSort,
          (v) => {
            'recent': 'Most Recent',
            'votes': 'Highest Votes',
            'oldest': 'Oldest First',
          }[v]!,
          (v) => selectedSort = v,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  void _clearFilters() {
    setState(() {
      selectedBlocks.clear();
      selectedVisibility = 'all';
      selectedStatus = 'all';
      selectedSort = 'recent';
    });
    fetchComplaints();
  }

  bool get _hasActiveFilters =>
      selectedBlocks.isNotEmpty ||
      selectedVisibility != 'all' ||
      selectedStatus != 'all' ||
      selectedSort != 'recent';

  // ── Filter bottom sheet (mobile) ──
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Filter & Sort',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Expanded(
                      child: SingleChildScrollView(
                        child: _buildFilterSections(
                          applyUpdate: setModalState,
                          refetchOnChange: false,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          fetchComplaints();
                        },
                        child: Text(
                          'Apply Filters',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader({required bool isWide}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 20 : 16, 12, isWide ? 20 : 8, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'Complaints',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (!isComplaintsLoading && _activeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.primaryAccent.withValues(alpha: 0.4),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      '$_activeCount Active',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              if (!isWide) ...[
                _HeaderIconBtn(
                  icon: Icons.filter_list_rounded,
                  onTap: _openFilterSheet,
                ),
                const SizedBox(width: 6),
              ],
              _HeaderIconBtn(
                icon: Icons.refresh_rounded,
                onTap: fetchComplaints,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintsList({required EdgeInsets padding}) {
    if (isComplaintsLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    final visible = _visibleComplaints;
    if (visible.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: AppColors.outline.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'No Complaints Found',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.onSurfaceVariant,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: padding,
      itemCount: visible.length,
      itemBuilder: (_, i) => IssueCard(
        complaint: visible[i],
        onTap: () => toComplaintDetails(visible[i]),
      ),
    );
  }

  Widget _buildFilterSidebar() {
    return Container(
      width: 276,
      margin: const EdgeInsets.fromLTRB(20, 12, 0, 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter & Sort',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              if (_hasActiveFilters)
                TextButton(
                  onPressed: _clearFilters,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    'Reset',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: _buildFilterSections(
                applyUpdate: setState,
                refetchOnChange: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chips = [
      ('all', 'All'),
      ('pending', 'Pending'),
      ('in-progress', 'in-progress'),
      ('resolved', 'Resolved'),
    ];

    Color getChipColor(String status) {
      switch (status) {
        case 'pending':
          return AppColors.tertiary;
        case 'in-progress':
          return AppColors.primary;
        case 'resolved':
          return AppColors.secondary;
        default:
          return AppColors.primaryAccent;
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, hasUpdated);
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceContainerLowest,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= Breakpoints.compact;

              if (isWide) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Breakpoints.maxContentWidth,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildFilterSidebar(),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(isWide: true),
                              const SizedBox(height: 12),
                              Expanded(
                                child: _buildComplaintsList(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    4,
                                    20,
                                    16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(isWide: false),
                  const SizedBox(height: 12),

                  // ── Quick-filter chips (compact horizontal scroll) ──
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: chips.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final (status, label) = chips[i];
                        final isActive = selectedStatus == status;
                        final chipColor = getChipColor(status);
                        final count = _countByStatus(status);

                        return GestureDetector(
                          onTap: () => _onChipStatusTap(status),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 13),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? (status == 'all'
                                        ? AppColors.primaryAccent
                                        : chipColor.withValues(alpha: 0.18))
                                  : AppColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isActive
                                    ? (status == 'all'
                                          ? AppColors.primaryAccent
                                          : chipColor.withValues(alpha: 0.45))
                                    : AppColors.outlineVariant.withValues(
                                        alpha: 0.3,
                                      ),
                                width: 0.9,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (status != 'all') ...[
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? chipColor
                                          : chipColor.withValues(alpha: 0.5),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                ],
                                Text(
                                  isComplaintsLoading
                                      ? label
                                      : '$label ($count)',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isActive
                                        ? (status == 'all'
                                              ? Colors.white
                                              : chipColor)
                                        : AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: _buildComplaintsList(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Small icon button for the header
class _HeaderIconBtn extends StatelessWidget {
  const _HeaderIconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            width: 0.8,
          ),
        ),
        child: Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}
