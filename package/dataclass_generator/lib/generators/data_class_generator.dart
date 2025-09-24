import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import '../annotation/data_class.dart';

Builder dataClassGenerator(BuilderOptions options) =>
    PartBuilder([DataClassGenerator()], '.dataclass.dart');

class DataClassGenerator extends GeneratorForAnnotation<DataClass> {
  @override
  generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) {
    if (element is! ClassElement) {
      throw InvalidGenerationSourceError(
        'A anotação @Getter só pode ser aplicada a classes',
        element: element,
      );
    }

    final className = element.name;
    final buffer = StringBuffer();

    if (element.fields.isEmpty) {
      throw InvalidGenerationSourceError(
        'A classe $className não tem campos privados!',
        element: element,
      );
    }
    final declaration = <String>[];
    final constructor = <String>[];
    for (final field in element.fields) {
      if (field.isStatic) continue;
      if (field.setter != null) continue;
      final fieldName = field.name ?? '';

      final fieldType = field.type.getDisplayString();

      declaration.add(
        '$fieldType${fieldType.endsWith('?') ? '' : '?'} $fieldName',
      );

      constructor.add('$fieldName: $fieldName ?? this.$fieldName');
      buffer.writeln();
    }

    buffer.writeln();

    buffer.writeln('extension ${className}DataClass on $className {');
    buffer.writeln('  UserModel copyWith({${declaration.join(', ')}}) {');
    buffer.writeln('    return UserModel(${constructor.join(', ')});');
    buffer.writeln('  }');
    buffer.writeln('}');

    return buffer.toString();
  }
}
