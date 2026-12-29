import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/features/complaints/data/complaint_repository.dart';
import 'package:client/features/complaints/domain/complaint.dart';

final complaintsProvider = FutureProvider.autoDispose<List<Complaint>>(
  (ref) => ref.watch(complaintRepositoryProvider).getComplaints(),
  retry: (retryCount, error) => null,
);
