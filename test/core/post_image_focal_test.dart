import 'package:chrysotile_app/core/models/post_models.dart';
import 'package:chrysotile_app/shared/widgets/post_cards.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('focal point is parsed and mapped to an alignment', () {
    final image = PostImage.fromJson(
      {'url': 'u', 'width': 10, 'height': 10, 'focal_x': 0.25, 'focal_y': 1},
    );
    expect(image.hasFocal, isTrue);
    expect(imageAlignment(image), const Alignment(-0.5, 1));
  });

  test('without a focal point the default crop is used', () {
    final image = PostImage.fromJson({'url': 'u', 'width': 10, 'height': 10});
    expect(image.hasFocal, isFalse);
    expect(imageAlignment(image), newsImageAlignment);
  });

  test('focal point survives offline save', () {
    final image = PostImage.fromJson(
      {'url': 'u', 'width': 1, 'height': 1, 'focal_x': 0.1, 'focal_y': 0.9},
    );
    final back = PostImage.fromJson(image.toJson());
    expect([back.focalX, back.focalY], [0.1, 0.9]);
  });
}
