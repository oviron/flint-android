import 'package:flint/l10n/l10n.dart';

/// The strings for code with no [BuildContext]. A getter, not a cached
/// instance: [AppLocalizations.load] makes a new one on every switch of
/// language, and a copy kept from the first load would outlive it.
AppLocalizations get appLocalizations => AppLocalizations.current;
