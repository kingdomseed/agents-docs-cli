import 'dart:io';

import 'package:yaml/yaml.dart';

Future<Map<String, String>> readDependencyVersions(File pubspecFile) async {
  if (!pubspecFile.existsSync()) {
    return {};
  }

  final pubspecContent = await pubspecFile.readAsString();
  final yaml = loadYaml(pubspecContent) as YamlMap;
  final dependencies = yaml['dependencies'];
  if (dependencies is! YamlMap) {
    return {};
  }

  final versions = <String, String>{};
  for (final entry in dependencies.entries) {
    final name = entry.key.toString();
    final version = _extractVersion(entry.value);
    if (version != null) {
      versions[name] = version;
    }
  }

  return versions;
}

String? _extractVersion(Object? value) {
  final raw = switch (value) {
    String() => value,
    YamlMap() => value['version']?.toString(),
    _ => null,
  };

  if (raw == null) {
    return null;
  }

  final match = RegExp(r'\d+\.\d+\.\d+').firstMatch(raw);
  return match?.group(0);
}
