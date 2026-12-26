import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:kumwe_sdk/kumwe_sdk.dart';
import 'package:test/test.dart';

void main() {
  // kumwe/app, REST generation 1.3.0
  // api/openapi/generations/1.3.0/business-wire.json
  final bytes = File(
    'test/business/fixtures/business-wire-1.3.0.json',
  ).readAsBytesSync();
  final wire = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
  Map<String, Object?> document(String name) =>
      wire[name]! as Map<String, Object?>;
  final definition = document('definition')['data']! as Map<String, Object?>;
  final workflow = definition['workflow']! as Map<String, Object?>;

  test('wire examples match the pinned App generation', () {
    expect(
      sha256.convert(bytes).toString(),
      'd6cdab0fb31a4485398b19d86d419c6af7fc6a9b637e05e6ed5268ca1ce36580',
    );
  });

  test(
    'fully redacted records, includes and snapshots preserve map shapes',
    () {
      final record = KumweBusinessRecord.fromJson(document('record'));
      expect(record.values, isEmpty);
      expect(record.discloses('private_note'), isFalse);
      expect(record.includes, isEmpty);
      final page = KumweRecordPageDocument.fromJson(document('browse'));
      expect(page.aggregates, isEmpty);
      final row = page.page.items.single;
      expect(row.values, isEmpty);
      expect(row.includes['lines']!.single.values, isEmpty);
      expect(row.includes['payments'], isEmpty);
      final history = KumweRecordHistoryDocument.fromJson(document('history'));
      expect(history.items.single.snapshot, isEmpty);
      expect(history.items.single.changedFields, isEmpty);
    },
  );

  test('workflow and posting-period hints refer to disclosed metadata', () {
    final model = KumweBusinessDefinition.fromJson(definition);
    final record = KumweBusinessRecord.fromJson(document('record'));
    expect(model.postingDateField, 'posted_on');
    expect(model.fields[model.postingDateField]!.type, 'core.date');
    expect(model.workflow!.immutableStates, [record.workflowState]);
    expect(
      () => model.workflow!.immutableStates.clear(),
      throwsUnsupportedError,
    );
  });

  test('older documents without hints and undisclosed posting dates parse', () {
    final legacy = Map.of(definition)..remove('posting_date_field');
    legacy['workflow'] = Map.of(workflow)..remove('immutable_states');
    final model = KumweBusinessDefinition.fromJson(legacy);
    expect(model.postingDateField, isNull);
    expect(model.workflow!.immutableStates, isEmpty);
    final filtered = KumweBusinessDefinition.fromJson({
      ...definition,
      'fields': <Object?>[],
      'posting_date_field': null,
      'workflow': null,
    });
    expect(filtered.postingDateField, isNull);
    expect(filtered.workflow, isNull);
  });

  test('rejects undisclosed fields and malformed workflow hints', () {
    for (final field in <Object>['private_note', 42]) {
      expect(
        () => KumweBusinessDefinition.fromJson({
          ...definition,
          'posting_date_field': field,
        }),
        throwsFormatException,
      );
    }
    for (final states in <Object?>[
      null,
      'posted',
      [42],
      ['draft'],
      ['unknown'],
      ['posted', 'posted'],
      List<String>.filled(64, 'posted'),
    ]) {
      expect(
        () => KumweWorkflowDeclaration.fromJson({
          ...workflow,
          'immutable_states': states,
        }),
        throwsFormatException,
      );
    }
  });
}
