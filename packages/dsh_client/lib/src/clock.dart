/// The one process-local monotonic clock used by transport receipts. Consumers
/// with another clock use receipt age, never the remote or UTC timestamp.
final _monotonic = Stopwatch()..start();
int monotonicMs() => _monotonic.elapsedMilliseconds;
