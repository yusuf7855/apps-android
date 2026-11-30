import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../storage/kv_store.dart';
import 'remote_config.dart';
import 'session_tracker.dart';

/// Asks for a store rating only at happy moments and only for engaged users.
/// Ratings drive store ranking, which drives organic downloads.
class ReviewService {
  ReviewService({
    required KvStore kv,
    required SessionTracker session,
    required RemoteConfig Function() remote,
    required StoreLinks links,
    required void Function(String name, Map<String, Object?> props) log,
    InAppReview? inAppReview,
    this.enabled = true,
  }) : _kv = kv,
       _session = session,
       _remote = remote,
       _links = links,
       _log = log,
       _review = inAppReview ?? InAppReview.instance;

  static const _countKey = 'review_prompt_count';
  static const _lastKey = 'review_prompt_last';

  final KvStore _kv;
  final SessionTracker _session;
  final RemoteConfig Function() _remote;
  final StoreLinks _links;
  final void Function(String, Map<String, Object?>) _log;
  final InAppReview _review;

  /// False for apps for children (no prompts that lead out of the app).
  final bool enabled;

  /// Pure eligibility check (unit tested).
  bool isEligible({DateTime? now}) {
    if (!enabled) return false;
    final cfg = _remote().review;
    final current = now ?? DateTime.now();
    final count = _kv.getInt(_countKey) ?? 0;
    if (count >= cfg.maxPrompts) return false;
    if (_session.sessionCount < cfg.minSessions) return false;
    if (_session.daysSinceInstall(now: current) < cfg.minDays) return false;
    final last = _kv.getDate(_lastKey);
    if (last != null && current.difference(last).inDays < cfg.cooldownDays) {
      return false;
    }
    return true;
  }

  /// Call right after a positive moment (goal reached, streak milestone).
  Future<bool> maybeRequestReview({String trigger = 'unknown'}) async {
    if (kIsWeb || !isEligible()) return false;
    try {
      if (!await _review.isAvailable()) return false;
      await _kv.increment(_countKey);
      await _kv.set(_lastKey, DateTime.now());
      _log('review_prompt', {'trigger': trigger});
      await _review.requestReview();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// "Rate us" button: opens the store page directly.
  Future<void> openStoreListing() async {
    _log('rate_tap', const {});
    try {
      if (!kIsWeb) {
        await _review.openStoreListing(appStoreId: _links.appStoreId);
        return;
      }
    } catch (_) {}
    final url = _links.storeUrl;
    if (url != null) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }
}
