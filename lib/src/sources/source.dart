enum RefStrategy { fixedRef, dependencyTagPrefix }

enum SourcePathKind { file, directory }

class SourcePathGroup {
  const SourcePathGroup({
    required this.path,
    required this.kind,
    this.stripPrefix,
    this.includeExtensions = const [],
  });

  final String path;
  final SourcePathKind kind;
  final String? stripPrefix;
  final List<String> includeExtensions;
}

class DocsSource {
  const DocsSource({
    required this.name,
    required this.repo,
    required this.localDir,
    this.ref,
    this.refStrategy = RefStrategy.fixedRef,
    this.dependencyName,
    this.tagPrefix,
    required this.pathGroups,
  });

  final String name;
  final String repo;
  final String localDir;
  final String? ref;
  final RefStrategy refStrategy;
  final String? dependencyName;
  final String? tagPrefix;
  final List<SourcePathGroup> pathGroups;
}
