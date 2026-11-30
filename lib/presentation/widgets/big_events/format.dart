import 'package:intl/intl.dart';

import '../../../core/utils/oslo_time.dart';
import '../../../generated/l10n/app_localizations.dart';

/// Times, dates and lists for the big event screens. Every time is Oslo
/// wall-clock time, whatever time zone the phone is set to (A12).

final _clock = DateFormat('HH:mm');

/// `14:00`.
String bigEventTime(DateTime instant) => _clock.format(osloWallClock(instant));

/// `Sun, Jan 24 14:00` / `søn. 24. jan. 14:00`.
String bigEventDayAndTime(DateTime instant, String locale) =>
    DateFormat.MMMEd(locale).add_Hm().format(osloWallClock(instant));

/// `Sun, Jan 24 – Wed, Jan 27`, or one day when both fall on it.
String bigEventDateRange(DateTime start, DateTime end, String locale) {
  final format = DateFormat.MMMEd(locale);
  final first = format.format(osloCalendarDay(start));
  final last = format.format(osloCalendarDay(end));
  return first == last ? first : '$first – $last';
}

/// The time alone when [instant] is on [now]'s Oslo day, else day and time.
String bigEventStamp(DateTime instant, DateTime now, String locale) =>
    osloCalendarDay(instant) == osloCalendarDay(now)
    ? bigEventTime(instant)
    : bigEventDayAndTime(instant, locale);

/// `Ola`, `Ola and Ingrid`, `Ola, Ingrid and Sander`.
String bigEventNames(List<String> names, AppLocalizations l10n) {
  if (names.length < 2) return names.join();
  final rest = names.sublist(0, names.length - 1).join(', ');
  return l10n.bigEventNameList(rest, names.last);
}

final _notDiallable = RegExp(r'[^\d+]');

/// `+47 900 00 000` → `tel:+4790000000`.
Uri bigEventTelUri(String phone) =>
    Uri(scheme: 'tel', path: phone.replaceAll(_notDiallable, ''));

Uri bigEventMailUri(String email) => Uri(scheme: 'mailto', path: email.trim());

/// A web link the server sent, or null when it isn't one. Maps links are
/// only ever web links.
Uri? bigEventWebUri(String? value) {
  final uri = Uri.tryParse(value?.trim() ?? '');
  if (uri == null || !uri.hasAuthority) return null;
  return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
}

/// A link from the organizers' links block: a web page, an email address or
/// a phone number, as the server allows them (`safeLinkUrl`); else null.
Uri? bigEventLinkUri(String? value) {
  final uri = Uri.tryParse(value?.trim() ?? '');
  if (uri == null) return null;
  if (uri.isScheme('mailto') || uri.isScheme('tel')) {
    return uri.path.isEmpty ? null : uri;
  }
  return bigEventWebUri(value);
}
