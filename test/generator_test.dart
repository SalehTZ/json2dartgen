import 'package:json2dartgen/json2dartgen.dart';
import 'package:test/test.dart';

void main() {
  test('generate empty object', () {
    final jsonToDartGenerator = JsonToDartGenerator();

    final generated = jsonToDartGenerator.generate('Root', {"": null});

    expect(
      generated,
      'import \'package:json_annotation/json_annotation.dart\';\n'
      '\n'
      'part \'root.g.dart\';\n'
      '\n'
      '@JsonSerializable()\n'
      'class Root {\n'
      '  final dynamic ;\n'
      '  const Root({required this.});\n'
      '\n'
      '  Root copyWith({\n'
      '    dynamic? ,\n'
      '  }) {\n'
      '    return Root(\n'
      '      :  ?? this.,\n'
      '    );\n'
      '  }\n'
      '\n'
      '  factory Root.fromJson(Map<String, dynamic> json) =>\n'
      '      _\$RootFromJson(json);\n'
      '\n'
      '  Map<String, dynamic> toJson() => _\$RootToJson(this);\n'
      '}\n'
      '',
    );
  });

  test('generate object with int field', () {
    final generated = JsonToDartGenerator().generate('Root', {'field': 1});

    final expected =
        'import \'package:json_annotation/json_annotation.dart\';\n'
        '\n'
        'part \'root.g.dart\';\n'
        '\n'
        '@JsonSerializable()\n'
        'class Root {\n'
        '  final int field;\n'
        '  const Root({required this.field});\n'
        '\n'
        '  Root copyWith({\n'
        '    int? field,\n'
        '  }) {\n'
        '    return Root(\n'
        '      field: field ?? this.field,\n'
        '    );\n'
        '  }\n'
        '\n'
        '  factory Root.fromJson(Map<String, dynamic> json) =>\n'
        '      _\$RootFromJson(json);\n'
        '\n'
        '  Map<String, dynamic> toJson() => _\$RootToJson(this);\n'
        '}\n'
        '';

    expect(generated, expected);
  });

  test('generate object with nested object', () {
    final generated = JsonToDartGenerator().generate('Root', {
      'Root': {'field': 1},
    });

    final expectedMap =
        'import \'package:json_annotation/json_annotation.dart\';\n'
        '\n'
        'part \'root.g.dart\';\n'
        '\n'
        '@JsonSerializable()\n'
        'class Root {\n'
        '  final Root Root;\n'
        '  const Root({required this.Root});\n'
        '\n'
        '  Root copyWith({\n'
        '    Root? Root,\n'
        '  }) {\n'
        '    return Root(\n'
        '      Root: Root ?? this.Root,\n'
        '    );\n'
        '  }\n'
        '\n'
        '  factory Root.fromJson(Map<String, dynamic> json) =>\n'
        '      _\$RootFromJson(json);\n'
        '\n'
        '  Map<String, dynamic> toJson() => _\$RootToJson(this);\n'
        '}\n'
        '';

    expect(generated, expectedMap);
});

test('digit-leading keys get Class/field prefixes', () {
  final generated = JsonToDartGenerator().generate('Root', {
    '123abc': {'name': 'x'},
    '42': {'name': 'y'},
    '9lives': [
      {'name': 'z'},
    ],
  });
  expect(generated, contains('class Class123abc {'));
  expect(generated, contains("@JsonKey(name: '123abc')"));
  expect(generated, contains('final Class123abc field123abc;'));
  expect(generated, contains('class Class42 {'));
  expect(generated, contains('final List<Class9lives> field9lives;'));
  expect(generated, contains('required this.field123abc'));
  expect(generated, isNot(contains('class 123')));
});

test('digit-leading root class name gets Class prefix', () {
  final generated =
      JsonToDartGenerator().generate('123Root', {'name': 'x'});
  expect(generated, contains('class Class123Root {'));
  expect(
    generated,
    contains('Class123Root({required this.name});'),
  );
});

test('digit-leading snake_case key with camelCase stays consistent', () {
  final generated = JsonToDartGenerator().generate(
    'Root',
    {
      '123_user': {'name': 'x'},
    },
    useCamelCase: true,
  );
  expect(generated, contains('class Class123User {'));
  expect(generated, contains("@JsonKey(name: '123_user')"));
  expect(generated, contains('final Class123User field123User;'));
});
}
