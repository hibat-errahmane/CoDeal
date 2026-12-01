import 'package:flutter/widgets.dart';

ImageProvider<Object> promotionImageProvider(String source) {
  final uri = Uri.tryParse(source);
  if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
    return NetworkImage(source);
  }
  return AssetImage(source);
}
