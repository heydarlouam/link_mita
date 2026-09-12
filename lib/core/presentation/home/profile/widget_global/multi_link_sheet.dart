

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/config/util/launch_util.dart';

class MultiLinkSheet {
  /// نمایش باتم‌شیت لیست لینک‌ها
  /// اگر تعداد لینک‌ها ۱ بود، مستقیم بازش می‌کنه
  static Future<void> show(
      BuildContext context, {
        required List<MultiLink> links,
        required String entityId,
        String title = 'لینک‌ها',
      }) async {
    if (links.isEmpty) return;

    // ۱ لینک → مستقیم باز کن
    if (links.length == 1) {
      await LaunchUtil.launchWeb(links.first.url, entityId);
      return;
    }

    // ۲+ لینک → باتم‌شیت
    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _MultiLinkSheetContent(
        links: links,
        entityId: entityId,
        title: title,
      ),
    );
  }
}

class _MultiLinkSheetContent extends StatelessWidget {
  final List<MultiLink> links;
  final String entityId;
  final String title;

  const _MultiLinkSheetContent({
    required this.links,
    required this.entityId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Typicons.link,
                    color: colorScheme.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onBackground,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${links.length}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Divider(
              height: 1,
              color: colorScheme.outlineVariant.withOpacity(0.3),
            ),

            // لیست لینک‌ها
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: links.length,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: colorScheme.outlineVariant.withOpacity(0.2),
                ),
                itemBuilder: (context, index) {
                  return _buildLinkItem(
                    context,
                    links[index],
                    index + 1,
                    isDark,
                    colorScheme,
                  );
                },
              ),
            ),

            Divider(
              height: 1,
              color: colorScheme.outlineVariant.withOpacity(0.3),
            ),

            // دکمه بستن
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Typicons.cancel_outline, size: 18),
                  label: const Text(
                    'بستن',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.onSurface,
                    side: BorderSide(
                      color: colorScheme.outlineVariant,
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkItem(
      BuildContext context,
      MultiLink link,
      int index,
      bool isDark,
      ColorScheme colorScheme,
      ) {
    // نمایش نام: اگه خالی بود، از دامنه استفاده کن
    final displayName = link.name.trim().isNotEmpty
        ? link.name
        : _extractHost(link.url);

    return InkWell(
      onTap: () {
        Navigator.pop(context);
        LaunchUtil.launchWeb(link.url, entityId);
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            // شماره
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$index',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // نام + URL
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    link.url,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ),

            // فلش
            Icon(
              Typicons.right_open,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  String _extractHost(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.isNotEmpty ? uri.host : url;
    } catch (_) {
      return url;
    }
  }
}

class MultiLink {
  String name;
  String url;

  MultiLink({this.name = '', this.url = ''});

  Map<String, dynamic> toMap() => {'name': name, 'url': url};

  factory MultiLink.fromMap(Map<String, dynamic> m) => MultiLink(
    name: m['name']?.toString() ?? '',
    url: m['url']?.toString() ?? '',
  );

  /// پارس کردن JSON String → List<MultiLink>
  /// سازگار با داده‌های قدیمی (URL ساده)
  static List<MultiLink> parseList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => MultiLink.fromMap(Map<String, dynamic>.from(e)))
            .where((l) => l.url.isNotEmpty)   // ← لینک‌های بدون URL رو حذف کن
            .toList();
      }
    } catch (_) {
      // داده قدیمی: یه URL ساده بوده
      return [MultiLink(name: '', url: raw)];
    }
    return [];
  }

  /// تبدیل List<MultiLink> → JSON String
  static String encodeList(List<MultiLink> links) {
    final valid = links.where((l) => l.url.trim().isNotEmpty).toList();
    if (valid.isEmpty) return '';
    return jsonEncode(valid.map((e) => e.toMap()).toList());
  }

  /// چک کردن اینکه این String یه JSON لیست معتبره یا نه
  static bool isJsonList(String? raw) {
    if (raw == null || raw.isEmpty) return false;
    if (!raw.trimLeft().startsWith('[')) return false;
    try {
      final decoded = jsonDecode(raw);
      return decoded is List;
    } catch (_) {
      return false;
    }
  }
}
