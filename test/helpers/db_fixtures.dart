import 'package:flint/models/models.dart';

/// A profile row with a numbered label and no URL, for database tests.
Profile testProfile(int id, {int? scriptId}) => Profile(
  id: id,
  label: 'p$id',
  url: '',
  autoUpdateDuration: const Duration(hours: 1),
  scriptId: scriptId,
);

/// A numbered DIRECT rule on a made-up domain.
Rule testRule(int id) => Rule(id: id, value: 'DOMAIN,r$id.example,DIRECT');
