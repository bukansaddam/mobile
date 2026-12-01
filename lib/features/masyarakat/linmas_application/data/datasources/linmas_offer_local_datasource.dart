import 'package:shared_preferences/shared_preferences.dart';

abstract class LinmasOfferLocalDatasource {
  bool shouldShowHomeOffer(int userId, {DateTime? now});

  Future<void> snoozeOffer(
    int userId, {
    DateTime? now,
    Duration cooldown = const Duration(days: 7),
  });

  Future<void> dismissOfferPermanently(int userId);
}

class LinmasOfferLocalDatasourceImpl implements LinmasOfferLocalDatasource {
  final SharedPreferences _prefs;

  LinmasOfferLocalDatasourceImpl(this._prefs);

  String _dismissedKey(int userId) => 'linmas_offer_dismissed_$userId';
  String _snoozedUntilKey(int userId) => 'linmas_offer_snoozed_until_$userId';

  @override
  bool shouldShowHomeOffer(int userId, {DateTime? now}) {
    if (_prefs.getBool(_dismissedKey(userId)) ?? false) {
      return false;
    }
    final snoozedUntilMs = _prefs.getInt(_snoozedUntilKey(userId));
    if (snoozedUntilMs == null) {
      return true;
    }
    final current = now ?? DateTime.now();
    return current.millisecondsSinceEpoch >= snoozedUntilMs;
  }

  @override
  Future<void> snoozeOffer(
    int userId, {
    DateTime? now,
    Duration cooldown = const Duration(days: 7),
  }) async {
    final current = now ?? DateTime.now();
    final untilMs = current.add(cooldown).millisecondsSinceEpoch;
    await _prefs.setInt(_snoozedUntilKey(userId), untilMs);
  }

  @override
  Future<void> dismissOfferPermanently(int userId) async {
    await _prefs.setBool(_dismissedKey(userId), true);
  }
}
