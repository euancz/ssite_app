import 'package:flutter/material.dart';
import '../services/cms_api.dart';

class SiteContent extends InheritedNotifier<SiteSections> {
  const SiteContent({
    super.key,
    required SiteSections sections,
    required super.child,
  }) : super(notifier: sections);
}

extension SiteContentContext on BuildContext {
  SiteSections? get sections =>
      dependOnInheritedWidgetOfExactType<SiteContent>()?.notifier;
  String copy(String section, String field, String fallback) =>
      sections?.value(section, field, fallback) ?? fallback;
  Widget sectionImage(
    String section,
    String field,
    String asset, {
    double? width,
    double? height,
    BoxFit? fit,
    String? semanticLabel,
  }) {
    Widget local() => Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
    );
    final url = sections?.image(section, field);
    return url == null
        ? local()
        : Image.network(
            url,
            width: width,
            height: height,
            fit: fit,
            semanticLabel: semanticLabel,
            errorBuilder: (_, _, _) => local(),
          );
  }
}
