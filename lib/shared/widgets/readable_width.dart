import 'package:flutter/widgets.dart';

/// Column width for text-heavy screens (points). On an iPad the text is
/// larger (see main.dart), so the column can almost fill the screen: it only
/// narrows in landscape on the 13" model.
const kReadableWidth = 1100.0;

/// From this width lists of news switch to two columns (iPad, unfolded
/// foldables).
const kTwoColumnWidth = 700.0;

bool isTwoColumn(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kTwoColumnWidth;

/// Keeps an article, settings or a form in a centred column of
/// [kReadableWidth] on wide screens; on phones it changes nothing.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= kReadableWidth) {
      return child;
    }
    return Center(
      child: SizedBox(
        width: kReadableWidth,
        child: MediaQuery(
          data: media.copyWith(size: Size(kReadableWidth, media.size.height)),
          child: child,
        ),
      ),
    );
  }
}

/// On wide screens pairs [items] into [TwoColumnRow]s; on phones returns
/// them as they are.
List<Widget> inTwoColumns(BuildContext context, List<Widget> items) {
  if (!isTwoColumn(context)) {
    return items;
  }
  return [
    for (var i = 0; i < items.length; i += 2)
      TwoColumnRow(
        left: items[i],
        right: i + 1 < items.length ? items[i + 1] : null,
      ),
  ];
}

/// Two items side by side with a gap, both top-aligned. A missing second
/// item leaves its half empty so cards keep the same width.
class TwoColumnRow extends StatelessWidget {
  const TwoColumnRow({
    super.key,
    required this.left,
    this.right,
    this.gap = 16,
  });

  final Widget left;
  final Widget? right;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        SizedBox(width: gap),
        Expanded(child: right ?? const SizedBox.shrink()),
      ],
    );
  }
}
