import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/domain/data_record.dart';
import 'package:safelab_flutter_app/shared/domain/records_csv.dart';

import '../../support/test_data.dart';

String _csv(List<DataRecord> all, [List<DataRecord>? shown]) =>
    recordsCsv(all: all, shown: shown ?? all);

/// How the single value of a record is written, without its quotes.
String _cell(Object? value) {
  final row = _csv([
    record('1', {'v': value}),
  ]).substring('"id","v"\n"1",'.length);
  return row.substring(1, row.length - 1).replaceAll('""', '"');
}

void main() {
  test('quotes every value and ends without a line break', () {
    final records = [
      record('1', {'name': 'Probe "A", left', 'value': 4.0, 'on': true}),
      record('2', {'name': 'Two\nlines', 'value': 7, 'on': false}),
    ];

    expect(
      _csv(records),
      '"id","name","value","on"\n'
      '"1","Probe ""A"", left","4.0","true"\n'
      '"2","Two\nlines","7","false"',
    );
  });

  test('takes the columns from the first record of the whole list', () {
    final first = record('1', {'name': 'First'});
    final second = record('2', {'extra': 'x'});

    // Only the second one is shown: it has no name and its extra field is not a
    // column.
    expect(_csv([first, second], [second]), '"id","name"\n"2",""');
  });

  test('writes null as a word, like Android', () {
    expect(
      _csv([
        record('1', {'end': null}),
      ]),
      '"id","end"\n"1","null"',
    );
  });

  test('writes 12 columns, not counting the private ones', () {
    final wide = record('1', {
      'password': 'secret',
      'token': 'secret',
      'resourceIds': ['secret'],
      'facilityIds': ['secret'],
      for (var i = 0; i < 20; i++) 'field$i': i,
    });

    final csv = _csv([wide]);

    expect(csv.split('\n').first.split(','), [
      '"id"',
      for (var i = 0; i < 11; i++) '"field$i"',
    ]);
    expect(csv, isNot(contains('secret')));
    expect(csv, isNot(contains('password')));
  });

  test('writes nested values as JSON without private fields', () {
    final nested = record('1', {
      'evidence': [
        {'note': 'seen', 'token': 'secret'},
      ],
    });

    expect(_csv([nested]), '"id","evidence"\n"1","[{""note"":""seen""}]"');
  });

  group('formulas', () {
    void expectMarked(Map<String, String> cases) {
      cases.forEach((value, written) {
        expect(_cell(value), written, reason: Uri.encodeComponent(value));
      });
    }

    test('marks as text what starts like one', () {
      expectMarked({
        for (final value in [
          '=1+1',
          '+51 999 888 777',
          '-2+3',
          '@SUM(A1)',
          '=HYPERLINK("http://example.test","x")',
          // Full-width signs.
          '\uFF1D1+1',
          '\uFF0B1',
          '\uFF0D1+1',
          '\uFF20SUM(A1)',
        ])
          value: "'$value",
      });
    });

    test('marks it behind blank, control or invisible characters', () {
      expectMarked({
        for (final value in [
          ' =1+1',
          '    @x',
          // No-break space, zero-width space, byte order mark.
          '\u00A0=1',
          '\u200B=1',
          '\uFEFF=1',
          // Null, bell and delete.
          '\u0000=1',
          '\u0007-cmd',
          '\u007F+x',
        ])
          value: "'$value",
      });
    });

    test('marks a text that starts with a control character', () {
      expectMarked({
        '\tplain': "'\tplain",
        '\u0001plain': "'\u0001plain",
        '\t=1': "'\t'=1",
        '\r\n=1': "'\r\n'=1",
      });
    });

    test('marks what a tab or a line break would put in another cell', () {
      expectMarked({
        'note\t=1+1': "note\t'=1+1",
        'note\n @x': "note\n' @x",
        'note\r\n-2+3\nend': "note\r\n'-2+3\nend",
        '=a\t=b': "'=a\t'=b",
      });
    });

    test('keeps numbers, negative ones included', () {
      expect(_cell(-18), '-18');
      expect(_cell(-18.5), '-18.5');
      expect(_cell(0), '0');
      for (final number in ['-18', '-18.5', '+3', '-.5', '-1.5e-3', '7E+2']) {
        expect(_cell(number), number);
      }
      expect(_cell('range\n-5'), 'range\n-5');
    });

    test('marks signs followed by anything but a plain number', () {
      expectMarked({
        for (final value in [
          '-',
          '- 5',
          ' -5',
          '-5 ',
          '-5+1',
          '-5,5',
          '-Infinity',
          '+1+cmd',
        ])
          value: "'$value",
        '-5\n': "'-5\n",
        '-5\n=1': "'-5\n'=1",
        '\t-5': "'\t-5",
      });
    });

    test('leaves ordinary texts as they are', () {
      for (final value in [
        '',
        '   ',
        'SEN-1',
        '2026-11-30',
        'ana@example.test',
        'Temperature = 4',
        'a+b',
        "'=already text",
        'two\nlines',
      ]) {
        expect(_cell(value), value);
      }
    });

    test('marks column names too', () {
      final odd = record('1', {'=name': 'x'});

      expect(_csv([odd]), '"id","\'=name"\n"1","x"');
    });
  });

  test('keeps the header when nothing matches', () {
    expect(_csv([record('1')], []), '"id"\n');
    expect(_csv([]), '"id"\n');
  });
}
