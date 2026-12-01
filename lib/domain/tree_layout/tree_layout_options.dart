class TreeLayoutOptions {
  final double nodeWidth;
  final double nodeHeight;

  final double horizontalSpacing;
  final double verticalSpacing;

  final double partnerSpacing;
  final double componentSpacing;

  final double padding;

  const TreeLayoutOptions({
    this.nodeWidth = 180,
    this.nodeHeight = 90,
    this.horizontalSpacing = 40,
    this.verticalSpacing = 100,
    this.partnerSpacing = 30,
    this.componentSpacing = 100,
    this.padding = 40,
  }) : assert(nodeWidth > 0 && nodeWidth < double.infinity),
       assert(nodeHeight > 0 && nodeHeight < double.infinity),
       assert(horizontalSpacing >= 0 && horizontalSpacing < double.infinity),
       assert(verticalSpacing >= 0 && verticalSpacing < double.infinity),
       assert(partnerSpacing >= 0 && partnerSpacing < double.infinity),
       assert(componentSpacing >= 0 && componentSpacing < double.infinity),
       assert(padding >= 0 && padding < double.infinity);

  double get generationHeight => nodeHeight + verticalSpacing;

  double get nodeStride => nodeWidth + horizontalSpacing;

  TreeLayoutOptions copyWith({
    double? nodeWidth,
    double? nodeHeight,
    double? horizontalSpacing,
    double? verticalSpacing,
    double? partnerSpacing,
    double? componentSpacing,
    double? padding,
  }) {
    return TreeLayoutOptions(
      nodeWidth: nodeWidth ?? this.nodeWidth,
      nodeHeight: nodeHeight ?? this.nodeHeight,
      horizontalSpacing: horizontalSpacing ?? this.horizontalSpacing,
      verticalSpacing: verticalSpacing ?? this.verticalSpacing,
      partnerSpacing: partnerSpacing ?? this.partnerSpacing,
      componentSpacing: componentSpacing ?? this.componentSpacing,
      padding: padding ?? this.padding,
    );
  }
}
