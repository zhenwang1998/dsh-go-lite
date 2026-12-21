import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../workshop/workshop_http.dart';

/// The no-redirect HTTP transport used by GitHub's device flow. The Creative
/// Workshop's remote client was removed in batch 2; the account sign-in stays
/// for the pull-request panel.
final workshopHttpFactoryProvider = Provider<WorkshopHttp Function(Uri)>(
  (ref) => IoWorkshopHttp.new,
);
