import 'layer.dart';
import 'layer_rule.dart';
import 'source_file.dart';

/// Turns the layer rules and the file size limit into readable problems,
/// each naming the file and what it broke.
final class ArchitectureCheck {
  const ArchitectureCheck();

  /// The limit in `docs/ARCHITECTURE.md` ("150 lines or fewer").
  static const maxLines = 150;

  List<String> problemsIn(Iterable<SourceFile> files) => [
    for (final file in files) ...[
      ...folderProblems(file),
      ...layerProblems(file),
      ...packageProblems(file),
      ...sizeProblems(file),
    ],
  ];

  Iterable<String> folderProblems(SourceFile file) => [
    if (file.layer == null)
      '${file.libPath} is outside every layer folder '
          '(${Layer.values.map((layer) => '${layer.folder}/').join(' ')} '
          'or ${Layer.entryPoint})',
  ];

  Iterable<String> layerProblems(SourceFile file) {
    final layer = file.layer;
    if (layer == null) return const [];
    final forbidden = LayerRule.of(layer).forbiddenLayers;
    return [
      for (final uri in file.imports)
        if (forbidden.contains(Layer.ofUri(uri)))
          '${file.libPath} (${layer.name}) imports $uri '
              '(${Layer.ofUri(uri)!.name})',
    ];
  }

  Iterable<String> packageProblems(SourceFile file) {
    final layer = file.layer;
    if (layer == null) return const [];
    final forbidden = LayerRule.of(layer).forbiddenPackages;
    return [
      for (final package in file.importedPackages)
        if (forbidden.any(package.startsWith))
          '${file.libPath} (${layer.name}) imports $package',
    ];
  }

  Iterable<String> sizeProblems(SourceFile file) => [
    if (file.lineCount > maxLines)
      '${file.libPath} has ${file.lineCount} lines (limit $maxLines)',
  ];
}
