import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/result.dart';
import '../../../core/time/day_key.dart';
import '../../auth/auth.dart';
import '../data/water_repository.dart';
import '../models/water_entry.dart';

/// Today's water entries, newest first. Re-subscribes automatically when
/// [todayProvider] rolls over at midnight or the signed-in user changes.
final waterEntriesProvider = StreamProvider<List<WaterEntry>>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  final day = ref.watch(todayProvider);
  if (uid == null) return Stream.value(const <WaterEntry>[]);
  return ref.watch(waterRepositoryProvider).watchEntries(uid, day);
});

/// Today's running total in millilitres, denormalised on the day document.
final waterTotalMlProvider = StreamProvider<int>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  final day = ref.watch(todayProvider);
  if (uid == null) return Stream.value(0);
  return ref.watch(waterRepositoryProvider).watchTotalMl(uid, day);
});

/// Only the in-flight state of a log/undo action. The data itself lives in
/// the streams above, which keep updating on their own; this just tells the
/// UI "disable the buttons" and "show this error", mirroring
/// `ProfileFormState`.
@immutable
class WaterActionState {
  const WaterActionState({this.isPending = false, this.error});

  final bool isPending;
  final AppException? error;

  @override
  bool operator ==(Object other) =>
      other is WaterActionState &&
      other.isPending == isPending &&
      other.error == error;

  @override
  int get hashCode => Object.hash(isPending, error);
}

class WaterActionController extends Notifier<WaterActionState> {
  @override
  WaterActionState build() => const WaterActionState();

  void clearError() {
    if (state.error != null) state = const WaterActionState();
  }

  Future<void> logCup(int amountMl) async {
    if (state.isPending) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;

    state = const WaterActionState(isPending: true);
    final result = await ref.read(waterRepositoryProvider).logCup(
          uid: uid,
          day: ref.read(todayProvider),
          amountMl: amountMl,
        );
    if (!ref.mounted) return;
    state = switch (result) {
      Success() => const WaterActionState(),
      Failure(:final error) => WaterActionState(error: error),
    };
  }

  Future<void> undo(WaterEntry entry) async {
    if (state.isPending) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;

    state = const WaterActionState(isPending: true);
    final result = await ref.read(waterRepositoryProvider).undoEntry(
          uid: uid,
          day: ref.read(todayProvider),
          entryId: entry.id,
          amountMl: entry.amountMl,
        );
    if (!ref.mounted) return;
    state = switch (result) {
      Success() => const WaterActionState(),
      Failure(:final error) => WaterActionState(error: error),
    };
  }
}

final waterActionControllerProvider =
    NotifierProvider<WaterActionController, WaterActionState>(
  WaterActionController.new,
  isAutoDispose: true,
);
