// dart format width=80
// GENERATED CODE, DO NOT EDIT BY HAND.
// ignore_for_file: type=lint
import 'package:drift/drift.dart';
import 'package:drift/internal/migrations.dart';
import 'schema_v11.dart' as v11;
import 'schema_v12.dart' as v12;

class GeneratedHelper implements SchemaInstantiationHelper {
  @override
  GeneratedDatabase databaseForVersion(QueryExecutor db, int version) {
    switch (version) {
      case 11:
        return v11.DatabaseAtV11(db);
      case 12:
        return v12.DatabaseAtV12(db);
      default:
        throw MissingSchemaException(version, versions);
    }
  }

  static const versions = const [11, 12];
}
