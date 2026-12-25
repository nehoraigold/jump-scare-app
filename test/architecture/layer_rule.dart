import 'layer.dart';

/// What files in one [layer] may not depend on.
final class LayerRule {
  const LayerRule({
    required this.layer,
    this.forbiddenLayers = const {},
    this.forbiddenPackages = const [],
  });

  final Layer layer;
  final Set<Layer> forbiddenLayers;

  /// URI prefixes, such as `package:flutter/`.
  final List<String> forbiddenPackages;

  static LayerRule of(Layer layer) =>
      layerRules.singleWhere((rule) => rule.layer == layer);
}

/// The dependency rule `ui → application → domain ← data`, with only the
/// composition root allowed to import every layer.
const layerRules = [
  LayerRule(
    layer: Layer.domain,
    forbiddenLayers: {
      Layer.data,
      Layer.application,
      Layer.ui,
      Layer.compositionRoot,
    },
    // material_ui re-exports Flutter, so importing it imports Flutter.
    forbiddenPackages: [
      'package:flutter/',
      'package:material_ui/',
      'package:http/',
    ],
  ),
  LayerRule(
    layer: Layer.application,
    forbiddenLayers: {Layer.data, Layer.ui, Layer.compositionRoot},
    forbiddenPackages: ['package:http/'],
  ),
  LayerRule(
    layer: Layer.ui,
    forbiddenLayers: {Layer.data, Layer.compositionRoot},
    forbiddenPackages: ['package:http/'],
  ),
  LayerRule(
    layer: Layer.data,
    forbiddenLayers: {Layer.application, Layer.ui, Layer.compositionRoot},
  ),
  LayerRule(layer: Layer.compositionRoot),
];
