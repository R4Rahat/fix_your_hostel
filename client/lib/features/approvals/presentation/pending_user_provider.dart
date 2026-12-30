import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/features/approvals/data/approval_repository.dart';
import 'package:client/features/approvals/domain/pending_user.dart';

final pendingUsersProvider = FutureProvider.autoDispose<List<PendingUser>>(
  (ref) => ref.watch(approvalRepositoryProvider).getPendingUsers(),
  retry: (retryCount, error) => null,
);