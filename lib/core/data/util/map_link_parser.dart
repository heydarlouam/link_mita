

class MapCoords {
  final double lat;
  final double lng;
  MapCoords(this.lat, this.lng);
}

/// از لینک‌های مختلف نقشه، lat و lng رو استخراج می‌کنه
MapCoords? parseMapLink(String url) {
  if (url.isEmpty) return null;

  // الگوهای مختلف لینک
  final patterns = [
    // ?q=LAT,LNG (گوگل مپ)
    RegExp(r'[?&]q=([-\d.]+),([-\d.]+)'),
    // ?ll=LAT,LNG (ویز)
    RegExp(r'[?&]ll=([-\d.]+),([-\d.]+)'),
    // ?lat=LAT&lng=LNG (نشان)
    RegExp(r'[?&]lat=([-\d.]+).*?[?&]lng=([-\d.]+)'),
    // destination=LNG,LAT (بلد) — برعکس بقیه!
    RegExp(r'[?&]destination=([-\d.]+),([-\d.]+)'),
  ];

  for (final pattern in patterns) {
    final match = pattern.firstMatch(url);
    if (match != null) {
      final a = double.tryParse(match.group(1) ?? '');
      final b = double.tryParse(match.group(2) ?? '');
      if (a == null || b == null) continue;

      // بلد ترتیبش برعکسه (lng,lat)
      if (url.contains('balad.ir')) {
        return MapCoords(b, a); // (lat, lng)
      }
      return MapCoords(a, b);
    }
  }

  return null;
}

