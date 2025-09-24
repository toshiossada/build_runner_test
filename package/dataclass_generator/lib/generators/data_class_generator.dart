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
        'A anotação @DataClass só pode ser aplicada a classes',
        element: element,
      );
    }

    final className = element.name;
    final fields = element.fields;

    if (fields.isEmpty) {
      throw InvalidGenerationSourceError(
        'A classe $className não tem atributos!',
        element: element,
      );
    }

    final buffer = StringBuffer();
    final params = <String>[];
    final constructor = <String>[];
    for (final field in fields) {
      if (field.isStatic) continue;
      if (field.setter != null) continue;
      final fieldName = field.name ?? '';
      final fieldType = field.type.getDisplayString();

      params.add('$fieldType${fieldType.endsWith('?') ? '' : '?'} $fieldName');

      constructor.add('$fieldName: $fieldName ?? this.$fieldName');
    }

    buffer.writeln();

    buffer.writeln('extension ${className}DataClass on $className {');
    if (annotation.read('generateCopyWith').boolValue) {
      buffer.writeln('  $className copyWith({${params.join(', ')}}) {');
      buffer.writeln('    return $className(${constructor.join(', ')});');
      buffer.writeln('  }');
    }

    buffer.writeln('}');

    return buffer.toString();
  }
}
