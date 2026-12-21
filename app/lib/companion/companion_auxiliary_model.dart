// A short text-only model round outside a companion turn: the hive's news and
// other companion-owned lines use her own route (a third-party model included),
// falling back to the phone's route when she has no Host session.

import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/companion_agent_state.dart' show companionAgentMemoryTransportProvider, companionAgentProvider;
import 'companion_memory_worker.dart' show CompanionMemoryTransport;

/// The transport used for short auxiliary lines; tests can substitute a fake.
typedef CompanionAuxiliaryRoute = Future<CompanionMemoryTransport?> Function();

final companionAuxiliaryRouteProvider = Provider<CompanionAuxiliaryRoute>(
  (ref) => () async => ref.read(companionAgentProvider).auxiliaryRoute(),
);

/// Asks her auxiliary route for a short reply. Throws when there is no model or
/// the round was cancelled; callers fall back to their plain wording.
Future<String> companionAuxiliaryReply(
  Ref ref, {
  required String system,
  required String input,
  required int maxTokens,
  Future<void>? cancelled,
}) async {
  final CompanionMemoryTransport transport =
      await ref.read(companionAuxiliaryRouteProvider)() ?? ref.read(companionAgentMemoryTransportProvider);
  if (!transport.configured) throw StateError('no model');
  final random = Random.secure();
  final requestId = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  final reply = await transport.call(
    requestId: 'companion-aux-$requestId',
    category: 'followup',
    system: system,
    input: input,
    maxTokens: maxTokens,
    cancelled: cancelled ?? Completer<void>().future,
    onDispatchUncertain: () {},
    onSent: () {},
    onUsage: (_) {},
  );
  if (!reply.complete || (reply.terminal != 'complete' && reply.terminal != 'max_tokens')) {
    throw StateError('short reply unavailable');
  }
  return reply.text;
}
