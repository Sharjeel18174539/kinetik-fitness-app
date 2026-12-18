import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time, behind a provider so tests can fix "today".
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// [d] plus [days] calendar days (safe across daylight-saving changes, unlike adding a Duration).
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Monday of the week [d] is in.
DateTime startOfWeek(DateTime d) => addDays(d, 1 - d.weekday);
