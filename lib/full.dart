// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/di/injection.dart';
// import 'package:responsive_framework/responsive_framework.dart';
// import 'package:link_mita/core/presentation/home/page/profile_page.dart';
//
// import 'config/theme/theme.dart';
//
// import 'package:flutter/services.dart';
//
//
// // flutter build web --release --pwa-strategy offline-first
// // flutter build web --release
// // cd ~/Public/project_flutter/link_mita
//
// //ssh root@87.107.12.194 -p 9011 "rm -rf /var/www/tmlinks/*"
// // scp -P 9011 -r build/web/* root@87.107.12.194:/var/www/tmlinks/
//
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   LicenseRegistry.addLicense(() async* {
//     yield LicenseEntryWithLineBreaks(['dummy'], '');
//   });
//
//   configureDependencies();
//
//   runApp(const MyApp());
// }
// class MyApp extends StatelessWidget
//
// {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return AdaptiveTheme(
//       light: buildThemeData(context: context),
//       dark: buildThemeData(context: context, isDarkTheme: true),
//       initial: AdaptiveThemeMode.dark,
//
//       builder: (theme, darkTheme) => MaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'TmLink',
//         theme: theme,
//         darkTheme: darkTheme,
//
//         home: const DomainResolverScreen(),
//
//         builder: (context, child) => ResponsiveBreakpoints.builder(
//           breakpoints: const [
//             Breakpoint(start: 0, end: 360, name: 'SMALL_MOBILE'),
//             Breakpoint(start: 361, end: 450, name: 'MOBILE'),
//             Breakpoint(start: 451, end: 800, name: 'TABLET'),
//             Breakpoint(start: 801, end: 1920, name: 'DESKTOP'),
//             Breakpoint(start: 1921, end: double.infinity, name: '4K'),
//           ],
//           child: child!,
//         ),
//       ),
//     );
//   }
// }
//
//
// class DomainResolverScreen extends StatefulWidget {
//   const DomainResolverScreen({super.key});
//
//   @override
//   State<DomainResolverScreen> createState() => _DomainResolverScreenState();
// }
//
// class _DomainResolverScreenState extends State<DomainResolverScreen> {
//   String? _domain;
//   String? _path;
//   bool _isLoading = true;
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//
//     debugPrint('==============================');
//     debugPrint('URI: ${Uri.base}');
//     debugPrint('==============================');
//
//     _resolveDomain();
//   }
//
//   String _extractPath(Uri uri) {
//     try {
//       String path = uri.path.trim();
//
//       debugPrint('RAW PATH => $path');
//
//       if (path.startsWith('/')) {
//         path = path.substring(1);
//       }
//
//       if (path.isEmpty) {
//         return '';
//       }
//
//       // فایل های استاتیک را path حساب نکن
//       if (path.contains('.')) {
//         return '';
//       }
//
//       return path;
//     } catch (e) {
//       debugPrint('PATH ERROR => $e');
//       return '';
//     }
//   }
//
//   Future<void> _resolveDomain() async {
//     try {
//       final uri = Uri.base;
//
//       String host = uri.host.toLowerCase();
//
//       if (host.startsWith('www.')) {
//         host = host.substring(4);
//       }
//
//       String path = _extractPath(uri);
//
//       if (host.isEmpty ||
//           host == 'localhost' ||
//           host == '127.0.0.1') {
//         host = 'localhost:${uri.port}';
//       }
//
//       debugPrint('HOST => $host');
//       debugPrint('PATH => $path');
//
//       setState(() {
//         _domain = host;
//         _path = path;
//         _isLoading = false;
//       });
//     } catch (e) {
//       debugPrint('RESOLVE ERROR => $e');
//
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return const Scaffold(
//         body: Center(
//           child: CircularProgressIndicator.adaptive(),
//         ),
//       );
//     }
//
//     if (_error != null) {
//       return Scaffold(
//         body: Center(
//           child: Text(
//             _error!,
//             textAlign: TextAlign.center,
//           ),
//         ),
//       );
//     }
//
//     if (_domain == null) {
//       return const Scaffold(
//         body: Center(
//           child: Text('Domain Not Found'),
//         ),
//       );
//     }
//
//     debugPrint('==============================');
//     debugPrint('DOMAIN => $_domain');
//     debugPrint('PATH => $_path');
//     debugPrint('==============================');
//
//     return ProfilePage(
//       domain: _domain!,
//       path: _path,
//     );
//   }
// }
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
//
// import 'package:lottie/lottie.dart';
//
//
//
//
// import 'package:dio/dio.dart';
//
// import 'package:adaptive_theme/adaptive_theme.dart';
//
//
// class ImageLoader extends StatefulWidget {
//   final String url;
//   final bool useLoading;
//   final double? width;
//   final double? height;
//   final BoxFit? fit;
//   final Color? color;
//   final String? apiKey;
//   final String? projectId;
//
//   // ✅ پارامتر جدید برای کنترل تغییر رنگ بر اساس تم
//   final bool? changeColorByTheme;
//   final Color? lightModeColor;
//   final Color? darkModeColor;
//
//   const ImageLoader(
//       this.url, {
//         super.key,
//         this.useLoading = true,
//         this.width,
//         this.height,
//         this.fit,
//         this.color,
//         this.apiKey,
//         this.projectId,
//         this.changeColorByTheme = false,
//         this.lightModeColor,
//         this.darkModeColor,
//       });
//
//   @override
//   State<ImageLoader> createState() => _ImageLoaderState();
// }
//
// class _ImageLoaderState extends State<ImageLoader> {
//   bool _isLoading = true;
//   bool _hasError = false;
//   String? _imageUrl;
//
//   @override
//   void initState() {
//     super.initState();
//     _prepareImage();
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // ✅ اینجا می‌توانیم به تغییرات تم گوش دهیم
//     // اما برای به‌روزرسانی خودکار از ValueListenableBuilder استفاده می‌کنیم
//   }
//
//   Future<void> _prepareImage() async {
//     if (widget.apiKey != null && widget.projectId != null) {
//       try {
//         final dio = Dio();
//         final response = await dio.get(
//           widget.url,
//           options: Options(
//             headers: {
//               'X-Appwrite-Project': widget.projectId,
//               'X-Appwrite-Key': widget.apiKey,
//             },
//             responseType: ResponseType.bytes,
//           ),
//         );
//
//         if (response.statusCode == 200) {
//           final base64Image = base64Encode(response.data);
//           setState(() {
//             _imageUrl = 'data:image/png;base64,$base64Image';
//             _isLoading = false;
//           });
//         } else {
//           setState(() {
//             _hasError = true;
//             _isLoading = false;
//           });
//         }
//       } catch (e) {
//         setState(() {
//           _hasError = true;
//           _isLoading = false;
//         });
//       }
//     } else {
//       setState(() {
//         _imageUrl = widget.url;
//         _isLoading = false;
//       });
//     }
//   }
//
//   // ✅ متد محاسبه رنگ بر اساس تم
//   Color? _getThemeColor(AdaptiveThemeMode themeMode) {
//     if (!widget.changeColorByTheme!) return widget.color;
//
//     final isDark = themeMode == AdaptiveThemeMode.dark;
//
//     if (isDark) {
//       return widget.darkModeColor ?? Colors.white;
//     } else {
//       return widget.lightModeColor ?? Colors.black;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return Container(
//         width: widget.width ?? 340,
//         height: widget.height ?? 280,
//         color: Colors.transparent,
//         child: Center(
//           child: Lottie.asset(
//             'assets/lottie/clock.json',
//             width: widget.width ?? 340,
//             height: widget.height ?? 280,
//             fit: BoxFit.cover,
//           ),
//         ),
//       );
//     }
//
//     if (_hasError || _imageUrl == null) {
//       return Container(
//         width: widget.width ?? 340,
//         height: widget.height ?? 280,
//         color: Colors.transparent,
//         child: Center(
//           child: Lottie.asset(
//             'assets/lottie/nofile.json',
//             width: widget.width ?? 340,
//             height: widget.height ?? 280,
//             fit: BoxFit.cover,
//           ),
//         ),
//       );
//     }
//
//     // ✅ استفاده از ValueListenableBuilder برای واکنش به تغییرات تم
//     return ValueListenableBuilder(
//       valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
//       builder: (context, themeMode, child) {
//         final themeColor = _getThemeColor(themeMode);
//
//         return Image.network(
//           _imageUrl!,
//           width: widget.width,
//           height: widget.height,
//           fit: widget.fit ?? BoxFit.cover,
//           color: themeColor,
//           loadingBuilder: (context, child, loadingProgress) {
//             if (loadingProgress == null) return child;
//             return Center(
//               child: Lottie.asset(
//                 'assets/lottie/clock.json',
//                 width: widget.width ?? 340,
//                 height: widget.height ?? 280,
//                 fit: BoxFit.cover,
//               ),
//             );
//           },
//           errorBuilder: (context, error, stackTrace) {
//             return Container(
//               width: widget.width ?? 340,
//               height: widget.height ?? 280,
//               color: Colors.transparent,
//               child: Center(
//                 child: Lottie.asset(
//                   'assets/lottie/nofile.json',
//                   width: widget.width ?? 340,
//                   height: widget.height ?? 280,
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:link_mita/core/presentation/home/bloc/visit_bloc.dart';
// import 'package:link_mita/core/presentation/home/bloc/visit_event.dart';
// import 'package:open_file/open_file.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:share_plus/share_plus.dart';
// import 'dart:io';
// import 'dart:convert';
// import 'package:path_provider/path_provider.dart';
// import 'package:universal_html/html.dart' as html;
//
// class LaunchUtil {
//   static Future<void> launchWeb(String? url, String id) async {
//     if (url == null || url.isEmpty) return;
//
//     try {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         print('🚀 Launching web with ID: $id');
//         await launchUrl(uri, webOnlyWindowName: '_blank');
//       }
//     } catch (e) {
//       debugPrint('Error launching web: $e');
//     }
//   }
//
//   // متد جدید با پشتیبانی از بازدید (بیصدا)
//   static Future<void> launchWebWithVisit(
//       BuildContext context,
//       String? url,
//       String linkId,
//       ) async {
//     if (url == null || url.isEmpty) return;
//
//     try {
//       final visitBloc = context.read<VisitBloc>();
//
//       // اضافه کردن رویداد افزایش بازدید (کاربر چیزی نمی‌بینه)
//       visitBloc.add(IncreaseVisitEvent(
//         linkId: linkId,
//         linkUrl: url,
//       ));
//     } catch (e) {
//       // اگر Bloc در دسترس نبود، فقط لینک را باز کن
//       await launchWeb(url, linkId);
//       debugPrint('VisitBloc not available: $e');
//     }
//   }
//
//   static Future<void> launchWebMe(String? url) async {
//     if (url == null || url.isEmpty) return;
//
//     try {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         print('inam hast');
//         await launchUrl(uri, webOnlyWindowName: '_blank');
//       }
//     } catch (e) {
//       debugPrint('Error launching web: $e');
//     }
//   }
//
//   static Future<void> launchEmail(String? email) async {
//     if (email == null || email.isEmpty) return;
//
//     try {
//       final uri = Uri.parse('mailto:$email');
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri);
//       }
//     } catch (e) {
//       debugPrint('Error launching email: $e');
//     }
//   }
//
//   static Future<void> launchPhone(String? phoneNumber) async {
//     if (phoneNumber == null || phoneNumber.isEmpty) return;
//
//     try {
//       final uri = Uri(scheme: 'tel', path: phoneNumber);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri);
//       }
//     } catch (e) {
//       debugPrint('Error launching phone: $e');
//     }
//   }
//
//   static Future<void> launchSms(String? phoneNumber) async {
//     if (phoneNumber == null || phoneNumber.isEmpty) return;
//
//     try {
//       final uri = Uri(scheme: 'sms', path: phoneNumber);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri);
//       }
//     } catch (e) {
//       debugPrint('Error launching SMS: $e');
//     }
//   }
//
//   static void copyToClipboard(BuildContext context, String? text, String label) {
//     if (text == null || text.isEmpty) return;
//
//     Clipboard.setData(ClipboardData(text: text));
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$label کپی شد!'),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }
//
//   static Future<void> shareContact(BuildContext context, String vcfContent, String fileName) async {
//     try {
//       if (kIsWeb) {
//         // ===== وب =====
//         final bytes = utf8.encode(vcfContent);
//         final blob = html.Blob([bytes], 'text/vcard;charset=utf-8');
//         final url = html.Url.createObjectUrlFromBlob(blob);
//
//         final anchor = html.AnchorElement(href: url)
//           ..setAttribute('download', fileName)
//           ..style.display = 'none';
//         html.document.body!.append(anchor);
//         anchor.click();
//
//         html.Url.revokeObjectUrl(url);
//         anchor.remove();
//
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('✅ فایل vcf دانلود شد'),
//               duration: Duration(seconds: 3),
//             ),
//           );
//         }
//       } else {
//         // ===== موبایل و دسکتاپ =====
//         final directory = await getTemporaryDirectory();
//         final file = File('${directory.path}/$fileName');
//         await file.writeAsString(vcfContent);
//
//         // اندروید: سعی کن با OpenFile باز کنی
//         if (Platform.isAndroid) {
//           try {
//             final result = await OpenFile.open(
//               file.path,
//               type: 'text/vcard',
//             );
//
//             if (result.type != ResultType.done && context.mounted) {
//               await Share.shareXFiles(
//                 [XFile(file.path, mimeType: 'text/vcard')],
//                 text: 'ذخیره تماس',
//               );
//             }
//
//             if (context.mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('✅ مخاطب ذخیره شد'),
//                   duration: Duration(seconds: 2),
//                 ),
//               );
//             }
//           } catch (e) {
//             // اگر OpenFile کار نکرد، از Share استفاده کن
//             await Share.shareXFiles(
//               [XFile(file.path, mimeType: 'text/vcard')],
//               text: 'ذخیره تماس',
//             );
//
//             if (context.mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('✅ فایل vcf به اشتراک گذاشته شد'),
//                   duration: Duration(seconds: 2),
//                 ),
//               );
//             }
//           }
//         } else {
//           // iOS و سایر پلتفرم‌ها
//           await Share.shareXFiles(
//             [XFile(file.path, mimeType: 'text/vcard')],
//             text: 'ذخیره تماس',
//           );
//
//           if (context.mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text('✅ فایل vcf به اشتراک گذاشته شد'),
//                 duration: Duration(seconds: 2),
//               ),
//             );
//           }
//         }
//       }
//     } catch (e) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('❌ خطا: $e'),
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//       debugPrint('Error sharing contact: $e');
//     }
//   }
// }import 'package:flutter/material.dart';
//
// class ToolbarTextWidget extends StatelessWidget {
//   final String text;
//   final GestureTapCallback? onTap;
//
//   const ToolbarTextWidget({
//     super.key,
//     required this.text,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       splashFactory: NoSplash.splashFactory,
//       highlightColor: Colors.transparent,
//       hoverColor: Colors.transparent,
//       splashColor: Colors.transparent,
//       onTap: onTap,
//       child: Text(text),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
// import '../../../../core/presentation/constant/size_constant.dart';
//
//
// class HomeBackground extends StatelessWidget {
//   final bool isGrey;
//   final Widget child;
//
//   const HomeBackground({
//     super.key,
//     required this.child,
//     this.isGrey = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     var colorScheme = Theme.of(context).colorScheme;
//     var color = isGrey
//         ? colorScheme.surfaceTint.withOpacity(0.04)
//         : colorScheme.background;
//
//     return Container(
//       padding: EdgeInsets.symmetric(
//         vertical: context.isDisplayLargeThanTablet ? 90 : 32,
//         horizontal: 32,
//       ),
//       color: color,
//       child: ConstrainedBox(
//         // جایگزین MaxWidthBox
//         constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
//         child: child,
//       ),
//     );
//   }
// }
//
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
// import '../../../../core/presentation/constant/size_constant.dart';
//
//
// class HomeBackground extends StatelessWidget {
//   final bool isGrey;
//   final Widget child;
//
//   const HomeBackground({
//     super.key,
//     required this.child,
//     this.isGrey = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     var colorScheme = Theme.of(context).colorScheme;
//     var color = isGrey
//         ? colorScheme.surfaceTint.withOpacity(0.04)
//         : colorScheme.background;
//
//     return Container(
//       padding: EdgeInsets.symmetric(
//         vertical: context.isDisplayLargeThanTablet ? 90 : 32,
//         horizontal: 32,
//       ),
//       color: color,
//       child: ConstrainedBox(
//         // جایگزین MaxWidthBox
//         constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
//         child: child,
//       ),
//     );
//   }
// }
//
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
//
// class DarkModeWidget extends StatefulWidget {
//   const DarkModeWidget({super.key});
//
//   @override
//   State<DarkModeWidget> createState() => _DarkModeWidgetState();
// }
//
// class _DarkModeWidgetState extends State<DarkModeWidget> {
//   @override
//   Widget build(BuildContext context) {
//     return IconButton(
//       onPressed: () {
//         context.setDarkOrLight();
//       },
//       icon: Icon(
//         !context.isDarkMode ? Icons.light_mode : Icons.mode_night,
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
//
// class ChipWidget extends StatelessWidget {
//   final String text;
//
//   const ChipWidget({
//     super.key,
//     required this.text,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: BoxDecoration(
//         shape: BoxShape.rectangle,
//         borderRadius: const BorderRadius.all(
//           Radius.circular(16),
//         ),
//         color: context.isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300,
//       ),
//       child: Text(
//         text,
//         style: context.bodySmall,
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
//
// class ChipWidget extends StatelessWidget {
//   final String text;
//
//   const ChipWidget({
//     super.key,
//     required this.text,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: BoxDecoration(
//         shape: BoxShape.rectangle,
//         borderRadius: const BorderRadius.all(
//           Radius.circular(16),
//         ),
//         color: context.isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300,
//       ),
//       child: Text(
//         text,
//         style: context.bodySmall,
//       ),
//     );
//   }
// }
// // lib/core/presentation/home/widget/category_bottom_sheet.dart
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:link_mita/core/data/models/category_model.dart';
// import 'package:link_mita/core/presentation/home/bloc/category_bloc.dart';
// import 'package:link_mita/core/presentation/home/bloc/category_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/category_state.dart';
// import 'package:link_mita/core/presentation/util/launch_util.dart';
//
//
//
// class CategoryBottomSheet extends StatefulWidget {
//   final String profileId;
//   final String type; // 'menu' یا 'portfolio'
//
//   const CategoryBottomSheet({
//     super.key,
//     required this.profileId,
//     required this.type,
//   });
//
//   @override
//   State<CategoryBottomSheet> createState() => _CategoryBottomSheetState();
//
//   static Future<void> show(
//       BuildContext context, {
//         required String profileId,
//         required String type,
//       }) {
//     final bloc = context.read<CategoryBloc>();
//
//     return showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       enableDrag: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (context) {
//         return BlocProvider.value(
//           value: bloc,
//           child: CategoryBottomSheet(
//             profileId: profileId,
//             type: type,
//           ),
//         );
//       },
//     );
//   }
// }
//
// class _CategoryBottomSheetState extends State<CategoryBottomSheet> {
//   final ScrollController _scrollController = ScrollController();
//   bool _isLoadingMore = false;
//
//   // ✅ حالت نمایش: true = لیست، false = گرید
//   bool _isListView = true;
//
//   // ✅ متد کمکی برای بررسی null یا خالی بودن
//   bool _isValid(String? value) {
//     return value != null && value.isNotEmpty && value != 'NULL';
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _scrollController.addListener(_onScroll);
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) {
//         context.read<CategoryBloc>().add(LoadCategoriesEvent(widget.profileId));
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _scrollController.removeListener(_onScroll);
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   void _onScroll() {
//     if (_isLoadingMore) return;
//     if (!_scrollController.hasClients) return;
//     if (_scrollController.position.pixels >=
//         _scrollController.position.maxScrollExtent - 200) {
//       final state = context.read<CategoryBloc>().state;
//       if (state.hasMore && state.status != CategoryStatus.loadingMore) {
//         _isLoadingMore = true;
//         context.read<CategoryBloc>().add(LoadMoreItemsEvent());
//         Future.delayed(const Duration(milliseconds: 500), () {
//           if (mounted) _isLoadingMore = false;
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return BlocConsumer<CategoryBloc, CategoryState>(
//       listener: (context, state) {
//         if (state.status == CategoryStatus.error && state.errorMessage != null) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.errorMessage!),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       },
//       builder: (context, state) {
//         final categories = widget.type == 'menu'
//             ? state.menuCategories
//             : state.portfolioCategories;
//
//         final title = widget.type == 'menu' ? 'منوها' : 'نمونه کارها';
//
//         if (state.status == CategoryStatus.loadingCategories) {
//           return Container(
//             height: MediaQuery.of(context).size.height * 0.5,
//             decoration: BoxDecoration(
//               color: colorScheme.background,
//               borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//             ),
//             child: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const CircularProgressIndicator.adaptive(),
//                   const SizedBox(height: 16),
//                   Text(
//                     'در حال بارگذاری دسته‌بندی‌ها...',
//                     style: TextStyle(color: colorScheme.onBackground),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }
//
//         if (categories.isEmpty) {
//           return Container(
//             height: MediaQuery.of(context).size.height * 0.3,
//             decoration: BoxDecoration(
//               color: colorScheme.background,
//               borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//             ),
//             child: Center(
//               child: Text(
//                 'هیچ دسته‌بندی وجود ندارد',
//                 style: TextStyle(color: colorScheme.onBackground),
//               ),
//             ),
//           );
//         }
//
//         if (state.selectedCategoryId == null && categories.isNotEmpty) {
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             if (mounted) {
//               context.read<CategoryBloc>().add(SelectCategoryEvent(
//                 categoryId: categories.first.$id!,
//                 type: widget.type,
//               ));
//             }
//           });
//         }
//
//         String? selectedId = state.selectedCategoryId;
//         if (selectedId != null &&
//             !categories.any((cat) => cat.$id == selectedId)) {
//           selectedId = categories.first.$id;
//         }
//
//         return Container(
//           height: MediaQuery.of(context).size.height * 0.9,
//           decoration: BoxDecoration(
//             color: colorScheme.background,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//           ),
//           child: Column(
//             children: [
//               _buildHeader(context, title, categories.length),
//               Divider(
//                 height: 1,
//                 color: colorScheme.outlineVariant.withOpacity(0.3),
//               ),
//               _buildCategoryTabs(context, categories, selectedId),
//               Divider(
//                 height: 1,
//                 color: colorScheme.outlineVariant.withOpacity(0.3),
//               ),
//               // ✅ دکمه تغییر حالت نمایش
//               _buildViewToggle(context),
//               Divider(
//                 height: 1,
//                 color: colorScheme.outlineVariant.withOpacity(0.3),
//               ),
//               _buildItemsList(context, state),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildHeader(BuildContext context, String title, int count) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//       child: Row(
//         children: [
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: colorScheme.onBackground,
//                   ),
//                 ),
//                 Text(
//                   '$count دسته‌بندی',
//                   style: TextStyle(
//                     color: colorScheme.onSurfaceVariant,
//                     fontSize: 12,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               'بستن',
//               style: TextStyle(
//                 color: colorScheme.primary,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCategoryTabs(
//       BuildContext context,
//       List<CategoryModel> categories,
//       String? selectedId,
//       ) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return Container(
//       height: 80,
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         itemCount: categories.length,
//         itemBuilder: (context, index) {
//           final category = categories[index];
//           final isSelected = selectedId == category.$id;
//
//           // ✅ فقط نام دسته‌بندی رو بررسی می‌کنیم، اگر نباشه نمایش نمیده
//           final hasName = _isValid(category.name_fa);
//           if (!hasName) return const SizedBox.shrink();
//
//           return GestureDetector(
//             onTap: () {
//               if (selectedId != category.$id) {
//                 context.read<CategoryBloc>().add(
//                   ChangeCategoryEvent(category.$id!),
//                 );
//               }
//             },
//             child: Container(
//               margin: const EdgeInsets.only(right: 12),
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 16,
//                 vertical: 8,
//               ),
//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? colorScheme.primary
//                     : colorScheme.surfaceVariant.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: isSelected ? colorScheme.primary : Colors.transparent,
//                   width: 2,
//                 ),
//               ),
//               child: Center(
//                 child: Text(
//                   category.name_fa!,
//                   style: TextStyle(
//                     color: isSelected
//                         ? colorScheme.onPrimary
//                         : colorScheme.onSurface,
//                     fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                     fontSize: 14,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   // ✅ دکمه تغییر حالت نمایش
//   Widget _buildViewToggle(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               color: colorScheme.surfaceVariant.withOpacity(0.5),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Row(
//               children: [
//                 // ✅ دکمه حالت لیست
//                 _buildToggleButton(
//                   context: context,
//                   icon: Icons.view_list,
//                   isSelected: _isListView,
//                   onTap: () {
//                     setState(() {
//                       _isListView = true;
//                     });
//                   },
//                 ),
//                 // ✅ دکمه حالت گرید
//                 _buildToggleButton(
//                   context: context,
//                   icon: Icons.grid_view,
//                   isSelected: !_isListView,
//                   onTap: () {
//                     setState(() {
//                       _isListView = false;
//                     });
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildToggleButton({
//     required BuildContext context,
//     required IconData icon,
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: isSelected ? colorScheme.primary : Colors.transparent,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Icon(
//           icon,
//           size: 20,
//           color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
//         ),
//       ),
//     );
//   }
//   Widget _buildItemsList(BuildContext context, CategoryState state) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     if (state.status == CategoryStatus.loadingFirstPage) {
//       return Expanded(
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const CircularProgressIndicator.adaptive(),
//               const SizedBox(height: 16),
//               Text(
//                 'در حال بارگذاری آیتم‌ها...',
//                 style: TextStyle(color: colorScheme.onBackground),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (state.categoryItems.isEmpty) {
//       return Expanded(
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.inbox_outlined,
//                 size: 60,
//                 color: colorScheme.onSurfaceVariant,
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'هیچ آیتمی در این دسته‌بندی وجود ندارد',
//                 style: TextStyle(
//                   color: colorScheme.onSurfaceVariant,
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     // ✅ برای حالت لیست: همه آیتم‌ها
//     if (_isListView) {
//       int childCount = state.categoryItems.length;
//       if (state.hasMore) childCount += 1;
//
//       return Expanded(
//         child: ListView.builder(
//           controller: _scrollController,
//           physics: const BouncingScrollPhysics(),
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           itemCount: childCount,
//           itemBuilder: (context, index) {
//             if (index >= state.categoryItems.length) {
//               return const Padding(
//                 padding: EdgeInsets.symmetric(vertical: 16),
//                 child: Center(
//                   child: CircularProgressIndicator.adaptive(),
//                 ),
//               );
//             }
//             final item = state.categoryItems[index];
//             return _buildItemCard(context, item);
//           },
//         ),
//       );
//     }
//
//     // ✅ برای حالت گرید: فقط آیتم‌هایی که عکس دارند
//     final itemsWithImage = state.categoryItems
//         .where((item) => _isValid(item.image_url))
//         .toList();
//
//     if (itemsWithImage.isEmpty) {
//       return Expanded(
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.inbox_outlined,
//                 size: 60,
//                 color: colorScheme.onSurfaceVariant,
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'هیچ آیتمی با عکس وجود ندارد',
//                 style: TextStyle(
//                   color: colorScheme.onSurfaceVariant,
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     int childCount = itemsWithImage.length;
//     if (state.hasMore) childCount += 1;
//
//     return Expanded(
//       child: GridView.builder(
//         controller: _scrollController,
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 2,
//           crossAxisSpacing: 12,
//           mainAxisSpacing: 12,
//           childAspectRatio: 1.0,
//         ),
//         itemCount: childCount,
//         itemBuilder: (context, index) {
//           if (index >= itemsWithImage.length) {
//             return const Center(
//               child: CircularProgressIndicator.adaptive(),
//             );
//           }
//           final item = itemsWithImage[index];
//           return _buildGridItemCard(context, item);
//         },
//       ),
//     );
//   }
//
// // ✅ کارت حالت گرید (فقط عکس)
//   Widget _buildGridItemCard(BuildContext context, CategoryItemModel item) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return GestureDetector(
//       onTap: () => CategoryItemDetail.show(context, item),
//       child: Container(
//         decoration: BoxDecoration(
//           color: colorScheme.surface,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               spreadRadius: 1,
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//           border: Border.all(
//             color: colorScheme.outlineVariant.withOpacity(0.3),
//             width: 1,
//           ),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: Image.network(
//             item.image_url!,
//             width: double.infinity,
//             height: double.infinity,
//             fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => const SizedBox.shrink(),
//             loadingBuilder: (context, child, loadingProgress) {
//               if (loadingProgress == null) return child;
//               return Container(
//                 color: colorScheme.surfaceVariant,
//                 child: const Center(
//                   child: CircularProgressIndicator.adaptive(strokeWidth: 2),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildItemCard(BuildContext context, CategoryItemModel item) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     final hasPrice = _isValid(item.price) && item.price != '0';
//     final hasDescription = _isValid(item.description);
//     final hasImage = _isValid(item.image_url);
//     final hasTitle = _isValid(item.title);
//
//     if (!hasTitle && !hasDescription && !hasPrice && !hasImage) {
//       return const SizedBox.shrink();
//     }
//
//     return GestureDetector(
//       onTap: () => CategoryItemDetail.show(context, item),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         decoration: BoxDecoration(
//           color: colorScheme.surface,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               spreadRadius: 1,
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//           border: Border.all(
//             color: colorScheme.outlineVariant.withOpacity(0.3),
//             width: 1,
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               if (hasImage)
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: _buildNetworkImage(item.image_url!),
//                 ),
//               if (hasImage) const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (hasTitle)
//                       Text(
//                         item.title!,
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: colorScheme.onSurface,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     if (hasTitle && hasDescription) const SizedBox(height: 6),
//                     if (hasDescription)
//                       Text(
//                         item.description!,
//                         style: TextStyle(
//                           color: colorScheme.onSurfaceVariant,
//                           fontSize: 14,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     if ((hasTitle || hasDescription) && hasPrice)
//                       const SizedBox(height: 8),
//                     if (hasPrice)
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.green.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             const Icon(
//                               Icons.attach_money,
//                               size: 14,
//                               color: Colors.green,
//                             ),
//                             Text(
//                               _formatPrice(item.price),
//                               style: const TextStyle(
//                                 color: Colors.green,
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 13,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: colorScheme.primaryContainer.withOpacity(0.3),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.arrow_forward_ios,
//                   size: 18,
//                   color: colorScheme.primary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
//
//   Widget _buildNetworkImage(String imageUrl) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return Image.network(
//       imageUrl,
//       width: 80,
//       height: 80,
//       fit: BoxFit.cover,
//       errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Container(
//           width: 80,
//           height: 80,
//           decoration: BoxDecoration(
//             color: colorScheme.surfaceVariant,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: const Center(
//             child: SizedBox(
//               width: 24,
//               height: 24,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildPlaceholderImage() {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return Container(
//       width: 80,
//       height: 80,
//       decoration: BoxDecoration(
//         color: colorScheme.surfaceVariant,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Icon(
//         Icons.image_not_supported,
//         color: colorScheme.onSurfaceVariant,
//         size: 30,
//       ),
//     );
//   }
//
//   String _formatPrice(dynamic price) {
//     if (price == null || price == 'NULL' || price == '') return '';
//     String priceStr = price.toString().replaceAll(RegExp(r'[^0-9]'), '');
//     if (priceStr.isEmpty) return '';
//     try {
//       final number = int.parse(priceStr);
//       final formatter = NumberFormat('#,###');
//       return formatter.format(number);
//     } catch (_) {
//       return priceStr;
//     }
//   }
// }
//
//
// class CategoryItemDetail extends StatelessWidget {
//   final CategoryItemModel item;
//
//   const CategoryItemDetail({
//     super.key,
//     required this.item,
//   });
//
//   static Future<void> show(BuildContext context, CategoryItemModel item) {
//     return showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (context) => CategoryItemDetail(item: item),
//     );
//   }
//
//   // ✅ متد کمکی برای بررسی null یا خالی بودن
//   bool _isValid(String? value) {
//     return value != null && value.isNotEmpty && value != 'NULL';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     // ✅ بررسی‌ها
//     final hasPrice = _isValid(item.price) && item.price != '0';
//     final hasLink = _isValid(item.click_url);
//     final hasDescription = _isValid(item.description);
//     final hasImage = _isValid(item.image_url);
//
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.85,
//       decoration: BoxDecoration(
//         color: colorScheme.background,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             // نشانگر کشویی
//             Center(
//               child: Container(
//                 width: 40,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: colorScheme.outlineVariant,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 margin: const EdgeInsets.only(bottom: 16),
//               ),
//             ),
//
//             // ✅ تصویر با قابلیت زوم - فقط اگر وجود داشته باشد
//             if (hasImage)
//               _buildLargeImage(item.image_url!, context),
//
//             if (hasImage) const SizedBox(height: 20),
//
//             // ✅ عنوان - فقط اگر وجود داشته باشد
//             if (_isValid(item.title))
//               Text(
//                 item.title!,
//                 style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: colorScheme.onBackground,
//                 ),
//                 textAlign: TextAlign.right,
//               ),
//
//             if (_isValid(item.title)) const SizedBox(height: 12),
//
//             // ✅ برچسب قیمت - فقط اگر وجود داشته باشد
//             if (hasPrice)
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 4,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.green.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const Icon(
//                           Icons.attach_money,
//                           size: 16,
//                           color: Colors.green,
//                         ),
//                         Text(
//                           _formatPrice(item.price),
//                           style: const TextStyle(
//                             color: Colors.green,
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//
//             if (hasPrice) const SizedBox(height: 16),
//
//             // ✅ توضیحات - فقط اگر وجود داشته باشد
//             if (hasDescription)
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text(
//                     'توضیحات',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: colorScheme.onBackground,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: colorScheme.surfaceVariant.withOpacity(0.3),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       textAlign: TextAlign.right,
//                       item.description!,
//                       style: TextStyle(
//                         color: colorScheme.onSurfaceVariant,
//                         fontSize: 15,
//                         height: 1.6,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//
//             if (hasDescription) const SizedBox(height: 20),
//
//             // ✅ دکمه‌ها
//             Row(
//               children: [
//                 // ✅ دکمه باز کردن لینک - فقط اگر لینک داشته باشد
//                 if (hasLink)
//                   Expanded(
//                     child: FilledButton.icon(
//                       onPressed: () {
//                         Navigator.pop(context);
//                         LaunchUtil.launchWeb(
//                           item.click_url!,
//                           item.$id ?? '',
//                         );
//                       },
//                       icon: const Icon(Icons.open_in_browser),
//                       label: const Text('باز کردن لینک'),
//                       style: FilledButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                     ),
//                   ),
//
//                 // ✅ فاصله بین دکمه‌ها - فقط اگر لینک وجود داشته باشد
//                 if (hasLink) const SizedBox(width: 12),
//
//                 // ✅ دکمه بستن - همیشه نمایش داده می‌شود
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => Navigator.pop(context),
//                     label: const Text('بستن'),
//                     style: OutlinedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ✅ ویجت نمایش تصویر با ابعاد طبیعی و قابلیت زوم
//   Widget _buildLargeImage(String imageUrl, BuildContext context) {
//     return _ImageWithNaturalSize(
//       imageUrl: imageUrl,
//       maxHeight: 500,
//     );
//   }
//
//   String _formatPrice(dynamic price) {
//     if (price == null || price == 'NULL' || price == '') return '';
//     String priceStr = price.toString().replaceAll(RegExp(r'[^0-9]'), '');
//     if (priceStr.isEmpty) return '';
//     try {
//       final number = int.parse(priceStr);
//       final formatter = NumberFormat('#,###');
//       return formatter.format(number);
//     } catch (_) {
//       return priceStr;
//     }
//   }
// }
//
// // ============================================
// // ✅ ویجت کمکی برای تشخیص ابعاد تصویر با قابلیت زوم
// // ============================================
//
// class _ImageWithNaturalSize extends StatefulWidget {
//   final String imageUrl;
//   final double maxHeight;
//
//   const _ImageWithNaturalSize({
//     required this.imageUrl,
//     this.maxHeight = 400,
//   });
//
//   @override
//   State<_ImageWithNaturalSize> createState() => _ImageWithNaturalSizeState();
// }
//
// class _ImageWithNaturalSizeState extends State<_ImageWithNaturalSize> {
//   Size? _imageSize;
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadImageSize();
//   }
//
//   Future<void> _loadImageSize() async {
//     try {
//       final completer = Completer<Size>();
//       final image = NetworkImage(widget.imageUrl);
//       image.resolve(ImageConfiguration.empty).addListener(
//         ImageStreamListener(
//               (info, _) {
//             if (!completer.isCompleted) {
//               completer.complete(Size(
//                 info.image.width.toDouble(),
//                 info.image.height.toDouble(),
//               ));
//             }
//           },
//           onError: (_, __) {
//             if (!completer.isCompleted) {
//               completer.completeError('Error loading image');
//             }
//           },
//         ),
//       );
//
//       final size = await completer.future;
//       if (mounted) {
//         setState(() {
//           _imageSize = size;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//
//     if (_isLoading) {
//       return Container(
//         height: 250,
//         decoration: BoxDecoration(
//           color: colorScheme.surfaceVariant,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: const Center(child: CircularProgressIndicator.adaptive()),
//       );
//     }
//
//     if (_imageSize == null) {
//       return Container(
//         height: 250,
//         decoration: BoxDecoration(
//           color: colorScheme.surfaceVariant,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Icon(
//           Icons.broken_image,
//           color: colorScheme.onSurfaceVariant,
//           size: 60,
//         ),
//       );
//     }
//
//     final screenWidth = MediaQuery.of(context).size.width - 40;
//     final aspectRatio = _imageSize!.width / _imageSize!.height;
//     final calculatedHeight = screenWidth / aspectRatio;
//     final finalHeight = calculatedHeight.clamp(200.0, widget.maxHeight);
//
//     // ✅ استفاده از InteractiveViewer برای قابلیت زوم
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(16),
//       child: InteractiveViewer(
//         minScale: 0.8,
//         maxScale: 4.0,
//         child: Image.network(
//           widget.imageUrl,
//           width: double.infinity,
//           height: finalHeight,
//           fit: BoxFit.contain,
//           errorBuilder: (_, __, ___) => Container(
//             height: 250,
//             decoration: BoxDecoration(
//               color: colorScheme.surfaceVariant,
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: Icon(
//               Icons.broken_image,
//               color: colorScheme.onSurfaceVariant,
//               size: 60,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:link_mita/core/data/models/profile_response_model.dart';
// import 'package:link_mita/core/di/injection.dart';
// import 'package:link_mita/core/presentation/constant/gap_constant.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
// import 'package:link_mita/core/presentation/home/bloc/category_bloc.dart';
// import 'package:link_mita/core/presentation/home/bloc/profile_bloc.dart';
// import 'package:link_mita/core/presentation/home/bloc/profile_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/profile_state.dart';
// import 'package:link_mita/core/presentation/home/bloc/visit_bloc.dart';
// import 'package:link_mita/core/presentation/home/widget/category_bottom_sheet.dart';
// import 'package:link_mita/core/presentation/home/widget/chip_widget.dart';
// import 'package:link_mita/core/presentation/home/widget/dark_mode_widget.dart';
// import 'package:link_mita/core/presentation/home/widget/home_background.dart';
// import 'package:link_mita/core/presentation/home/widget/toolbar_text_widget.dart';
// import 'package:link_mita/core/presentation/util/launch_util.dart';
// import 'package:link_mita/core/presentation/widget/image_loader.dart';
// import 'package:lottie/lottie.dart';
// import 'package:responsive_framework/responsive_framework.dart';
// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:link_mita/core/presentation/constant/size_constant.dart';
// import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
// import 'package:flutter_markdown/flutter_markdown.dart';
// import 'package:flutter/foundation.dart';
//
//
// class _ContactActions extends StatelessWidget {
//   final String phoneNumber;
//
//   const _ContactActions({required this.phoneNumber});
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.end,
//       children: [
//         _ContactButton(
//           imagePath: 'assets/icons/call_icon.png',  // استفاده از مسیر تصویر
//           label: 'تماس',
//           onTap: () => LaunchUtil.launchPhone(phoneNumber),
//           color: Colors.green,
//         ),
//         GapConstant.w16,
//         _ContactButton(
//           imagePath: 'assets/icons/calling_icon.png',  // استفاده از مسیر تصویر
//           label: 'پیامک',
//           onTap: () => LaunchUtil.launchSms(phoneNumber),
//           color: Colors.blue,
//         ),
//       ],
//     );
//   }
// }
// // class _ContactActions extends StatelessWidget {
// //   final String phoneNumber;
// //
// //   const _ContactActions({required this.phoneNumber});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Row(
// //       mainAxisAlignment: MainAxisAlignment.end,
// //       children: [
// //         _ContactButton(
// //           icon: Icons.phone,
// //           label: 'تماس',
// //           onTap: () => LaunchUtil.launchPhone(phoneNumber),
// //           color: Colors.green,
// //         ),/
// //         GapConstant.w16,
// //         _ContactButton(
// //           icon: Icons.sms,
// //           label: 'پیامک',
// //           onTap: () => LaunchUtil.launchSms(phoneNumber),
// //           color: Colors.blue,
// //         ),
// //       ],
// //     );
// //   }
// // }
//
//
// class _ContactButton extends StatelessWidget {
//   final String imagePath;  // تغییر از IconData به String
//   final String label;
//   final VoidCallback onTap;
//   final Color color;
//
//   const _ContactButton({
//     required this.imagePath,  // تغییر
//     required this.label,
//     required this.onTap,
//     required this.color,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDarkMode;
//     final colorScheme = Theme.of(context).colorScheme;
//
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: Container(
//         width: 87,
//         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
//         decoration: BoxDecoration(
//           color: color.withOpacity(isDark ? 0.2 : 0.1),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: color.withOpacity(isDark ? 0.3 : 0.2),
//             width: 1,
//           ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // استفاده از ColorFiltered برای حساسیت به تم
//             ColorFiltered(
//               colorFilter: ColorFilter.mode(
//                 isDark ? Colors.white : Colors.black87,
//                 BlendMode.srcIn,
//               ),
//               child: Image.asset(
//
//                 imagePath,
//                 width: 20,
//                 height: 20,
//                 fit: BoxFit.contain,
//               ),
//             ),
//             GapConstant.w4,
//             Text(
//               label,
//               style: context.bodyMedium?.copyWith(
//                 color: isDark ? Colors.white : Colors.black87,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// // class _ContactButton extends StatelessWidget {
// //   final IconData icon;
// //   final String label;
// //   final VoidCallback onTap;
// //   final Color color;
// //
// //   const _ContactButton({
// //     required this.icon,
// //     required this.label,
// //     required this.onTap,
// //     required this.color,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final isDark = context.isDarkMode;
// //
// //     return InkWell(
// //       onTap: onTap,
// //       borderRadius: BorderRadius.circular(12),
// //       child: Container(
// //         width: 88,
// //         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
// //         decoration: BoxDecoration(
// //           color: color.withOpacity(isDark ? 0.2 : 0.1),
// //           borderRadius: BorderRadius.circular(12),
// //           border: Border.all(
// //             color: color.withOpacity(isDark ? 0.3 : 0.2),
// //             width: 1,
// //           ),
// //         ),
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(icon, color: color, size: 20),
// //             GapConstant.w8,
// //             Text(
// //               label,
// //               style: context.bodyMedium?.copyWith(
// //                 color: isDark ? Colors.white : Colors.black87,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
//
// class _ProfileHeader extends StatelessWidget {
//   final ProfileModel profile;
//
//   const _ProfileHeader({required this.profile});
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       child: ResponsiveRowColumn(
//         columnMainAxisAlignment: MainAxisAlignment.center,
//         columnSpacing: 32,
//         rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
//         layout: context.isDisplayLargeThanTablet
//             ? ResponsiveRowColumnType.ROW
//             : ResponsiveRowColumnType.COLUMN,
//         children: [
//           ResponsiveRowColumnItem(
//             rowFlex: 4,
//             columnOrder: 1,
//             child: _rightLayout(context),
//           ),
//           ResponsiveRowColumnItem(
//             rowFlex: 5,
//             columnOrder: 2,
//             child: _leftLayout(context),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _rightLayout(BuildContext context) {
//     final logoUrl = profile.logo_url ?? '';
//     if (logoUrl.isEmpty) return const SizedBox.shrink();
//
//     final shouldChangeColor = profile.change_logo_color ?? false;
//
//     return ConstrainedBox(
//       constraints: BoxConstraints(
//         maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
//       ),
//       child: ImageLoader(
//         logoUrl,
//         height: context.isDisplayLargeThanTablet ? 340 : 280,
//         width: context.isDisplayLargeThanTablet ? 340 : 280,
//         fit: BoxFit.cover,
//         useLoading: true,
//         changeColorByTheme: shouldChangeColor,
//         lightModeColor: Colors.black,
//         darkModeColor: Colors.white,
//       ),
//     );
//   }
//
//   Widget _leftLayout(BuildContext context) {
//     final fullname = profile.fullname ?? '';
//     final bio = profile.bio ?? '';
//     final phone = profile.phone ?? '';
//
//     final showPhone = (profile.view_phone_number ?? false) && phone.isNotEmpty;
//     final showSaveContact = (profile.save_contact ?? false) && phone.isNotEmpty;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         if (fullname.isNotEmpty)
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Lottie.asset('assets/lottie/lo_hello.json', width: 70),
//               Text(
//                 fullname,
//                 style: context.displaySmall?.copyWith(
//                   fontWeight: FontWeight.w900,
//                 ),
//                 textScaleFactor: context.titleScaleFactor,
//               ),
//             ],
//           ),
//         if (fullname.isNotEmpty) GapConstant.h16,
//
//         if (bio.isNotEmpty)
//           Text(textAlign: TextAlign.end, bio, style: context.bodyMedium),
//         if (bio.isNotEmpty) GapConstant.h16,
//
//         if (showPhone) ...[
//           Text(
//             textAlign: TextAlign.end,
//             phone,
//             style: context.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
//           ),
//           if (phone.isNotEmpty) GapConstant.h16,
//           _ContactActions(phoneNumber: phone),
//           GapConstant.h16,
//         ],
//
//         if (showSaveContact) _buttonConnect(context),
//       ],
//     );
//   }
//
//   Widget _buttonConnect(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//     final isDark = context.isDarkMode;
//
//     final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
//     final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
//
//     return SizedBox(
//       height: 56,
//       width: 190,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           elevation: 0,
//           backgroundColor: buttonColor,
//           foregroundColor: isDark ? Colors.white : Colors.black87,
//           overlayColor: Colors.transparent,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//             side: BorderSide(color: borderColor, width: 0.5),
//           ),
//         ),
//         onPressed: () => _saveContact(context),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const _ThemedLottie(
//               assetPath: 'assets/lottie/save_to_contact.json',
//               width: 35,
//               height: 35,
//             ),
//             GapConstant.w4,
//             Text(
//               'ذخیره در مخاطبین',
//               style: context.bodyMedium?.copyWith(
//                 color: isDark ? Colors.white : Colors.black87,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _saveContact(BuildContext context) async {
//     try {
//       final fullname = profile.fullname ?? '';
//       final phone = profile.phone ?? '';
//       final brandName = profile.brand_name ?? '';
//
//       StringBuffer vcf = StringBuffer();
//       vcf.writeln('BEGIN:VCARD');
//       vcf.writeln('VERSION:3.0');
//       vcf.writeln('PRODID:-//Apple Inc.//iPhone OS 15.8.5//EN');
//       vcf.writeln('N:;$fullname;;;');
//       vcf.writeln('FN:$fullname');
//
//       if (brandName.isNotEmpty) {
//         vcf.writeln('ORG:$brandName;');
//       }
//
//       if (phone.isNotEmpty) {
//         vcf.writeln('TEL;type=CELL;type=VOICE;type=pref:$phone');
//       }
//
//       vcf.writeln('END:VCARD');
//
//       final vcfContent = vcf.toString();
//       final fileName = "${fullname.replaceAll(' ', '_')}_Contact.vcf";
//
//       await LaunchUtil.shareContact(context, vcfContent, fileName);
//     } catch (e) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('❌ خطا: $e'),
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//       debugPrint('Error saving contact: $e');
//     }
//   }
// }
//
// class ProfilePage extends StatefulWidget {
//   final String domain;
//   final String? path;
//
//   const ProfilePage({super.key, required this.domain, this.path});
//
//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }
//
// class _ProfilePageState extends State<ProfilePage> {
//   late final ProfileBloc _profileBloc;
//   final ItemScrollController _itemScrollController = ItemScrollController();
//
//   // ✅ کلیدهای جهانی برای هر بخش
//   final GlobalKey _profileHeaderKey = GlobalKey();
//   final GlobalKey _pageTypeKey = GlobalKey();
//   final GlobalKey _bankCardsKey = GlobalKey();
//   final GlobalKey _linksKey = GlobalKey();
//   final GlobalKey _addressKey = GlobalKey();
//   final GlobalKey _customLinksKey = GlobalKey();
//   final GlobalKey _contactKey = GlobalKey();
//
//   @override
//   void initState() {
//     super.initState();
//
//     debugPrint('================================');
//     debugPrint('PROFILE PAGE');
//     debugPrint('DOMAIN=${widget.domain}');
//     debugPrint('PATH=${widget.path}');
//     debugPrint('================================');
//
//     _profileBloc = getIt<ProfileBloc>()
//       ..add(GetProfileEvent(domain: widget.domain, path: widget.path));
//   }
//
//   @override
//   void dispose() {
//     _profileBloc.close();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(value: _profileBloc, child: _buildContent());
//   }
//
//   Widget _buildContent() {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider.value(value: _profileBloc),
//         BlocProvider(create: (context) => getIt<VisitBloc>()),
//         BlocProvider(create: (context) => getIt<CategoryBloc>()), // ✅ اینجا CategoryBloc را ایجاد می‌کنیم
//       ],
//       child: ValueListenableBuilder(
//         valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
//         builder: (context, _, __) {
//           return Scaffold(
//             appBar: _appBar(context),
//             body: _body(context),
//             endDrawer: _drawer(context),
//           );
//         },
//       ),
//     );
//   }
//
//
//   AppBar _appBar(BuildContext context) {
//     return AppBar(
//       centerTitle: false,
//       automaticallyImplyLeading: false,
//       titleSpacing: 32,
//       titleTextStyle: Theme.of(context).textTheme.titleSmall,
//       scrolledUnderElevation: 4,
//       shadowColor: Colors.grey.shade50.withOpacity(0.2),
//       title: _appBarContent(context),
//     );
//   }
//
//   Widget _appBarContent(BuildContext context) {
//     return BlocBuilder<ProfileBloc, ProfileState>(
//       builder: (context, state) {
//         String brandName = '@TmLink';
//         ProfileModel? profile;
//
//         if (state is GetProfileLoaded) {
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             profile = ProfileModel.fromJson(profileData['profile']);
//             final name = profile?.brand_name ?? '';
//             brandName = name.isNotEmpty ? '@$name' : '@TmLink';
//           }
//         }
//
//         return Center(
//           child: ConstrainedBox(
//             constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   brandName,
//                   style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 if (context.isDisplayLargeThanTablet && profile != null)
//                   _toolbarItems(context, profile!),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _toolbarItems(BuildContext context, ProfileModel profile) {
//     final items = _generateToolbarItem(profile).reversed.toList();
//
//     return Row(
//       children: [
//         ...items
//             .map(
//               (e) => Padding(
//             padding: const EdgeInsets.only(left: 24),
//             child: ToolbarTextWidget(text: e.text, onTap: e.onTap),
//           ),
//         )
//             .toList(),
//         GapConstant.w24,
//         const DarkModeWidget(),
//       ],
//     );
//   }
//
//   Widget? _drawer(BuildContext context) {
//     if (context.isDisplayLargeThanTablet) return null;
//
//     return BlocBuilder<ProfileBloc, ProfileState>(
//       builder: (context, state) {
//         if (state is GetProfileLoaded) {
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             final profile = ProfileModel.fromJson(profileData['profile']);
//             return _ProfileDrawer(items: _generateToolbarItem(profile));
//           }
//         }
//         return const SizedBox.shrink();
//       },
//     );
//   }
//
//   Widget _body(BuildContext context) {
//     return BlocBuilder<ProfileBloc, ProfileState>(
//       builder: (context, state) {
//         if (state is GetProfileLoading) {
//           return const Center(child: CircularProgressIndicator.adaptive());
//         }
//
//         if (state is GetProfileError) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text(
//                   '⚠️ خطا در اتصال',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'خطا: ${state.message}',
//                   style: const TextStyle(fontSize: 14, color: Colors.grey),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 16),
//                 const Text(
//                   '🔒🍬 لطفاً قند شکن خود را خاموش کنید و دوباره تلاش کنید',
//                   style: TextStyle(fontSize: 14, color: Colors.orange),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 24),
//                 ElevatedButton(
//                   onPressed: () {
//                     context.read<ProfileBloc>().add(
//                       GetProfileEvent(domain: widget.domain, path: widget.path),
//                     );
//                   },
//                   child: const Text('تلاش دوباره'),
//                 ),
//               ],
//             ),
//           );
//         }
//         if (state is GetProfileLoaded) {
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             final profile = ProfileModel.fromJson(profileData['profile']);
//             final items = _buildBodyItems(profile);
//
//             return ScrollablePositionedList.builder(
//               itemCount: items.length,
//               itemBuilder: (context, index) => items[index],
//               itemScrollController: _itemScrollController,
//             );
//           }
//           return const SizedBox.shrink();
//         }
//
//         return const SizedBox.shrink();
//       },
//     );
//   }
//
//   // ✅ متد اسکرول به یک کلید خاص
//   void _scrollToKey(GlobalKey key) {
//     final context = key.currentContext;
//     if (context != null) {
//       Scrollable.ensureVisible(
//         context,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//   List<Widget> _buildBodyItems(ProfileModel profile) {
//     List<Widget> items = [];
//     int greyIndex = 0;
//
//     // ===== 1. هدر پروفایل =====
//     final hasHeaderInfo =
//         (profile.fullname != null && profile.fullname!.isNotEmpty) ||
//             (profile.bio != null && profile.bio!.isNotEmpty) ||
//             (profile.phone != null && profile.phone!.isNotEmpty) ||
//             (profile.logo_url != null && profile.logo_url!.isNotEmpty);
//
//     if (hasHeaderInfo) {
//       items.add(
//         Container(
//           key: _profileHeaderKey,
//           child: _ProfileHeader(profile: profile),
//         ),
//       );
//     }
//
//     // ===== 2. بخش page_type =====
//     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
//       final filteredTypes = profile.page_type!
//           .where((type) => type != PageType.empty)
//           .toList();
//
//       if (filteredTypes.isNotEmpty) {
//         items.add(
//           Container(
//             key: _pageTypeKey,
//             child: _PageTypeSection(
//               pageTypes: filteredTypes,
//               isGrey: greyIndex % 2 == 0,
//               profileId: profile.$id ?? '', // ✅ ارسال profileId
//             ),
//           ),
//         );
//         greyIndex++;
//       }
//     }
//
//     // ===== 3. شماره کارت =====
//     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
//       items.add(
//         Container(
//           key: _bankCardsKey,
//           child: _BankCardsSection(
//             cards: profile.bank_cards!,
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 4. لینک‌ها =====
//     final hasLinks =
//         profile.links != null &&
//             ((profile.links!.social ?? []).isNotEmpty ||
//                 (profile.links!.audio ?? []).isNotEmpty ||
//                 (profile.links!.video ?? []).isNotEmpty ||
//                 (profile.links!.messenger ?? []).isNotEmpty);
//
//     if (hasLinks) {
//       items.add(
//         Container(
//           key: _linksKey,
//           child: _AllLinksSection(
//             social: profile.links!.social ?? [],
//             audio: profile.links!.audio ?? [],
//             video: profile.links!.video ?? [],
//             messenger: profile.links!.messenger ?? [],
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 5. آدرس =====
//     if (profile.address != null && profile.address!.isNotEmpty) {
//       items.add(
//         Container(
//           key: _addressKey,
//           child: _LinksSection(
//             title: 'آدرس',
//             items: profile.address!,
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 6. لینک‌های سفارشی =====
//     if (profile.custom != null && profile.custom!.isNotEmpty) {
//       items.add(
//         Container(
//           key: _customLinksKey,
//           child: _CustomLinksSection(
//             items: profile.custom!,
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 7. بخش Contact (ثابت) =====
//     items.add(
//       Container(
//         key: _contactKey,
//         child: ContactLayout(isGrey: greyIndex % 2 == 0),
//       ),
//     );
//     greyIndex++;
//     // ===== حالت خالی =====
//     if (items.isEmpty) {
//       items.add(const _EmptyState());
//     }
//
//     // ===== فوتر =====
//     items.add(const BottomLayout());
//
//     return items;
//   }
//
//   List<_ToolbarItem> _generateToolbarItem(ProfileModel profile) {
//     List<_ToolbarItem> items = [];
//
//     // 1. اطلاعات من - همیشه
//     items.add(
//       _ToolbarItem(
//         text: 'اطلاعات من',
//         onTap: () => _scrollToKey(_profileHeaderKey),
//       ),
//     );
//
//     // 2. بخش page_type
//     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
//       final filteredTypes = profile.page_type!
//           .where((type) => type != PageType.empty)
//           .toList();
//
//       if (filteredTypes.isNotEmpty) {
//         items.add(
//           _ToolbarItem(
//             text: 'نوع صفحه',
//             onTap: () => _scrollToKey(_pageTypeKey),
//           ),
//         );
//       }
//     }
//
//     // 3. شماره کارت
//     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
//       items.add(
//         _ToolbarItem(
//           text: 'شماره کارت',
//           onTap: () => _scrollToKey(_bankCardsKey),
//         ),
//       );
//     }
//
//     // 4. ارتباط با من
//     final hasLinks =
//         profile.links != null &&
//             ((profile.links!.social != null && profile.links!.social!.isNotEmpty) ||
//                 (profile.links!.audio != null &&
//                     profile.links!.audio!.isNotEmpty) ||
//                 (profile.links!.video != null &&
//                     profile.links!.video!.isNotEmpty) ||
//                 (profile.links!.messenger != null &&
//                     profile.links!.messenger!.isNotEmpty));
//
//     if (hasLinks) {
//       items.add(
//         _ToolbarItem(
//           text: 'ارتباط با من',
//           onTap: () => _scrollToKey(_linksKey),
//         ),
//       );
//     }
//
//     // 5. آدرس
//     if (profile.address != null && profile.address!.isNotEmpty) {
//       items.add(
//         _ToolbarItem(text: 'آدرس', onTap: () => _scrollToKey(_addressKey)),
//       );
//     }
//
//     // 6. لینک‌های سفارشی
//     if (profile.custom != null && profile.custom!.isNotEmpty) {
//       items.add(
//         _ToolbarItem(
//           text: 'لینک‌های سفارشی',
//           onTap: () => _scrollToKey(_customLinksKey),
//         ),
//       );
//     }
//
//     return items;
//   }
// }
//
// // ===== وضعیت خالی =====
// class _EmptyState extends StatelessWidget {
//   const _EmptyState();
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: MediaQuery.of(context).size.height * 0.6,
//       child: const Center(
//         child: Padding(
//           padding: EdgeInsets.all(32.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.info_outline, size: 64, color: Colors.grey),
//               SizedBox(height: 16),
//               Text(
//                 'هیچ اطلاعاتی برای نمایش وجود ندارد',
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _AllLinksSection extends StatelessWidget {
//   final List<ProfileLinkModel> social;
//   final List<ProfileLinkModel> audio;
//   final List<ProfileLinkModel> video;
//   final List<ProfileLinkModel> messenger;
//   final bool isGrey;
//
//   const _AllLinksSection({
//     required this.social,
//     required this.audio,
//     required this.video,
//     required this.messenger,
//     this.isGrey = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final allLinks = [...social, ...audio, ...video, ...messenger];
//
//     if (allLinks.isEmpty) return const SizedBox.shrink();
//
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//           const ChipWidget(text: 'ارتباط با من'),
//           GapConstant.h56,
//           Wrap(
//             alignment: WrapAlignment.center,
//             runSpacing: 32,
//             spacing: context.isDisplayLargeThanTablet ? 64 : 32,
//             children: allLinks.map((link) => _LinkItem(link: link)).toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ===== دراور =====
// class _ProfileDrawer extends StatelessWidget {
//   final List<_ToolbarItem> items;
//
//   const _ProfileDrawer({required this.items});
//
//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: Column(
//         children: [
//           GapConstant.h16,
//           ...items
//               .map(
//                 (e) => ListTile(
//               title: Text(e.text),
//               onTap: () => _onItemClicked(e, context),
//             ),
//           )
//               .toList(),
//           GapConstant.h8,
//           const Divider(thickness: 0.4),
//           GapConstant.h8,
//           _switchTheme(context),
//         ],
//       ),
//     );
//   }
//
//   void _onItemClicked(_ToolbarItem e, BuildContext context) {
//     Scaffold.of(context).closeEndDrawer();
//     e.onTap?.call();
//   }
//
//   Widget _switchTheme(BuildContext context) {
//     return ListTile(
//       title: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text('تغییر تم', style: context.bodyLarge),
//           const DarkModeWidget(),
//         ],
//       ),
//       onTap: () {
//         context.setDarkOrLight();
//       },
//     );
//   }
// }
//
// class _ToolbarItem {
//   final String text;
//   final GestureTapCallback? onTap;
//
//   _ToolbarItem({required this.text, this.onTap});
// }
//
// // ===== سکشن بانک‌ها =====
// class _BankCardsSection extends StatelessWidget {
//   final List<BankCardModel> cards;
//   final bool isGrey;
//
//   const _BankCardsSection({required this.cards, this.isGrey = false});
//
//   @override
//   Widget build(BuildContext context) {
//     if (cards.isEmpty) return const SizedBox.shrink();
//
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//           const ChipWidget(text: 'شماره کارت'),
//           GapConstant.h56,
//           _listCards(context),
//         ],
//       ),
//     );
//   }
//
//   Widget _listCards(BuildContext context) {
//     return Wrap(
//       alignment: WrapAlignment.center,
//       runSpacing: 24,
//       spacing: 24,
//       children: cards.map((card) => _BankCardItem(card: card)).toList(),
//     );
//   }
// }
//
// class _BankCardItem extends StatelessWidget {
//   final BankCardModel card;
//
//   const _BankCardItem({required this.card});
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDarkMode;
//     final cardNumber = card.card_number ?? '';
//     final shabaNumber = card.shaba_number ?? '';
//     final nameFa = card.name_fa ?? '';
//     final fullname = card.fullname ?? '';
//
//     return ConstrainedBox(
//       constraints: const BoxConstraints(maxWidth: 390),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Theme.of(context).colorScheme.onInverseSurface,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
//             width: 0.4,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: isDark
//                   ? Colors.black.withOpacity(0.3)
//                   : Colors.grey.withOpacity(0.5),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//               spreadRadius: 2,
//             ),
//           ],
//         ),
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             if (card.icon_url != null && card.icon_url!.isNotEmpty)
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: Image.network(
//                   card.icon_url!,
//                   width: 42,
//                   height: 42,
//                   errorBuilder: (context, error, stackTrace) {
//                     return Container(
//                       width: 32,
//                       height: 32,
//                       color: Colors.grey.shade300,
//                       child: const Icon(
//                         Icons.credit_card,
//                         size: 20,
//                         color: Colors.grey,
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             if (card.icon_url != null && card.icon_url!.isNotEmpty)
//               GapConstant.h28,
//             if (cardNumber.isNotEmpty)
//               Row(
//                 children: [
//                   IconButton(
//                     onPressed: () => LaunchUtil.copyToClipboard(
//                       context,
//                       cardNumber,
//                       'شماره کارت',
//                     ),
//                     icon: const Icon(Icons.copy, size: 20),
//                     tooltip: 'کپی شماره کارت',
//                     constraints: const BoxConstraints(),
//                     padding: const EdgeInsets.all(4),
//                   ),
//                   GapConstant.w8,
//                   Expanded(
//                     child: Text(
//                       cardNumber,
//                       style: context.titleLarge,
//                       textScaleFactor: context.titleScaleFactor,
//                     ),
//                   ),
//                 ],
//               ),
//             if (cardNumber.isNotEmpty) GapConstant.h16,
//             if (cardNumber.isNotEmpty)
//               Container(color: Colors.grey.shade600, width: 120, height: 2),
//             if (cardNumber.isNotEmpty) GapConstant.h16,
//             if (shabaNumber.isNotEmpty)
//               Row(
//                 children: [
//                   IconButton(
//                     onPressed: () => LaunchUtil.copyToClipboard(
//                       context,
//                       shabaNumber,
//                       'شماره شبا',
//                     ),
//                     icon: const Icon(Icons.copy, size: 20),
//                     tooltip: 'کپی شماره شبا',
//                     constraints: const BoxConstraints(),
//                     padding: const EdgeInsets.all(4),
//                   ),
//                   GapConstant.w8,
//                   Expanded(child: Text(shabaNumber)),
//                 ],
//               ),
//             if (shabaNumber.isNotEmpty) GapConstant.h8,
//             if (nameFa.isNotEmpty || fullname.isNotEmpty)
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   if (nameFa.isNotEmpty)
//                     Text(
//                       nameFa,
//                       style: context.bodyMedium?.copyWith(
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   if (fullname.isNotEmpty)
//                     Text(
//                       fullname,
//                       style: context.bodySmall,
//                       textAlign: TextAlign.end,
//                     ),
//                 ],
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _LinksSection extends StatelessWidget {
//   final String title;
//   final List<ProfileLinkModel> items;
//   final bool isGrey;
//
//   const _LinksSection({
//     required this.title,
//     required this.items,
//     this.isGrey = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     if (items.isEmpty) return const SizedBox.shrink();
//
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//           ChipWidget(text: title),
//           GapConstant.h56,
//           Wrap(
//             alignment: WrapAlignment.center,
//             runSpacing: 32,
//             spacing: context.isDisplayLargeThanTablet ? 64 : 32,
//             children: items.map((link) => _LinkItem(link: link)).toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _LinkItem extends StatelessWidget {
//   final ProfileLinkModel link;
//
//   const _LinkItem({required this.link});
//
//   @override
//   Widget build(BuildContext context) {
//     const double tabletSize = 84;
//     const double phoneSize = 64;
//     const double borderRadius = 16;
//     final isDark = context.isDarkMode;
//
//     final iconUrl = link.icon_url ?? '';
//     final id = link.$id ?? '';
//     final nameFa = link.name_fa ?? '';
//     final linkUrl = link.link_url ?? '';
//
//     return GestureDetector(
//       // onTap: () => LaunchUtil.launchWeb(linkUrl,id),
//       // در _LinkItem
//       onTap: () {
//         if (linkUrl.isNotEmpty && id.isNotEmpty) {
//           // فقط لینک باز میشه و بازدید ثبت میشه - کاربر هیچ چیزی نمی‌بینه
//           LaunchUtil.launchWebWithVisit(context, linkUrl, id);
//         } else if (linkUrl.isNotEmpty) {
//           LaunchUtil.launchWeb(linkUrl, id);
//         }
//       },
//
//       child: Column(
//         children: [
//           if (iconUrl.isNotEmpty)
//             Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(borderRadius),
//                 boxShadow: [
//                   BoxShadow(
//                     color: isDark
//                         ? Colors.black.withOpacity(0.3)
//                         : Colors.grey.withOpacity(0.2),
//                     blurRadius: 8,
//                     offset: const Offset(0, 4),
//                     spreadRadius: 2,
//                   ),
//                 ],
//               ),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(borderRadius),
//                 child: ImageLoader(
//                   iconUrl,
//                   width: context.isDisplayLargeThanTablet
//                       ? tabletSize
//                       : phoneSize,
//                   height: context.isDisplayLargeThanTablet
//                       ? tabletSize
//                       : phoneSize,
//                 ),
//               ),
//             ),
//           if (iconUrl.isNotEmpty) GapConstant.h16,
//           if (nameFa.isNotEmpty)
//             Text(
//               nameFa,
//               style: context.bodyMedium,
//               textAlign: TextAlign.center,
//               textScaleFactor: context.titleScaleFactor,
//             ),
//         ],
//       ),
//     );
//   }
// }
//
// class _CustomLinkItem extends StatelessWidget {
//   final ProfileLinkModel link;
//
//   const _CustomLinkItem({required this.link});
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDarkMode;
//     final nameFa = link.name_fa ?? '';
//     final id = link.$id ?? '';
//     final iconUrl = link.icon_url ?? '';
//     final linkUrl = link.link_url ?? '';
//
//     String displayText = nameFa;
//     if (displayText.length > 100) {
//       displayText = displayText.substring(0, 100);
//     }
//
//     return InkWell(
//       // onTap: () => LaunchUtil.launchWeb(linkUrl,id),
//       // در _CustomLinkItem هم به همین شکل
//       onTap: () {
//         if (linkUrl.isNotEmpty && id.isNotEmpty) {
//           LaunchUtil.launchWebWithVisit(context, linkUrl, id);
//         } else if (linkUrl.isNotEmpty) {
//           LaunchUtil.launchWeb(linkUrl, id);
//         }
//       },
//       borderRadius: BorderRadius.circular(16),
//       child: ConstrainedBox(
//         constraints: const BoxConstraints(maxWidth: 390, minHeight: 100),
//         child: Container(
//           decoration: BoxDecoration(
//             color: Theme.of(context).colorScheme.onInverseSurface,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(
//               color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
//               width: 0.4,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: isDark
//                     ? Colors.black.withOpacity(0.3)
//                     : Colors.grey.withOpacity(0.5),
//                 blurRadius: 8,
//                 offset: const Offset(0, 4),
//                 spreadRadius: 2,
//               ),
//             ],
//           ),
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               if (displayText.isNotEmpty)
//                 Flexible(
//                   child: Text(
//                     displayText,
//                     style: context.titleMedium?.copyWith(
//                       fontWeight: FontWeight.w600,
//                     ),
//                     textScaleFactor: context.titleScaleFactor,
//                     maxLines: 10,
//                     overflow: TextOverflow.visible,
//                     textAlign: TextAlign.end,
//                   ),
//                 ),
//               if (displayText.isNotEmpty) GapConstant.w16,
//               if (iconUrl.isNotEmpty)
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(
//                     iconUrl,
//                     width: 90,
//                     height: 90,
//                     errorBuilder: (context, error, stackTrace) {
//                       return Container(
//                         width: 90,
//                         height: 90,
//                         color: Colors.grey.shade300,
//                         child: const Icon(
//                           Icons.link,
//                           size: 24,
//                           color: Colors.grey,
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _CustomLinksSection extends StatelessWidget {
//   final List<ProfileLinkModel> items;
//   final bool isGrey;
//
//   const _CustomLinksSection({required this.items, this.isGrey = false});
//
//   @override
//   Widget build(BuildContext context) {
//     if (items.isEmpty) return const SizedBox.shrink();
//
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//           const ChipWidget(text: 'لینک‌های سفارشی'),
//           GapConstant.h56,
//           _listCustomLinks(context),
//         ],
//       ),
//     );
//   }
//
//   Widget _listCustomLinks(BuildContext context) {
//     return Wrap(
//       alignment: WrapAlignment.center,
//       runSpacing: 24,
//       spacing: 24,
//       children: items.map((link) => _CustomLinkItem(link: link)).toList(),
//     );
//   }
// }
// class _PageTypeSection extends StatelessWidget {
//   final List<PageType> pageTypes;
//   final bool isGrey;
//   final String profileId;
//
//   const _PageTypeSection({
//     required this.pageTypes,
//     this.isGrey = false,
//     required this.profileId,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     if (pageTypes.isEmpty) return const SizedBox.shrink();
//
//     final List<String> typeNames = pageTypes
//         .map((type) {
//       switch (type) {
//         case PageType.menu:
//           return 'منو';
//         case PageType.portfolio:
//           return 'نمونه کارها';
//         case PageType.empty:
//           return '';
//       }
//     })
//         .where((name) => name.isNotEmpty)
//         .toList();
//
//     if (typeNames.isEmpty) return const SizedBox.shrink();
//
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//           const ChipWidget(text: 'دسته‌بندی محتوا'),
//           GapConstant.h56,
//           Wrap(
//             alignment: WrapAlignment.center,
//             runSpacing: 24,
//             spacing: 24,
//             children: typeNames
//                 .map((name) => _PageTypeItem(
//               name: name,
//               profileId: profileId,
//             ))
//                 .toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//
// class _PageTypeItem extends StatelessWidget {
//   final String name;
//   final String profileId;
//
//   const _PageTypeItem({
//     required this.name,
//     required this.profileId,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDarkMode;
//     final colorScheme = Theme.of(context).colorScheme;
//
//     String getLottieAsset() {
//       if (name == 'منو') {
//         return 'assets/lottie/menu.json';
//       } else if (name == 'نمونه کارها') {
//         return 'assets/lottie/portfolio.json';
//       }
//       return 'assets/lottie/loadng.json';
//     }
//
//     return InkWell(
//       onTap: () {
//         final type = name == 'منو' ? 'menu' : 'portfolio';
//         CategoryBottomSheet.show(
//           context,
//           profileId: profileId,
//           type: type,
//         );
//       },
//       borderRadius: BorderRadius.circular(16),
//       child: ConstrainedBox(
//         constraints: const BoxConstraints(maxWidth: 210, minHeight: 90),
//         child: Container(
//           decoration: BoxDecoration(
//             color: colorScheme.onInverseSurface,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(
//               color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
//               width: 0.4,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: isDark
//                     ? Colors.black.withOpacity(0.3)
//                     : Colors.grey.withOpacity(0.5),
//                 blurRadius: 8,
//                 offset: const Offset(0, 4),
//                 spreadRadius: 2,
//               ),
//             ],
//           ),
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Text(
//                 name,
//                 style: context.titleMedium?.copyWith(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 18,
//                   color: colorScheme.onBackground,
//                 ),
//                 textScaleFactor: context.titleScaleFactor,
//                 textAlign: TextAlign.end,
//               ),
//               _ThemedLottie(
//                 assetPath: getLottieAsset(),
//                 width: 80,
//                 height: 80,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _ThemedLottie extends StatelessWidget {
//   final String assetPath;
//   final double width;
//   final double height;
//
//   const _ThemedLottie({
//     required this.assetPath,
//     this.width = 60,
//     this.height = 60,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return ValueListenableBuilder(
//       valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
//       builder: (context, themeMode, child) {
//         final color = themeMode == AdaptiveThemeMode.dark
//             ? Colors.white
//             : Colors.black;
//
//         return SizedBox(
//           width: width,
//           height: height,
//           child: ColorFiltered(
//             colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
//             child: Lottie.asset(
//               assetPath,
//               fit: BoxFit.contain,
//               repeat: true,
//               animate: true,
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//
// class ContactLayout extends StatelessWidget {
//   final bool isGrey;
//
//   const ContactLayout({super.key, this.isGrey = false});
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//           GapConstant.h48,
//           SizedBox(
//             width: 700,
//             child: const Text(
//               'من برنامه‌نویس این پروژه هستم. اگر شما هم می‌خواهید یک پروفایل اختصاصی داشته باشید، از طریق ایمیل زیر با من در ارتباط باشید',
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 15),
//             ),
//           ),
//           GapConstant.h48,
//           _emailLayout(context),
//         ],
//       ),
//     );
//   }
//
//   Widget _emailLayout(BuildContext context) {
//     const String email = 'tmlinks.ir@gmail.com';
//
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         GapConstant.h20,
//         GestureDetector(
//           onTap: () => LaunchUtil.launchEmail(email),
//           child: const _ThemedLottie(
//             assetPath: 'assets/lottie/Inbox_phone_sync.json',
//             width: 40,
//             height: 40,
//           ),
//         ),
//
//         if (context.isDisplayLargeThanTablet)
//           GapConstant.w8
//         else
//           GapConstant.w4,
//         GestureDetector(
//           onTap: () => LaunchUtil.launchEmail(email),
//           child: Text(
//             email,
//             style: context.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
//             textScaleFactor: context.titleScaleFactor,
//           ),
//         ),
//
//         GapConstant.h20,
//       ],
//     );
//   }
// }
//
// class BottomLayout extends StatelessWidget {
//   const BottomLayout({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDarkMode;
//
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
//       color: Theme.of(context).colorScheme.background,
//       child: Center(
//         child: MarkdownBody(
//           data:
//           'Created with ❤️ by [heydarlouam](https://heydarlouam.ir/) ©TmGroup 2026',
//           onTapLink: (text, href, title) {
//             LaunchUtil.launchWebMe(href);
//           },
//           styleSheet: MarkdownStyleSheet(
//             textAlign: WrapAlignment.center,
//             p: TextStyle(
//               color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
//               fontSize: 14,
//             ),
//             a: TextStyle(
//               color: isDark
//                   ? Colors.lightBlueAccent
//                   : Theme.of(context).primaryColor,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
// // lib/core/presentation/home/bloc/visit_state.dart
// import 'package:equatable/equatable.dart';
//
// abstract class VisitState extends Equatable {
//   const VisitState();
//
//   @override
//   List<Object> get props => [];
// }
//
// class VisitInitial extends VisitState {}
//
// // این Stateها رو دیگه استفاده نمی‌کنیم ولی برای ساختار بلوک لازم هستن
// class VisitLoading extends VisitState {}
//
// class VisitSuccess extends VisitState {}
//
// class VisitError extends VisitState {
//   final String message;
//   const VisitError(this.message);
//   @override
//   List<Object> get props => [message];
// }// lib/core/presentation/home/bloc/visit_event.dart
// import 'package:equatable/equatable.dart';
//
// abstract class VisitEvent extends Equatable {
//   const VisitEvent();
//
//   @override
//   List<Object> get props => [];
// }
//
// class IncreaseVisitEvent extends VisitEvent {
//   final String linkId;
//   final String linkUrl;
//
//   const IncreaseVisitEvent({
//     required this.linkId,
//     required this.linkUrl,
//   });
//
//   @override
//   List<Object> get props => [linkId, linkUrl];
// }// lib/core/presentation/home/bloc/visit_bloc.dart
// import 'package:bloc/bloc.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/repositories/visit_repository.dart';
// import 'package:link_mita/core/presentation/home/bloc/visit_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/visit_state.dart';
// import 'package:link_mita/core/presentation/util/launch_util.dart';
//
//
// @injectable
// class VisitBloc extends Bloc<VisitEvent, VisitState> {
//   final VisitRepository _visitRepository;
//
//   VisitBloc(this._visitRepository) : super(VisitInitial()) {
//     on<IncreaseVisitEvent>((event, emit) async {
//       // فقط یک بار State رو به Loading می‌بریم (اختیاری)
//       // ولی کاربر چیزی نمی‌بینه
//
//       // اول لینک رو باز می‌کنیم
//       await LaunchUtil.launchWeb(event.linkUrl, event.linkId);
//
//       // سپس بازدید رو افزایش می‌دیم (بیصدا در پس‌زمینه)
//       // نتیجه رو نادیده می‌گیریم و هیچ Stateای ارسال نمی‌کنیم
//       await _visitRepository.increaseVisit(event.linkId);
//
//       // هیچ Stateای ارسال نمی‌شه → کاربر هیچ چیزی نمی‌بینه
//     });
//   }
// }// lib/core/presentation/home/bloc/visit_bloc.dart
// import 'package:bloc/bloc.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/repositories/visit_repository.dart';
// import 'package:link_mita/core/presentation/home/bloc/visit_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/visit_state.dart';
// import 'package:link_mita/core/presentation/util/launch_util.dart';
//
//
// @injectable
// class VisitBloc extends Bloc<VisitEvent, VisitState> {
//   final VisitRepository _visitRepository;
//
//   VisitBloc(this._visitRepository) : super(VisitInitial()) {
//     on<IncreaseVisitEvent>((event, emit) async {
//       // فقط یک بار State رو به Loading می‌بریم (اختیاری)
//       // ولی کاربر چیزی نمی‌بینه
//
//       // اول لینک رو باز می‌کنیم
//       await LaunchUtil.launchWeb(event.linkUrl, event.linkId);
//
//       // سپس بازدید رو افزایش می‌دیم (بیصدا در پس‌زمینه)
//       // نتیجه رو نادیده می‌گیریم و هیچ Stateای ارسال نمی‌کنیم
//       await _visitRepository.increaseVisit(event.linkId);
//
//       // هیچ Stateای ارسال نمی‌شه → کاربر هیچ چیزی نمی‌بینه
//     });
//   }
// }// profile_state.dart
// import 'package:equatable/equatable.dart';
// import 'package:link_mita/core/data/models/domain_response_model.dart';
//
// abstract class ProfileState extends Equatable {
//   const ProfileState();
//
//   @override
//   List<Object> get props => [];
// }
//
// class ProfileInitial extends ProfileState {}
//
// class GetProfileLoading extends ProfileState {}
//
// class GetProfileError extends ProfileState {
//   final String message;
//
//   const GetProfileError(this.message);
//
//   @override
//   List<Object> get props => [message];
// }
//
// class GetProfileLoaded extends ProfileState {
//   final DomainResponseModel data;  // ← از DomainResponseModel استفاده کن
//
//   const GetProfileLoaded(this.data);
//
//   @override
//   List<Object> get props => [data];
// }
// import 'package:equatable/equatable.dart';
//
// abstract class ProfileEvent extends Equatable {
//   const ProfileEvent();
//
//   @override
//   List<Object> get props => [];
// }
//
// class GetProfileEvent extends ProfileEvent {
//   final String? domain;  // برای حالت domain
//   final String? path;    // برای حالت path
//
//   const GetProfileEvent({
//     this.domain,
//     this.path,
//   });
//
//   @override
//   List<Object> get props => [domain ?? '', path ?? ''];
// }import 'package:bloc/bloc.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/repositories/domain_repository.dart';
//
// import 'profile_event.dart';
// import 'profile_state.dart';
//
// @injectable
// class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
//   final DomainRepository _domainRepository;
//
//   ProfileBloc(this._domainRepository) : super(ProfileInitial()) {
//     on<GetProfileEvent>((event, emit) async {
//       emit(GetProfileLoading());
//
//       final hasPath =
//           event.path != null &&
//               event.path!.trim().isNotEmpty;
//
//       final result = hasPath
//           ? await _domainRepository.sendPathRequest(
//         event.path!.trim(),
//       )
//           : await _domainRepository.sendDomainRequest(
//         event.domain!.trim(),
//       );
//
//       result.fold(
//             (failure) => emit(GetProfileError(failure.message)),
//             (data) => emit(GetProfileLoaded(data)),
//       );
//     });
//   }
// }// lib/core/presentation/home/bloc/category_state.dart
//
//
// import 'package:equatable/equatable.dart';
// import 'package:link_mita/core/data/models/category_model.dart';
//
// enum CategoryStatus {
//   initial,
//   loadingCategories,
//   loadingFirstPage,
//   loadingMore,
//   loaded,
//   error,
// }
//
// class CategoryState extends Equatable {
//   final CategoryStatus status;
//   final List<CategoryModel> menuCategories;
//   final List<CategoryModel> portfolioCategories;
//   final List<CategoryItemModel> categoryItems;
//   final String? selectedCategoryId;
//   final String? selectedCategoryName;
//   final String? selectedType;
//   final int offset;
//   final bool hasMore;
//   final String? errorMessage;
//
//   const CategoryState({
//     this.status = CategoryStatus.initial,
//     this.menuCategories = const [],
//     this.portfolioCategories = const [],
//     this.categoryItems = const [],
//     this.selectedCategoryId,
//     this.selectedCategoryName,
//     this.selectedType,
//     this.offset = 0,
//     this.hasMore = true,
//     this.errorMessage,
//   });
//
//   CategoryState copyWith({
//     CategoryStatus? status,
//     List<CategoryModel>? menuCategories,
//     List<CategoryModel>? portfolioCategories,
//     List<CategoryItemModel>? categoryItems,
//     String? selectedCategoryId,
//     String? selectedCategoryName,
//     String? selectedType,
//     int? offset,
//     bool? hasMore,
//     String? errorMessage,
//   }) {
//     return CategoryState(
//       status: status ?? this.status,
//       menuCategories: menuCategories ?? this.menuCategories,
//       portfolioCategories: portfolioCategories ?? this.portfolioCategories,
//       categoryItems: categoryItems ?? this.categoryItems,
//       selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
//       selectedCategoryName: selectedCategoryName ?? this.selectedCategoryName,
//       selectedType: selectedType ?? this.selectedType,
//       offset: offset ?? this.offset,
//       hasMore: hasMore ?? this.hasMore,
//       errorMessage: errorMessage ?? this.errorMessage,
//     );
//   }
//
//   @override
//   List<Object?> get props => [
//     status,
//     menuCategories,
//     portfolioCategories,
//     categoryItems,
//     selectedCategoryId,
//     selectedCategoryName,
//     selectedType,
//     offset,
//     hasMore,
//     errorMessage,
//   ];
// }// lib/core/presentation/home/bloc/category_event.dart
//
//
// import 'package:equatable/equatable.dart';
//
// abstract class CategoryEvent extends Equatable {
//   const CategoryEvent();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class LoadCategoriesEvent extends CategoryEvent {
//   final String profileId;
//
//   const LoadCategoriesEvent(this.profileId);
//
//   @override
//   List<Object?> get props => [profileId];
// }
//
// class SelectCategoryEvent extends CategoryEvent {
//   final String categoryId;
//   final String type;
//
//   const SelectCategoryEvent({
//     required this.categoryId,
//     required this.type,
//   });
//
//   @override
//   List<Object?> get props => [categoryId, type];
// }
//
// class LoadMoreItemsEvent extends CategoryEvent {}
//
// class ChangeCategoryEvent extends CategoryEvent {
//   final String categoryId;
//
//   const ChangeCategoryEvent(this.categoryId);
//
//   @override
//   List<Object?> get props => [categoryId];
// }
//
// class RefreshCategoriesEvent extends CategoryEvent {}// lib/core/presentation/home/bloc/category_bloc.dart
// import 'dart:async';
// import 'package:bloc/bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'package:injectable/injectable.dart';
//
// import 'package:link_mita/core/data/models/category_model.dart';
// import 'package:link_mita/core/data/repositories/category_repository.dart';
// import 'package:link_mita/core/presentation/home/bloc/category_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/category_state.dart';
//
// @injectable
// class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
//   final CategoryRepository _repository;
//
//   CategoryBloc(this._repository) : super(const CategoryState()) {
//     on<LoadCategoriesEvent>(_onLoadCategories);
//     on<SelectCategoryEvent>(_onSelectCategory);
//     on<LoadMoreItemsEvent>(_onLoadMore);
//     on<ChangeCategoryEvent>(_onChangeCategory);
//     on<RefreshCategoriesEvent>(_onRefresh);
//   }
//
//   Future<void> _onLoadCategories(
//       LoadCategoriesEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (event.profileId.isEmpty) {
//       emit(state.copyWith(status: CategoryStatus.error, errorMessage: 'شناسه پروفایل نامعتبر است'));
//       return;
//     }
//
//     emit(state.copyWith(status: CategoryStatus.loadingCategories));
//
//     final result = await _repository.getCategories(event.profileId);
//
//     result.fold(
//           (failure) => emit(state.copyWith(
//         status: CategoryStatus.error,
//         errorMessage: failure.message,
//       )),
//           (categories) {
//         final menuCategories = categories.where((c) => c.type == 'menu').toList();
//         final portfolioCategories = categories.where((c) => c.type == 'portfolio').toList();
//
//         emit(state.copyWith(
//           status: CategoryStatus.loaded,
//           menuCategories: menuCategories,
//           portfolioCategories: portfolioCategories,
//           errorMessage: null,
//         ));
//       },
//     );
//   }
//
//   Future<void> _onSelectCategory(
//       SelectCategoryEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     emit(state.copyWith(
//       status: CategoryStatus.loadingFirstPage,
//       selectedCategoryId: event.categoryId,
//       selectedType: event.type,
//       categoryItems: [],
//       offset: 0,
//       hasMore: true,
//       errorMessage: null,
//     ));
//
//     await _fetchItems(event.categoryId, emit, reset: true);
//   }
//
//   Future<void> _onLoadMore(
//       LoadMoreItemsEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (state.status == CategoryStatus.loadingMore) return;
//     if (!state.hasMore) return;
//     if (state.status == CategoryStatus.loadingFirstPage) return;
//     if (state.selectedCategoryId == null) return;
//     if (state.categoryItems.isEmpty) return;
//
//     emit(state.copyWith(status: CategoryStatus.loadingMore));
//
//     await _fetchItems(state.selectedCategoryId!, emit);
//   }
//
//   Future<void> _onChangeCategory(
//       ChangeCategoryEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (state.selectedType == null) return;
//
//     add(SelectCategoryEvent(
//       categoryId: event.categoryId,
//       type: state.selectedType!,
//     ));
//   }
//
//   Future<void> _onRefresh(
//       RefreshCategoriesEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (state.selectedCategoryId != null && state.selectedType != null) {
//       add(SelectCategoryEvent(
//         categoryId: state.selectedCategoryId!,
//         type: state.selectedType!,
//       ));
//     }
//   }
//
//   Future<void> _fetchItems(
//       String categoryId,
//       Emitter<CategoryState> emit, {
//         bool reset = false,
//       }) async {
//     final result = await _repository.getCategoryItems(
//       categoryId,
//       offset: reset ? 0 : state.offset,
//       limit: 10,
//     );
//
//     result.fold(
//           (failure) => emit(state.copyWith(
//         status: CategoryStatus.error,
//         errorMessage: failure.message,
//       )),
//           (items) {
//         final updatedItems = reset
//             ? items
//             : [...state.categoryItems, ...items];
//
//         // پیدا کردن نام دسته‌بندی
//         final allCategories = [...state.menuCategories, ...state.portfolioCategories];
//         final selected = allCategories.where((cat) => cat.$id == categoryId);
//         final selectedName = selected.isNotEmpty
//             ? selected.first.name_fa ?? 'دسته‌بندی'
//             : 'دسته‌بندی';
//
//         emit(state.copyWith(
//           status: CategoryStatus.loaded,
//           categoryItems: updatedItems,
//           offset: updatedItems.length,
//           hasMore: items.length == 10,
//           selectedCategoryName: selectedName,
//           errorMessage: null,
//         ));
//       },
//     );
//   }
// }import 'package:flutter/material.dart';
// import 'package:responsive_framework/responsive_framework.dart';
//
// extension XResponsiveBuildContext on BuildContext {
//   bool get isDisplayLargeThanTablet =>
//       ResponsiveBreakpoints.of(this).largerThan(TABLET);
// }
//
// extension XResponsiveFontSize on BuildContext {
//   double get titleScaleFactor => isDisplayLargeThanTablet ? 1 : 0.8;
// }
//
// extension XMediaQuery on BuildContext {
//   double get screenWidth => MediaQuery.of(this).size.width;
// }import 'package:flutter/material.dart';
// import 'package:responsive_framework/responsive_framework.dart';
//
// extension XResponsiveBuildContext on BuildContext {
//   bool get isDisplayLargeThanTablet =>
//       ResponsiveBreakpoints.of(this).largerThan(TABLET);
// }
//
// extension XResponsiveFontSize on BuildContext {
//   double get titleScaleFactor => isDisplayLargeThanTablet ? 1 : 0.8;
// }
//
// extension XMediaQuery on BuildContext {
//   double get screenWidth => MediaQuery.of(this).size.width;
// }import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:flutter/material.dart';
//
// extension XTextTheme on BuildContext {
//   TextTheme get textTheme => Theme.of(this).textTheme;
//
//   TextStyle? get displayLarge => textTheme.displayLarge;
//   TextStyle? get displayMedium => textTheme.displayMedium;
//   TextStyle? get displaySmall => textTheme.displaySmall;
//   TextStyle? get headlineLarge => textTheme.headlineLarge;
//   TextStyle? get headlineMedium => textTheme.headlineMedium;
//   TextStyle? get headlineSmall => textTheme.headlineSmall;
//   TextStyle? get titleLarge => textTheme.titleLarge;
//   TextStyle? get titleMedium => textTheme.titleMedium;
//   TextStyle? get titleSmall => textTheme.titleSmall;
//   TextStyle? get bodyLarge => textTheme.bodyLarge;
//   TextStyle? get bodyMedium => textTheme.bodyMedium;
//   TextStyle? get bodySmall => textTheme.bodySmall;
//   TextStyle? get labelLarge => textTheme.labelLarge;
//   TextStyle? get labelMedium => textTheme.labelMedium;
//   TextStyle? get labelSmall => textTheme.labelSmall;
// }
//
// extension XAdaptiveTheme on BuildContext {
//   bool get isDarkMode => AdaptiveTheme.of(this).mode == AdaptiveThemeMode.dark;
//
//   void setDarkOrLight() {
//     if (!isDarkMode) {
//       AdaptiveTheme.of(this).setDark();
//     } else {
//       AdaptiveTheme.of(this).setLight();
//     }
//   }
// }
//
// extension XColorTheme on BuildContext {
//   ColorScheme get colorScheme => Theme.of(this).colorScheme;
//
//   Color get textColor => isDarkMode ? Colors.white : Colors.grey.shade600;
//   Color get shadowColor =>
//       isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200;
//   Color get borderColor =>
//       isDarkMode ? Colors.grey.shade600 : Colors.grey.shade400;
// }
//
// extension XBoxDecoration on BuildContext {
//   BoxDecoration get radiusBorderDecoration => BoxDecoration(
//     borderRadius: BorderRadius.circular(12),
//     color: colorScheme.background,
//     border: Border.all(
//       color: borderColor,
//       width: .4,
//     ),
//   );
// }class SizeConstant {
//   static const p2 = 2.0;
//   static const p4 = 4.0;
//   static const p8 = 8.0;
//   static const p12 = 12.0;
//   static const p16 = 16.0;
//   static const p20 = 20.0;
//   static const p24 = 24.0;
//   static const p28 = 28.0;
//   static const p32 = 32.0;
//   static const p36 = 36.0;
//   static const p40 = 40.0;
//   static const p48 = 48.0;
//   static const p56 = 56.0;
//   static const p64 = 64.0;
//   static const p72 = 72.0;
//   static const p80 = 80.0;
//   static const p96 = 96.0;
// }
//
// class MaxSizeConstant {
//   static const double maxWidth = 1100;
// }import 'package:flutter/material.dart';
// import 'size_constant.dart';
//
// class GapConstant {
//   static const w2 = SizedBox(width: SizeConstant.p2);
//   static const w4 = SizedBox(width: SizeConstant.p4);
//   static const w8 = SizedBox(width: SizeConstant.p8);
//   static const w12 = SizedBox(width: SizeConstant.p12);
//   static const w16 = SizedBox(width: SizeConstant.p16);
//   static const w20 = SizedBox(width: SizeConstant.p20);
//   static const w24 = SizedBox(width: SizeConstant.p24);
//   static const w28 = SizedBox(width: SizeConstant.p28);
//   static const w32 = SizedBox(width: SizeConstant.p32);
//   static const w36 = SizedBox(width: SizeConstant.p36);
//   static const w40 = SizedBox(width: SizeConstant.p40);
//   static const w48 = SizedBox(width: SizeConstant.p48);
//   static const w56 = SizedBox(width: SizeConstant.p56);
//   static const w64 = SizedBox(width: SizeConstant.p64);
//   static const w72 = SizedBox(width: SizeConstant.p72);
//   static const w80 = SizedBox(width: SizeConstant.p80);
//
//   static const h2 = SizedBox(height: SizeConstant.p2);
//   static const h4 = SizedBox(height: SizeConstant.p4);
//   static const h8 = SizedBox(height: SizeConstant.p8);
//   static const h12 = SizedBox(height: SizeConstant.p12);
//   static const h16 = SizedBox(height: SizeConstant.p16);
//   static const h20 = SizedBox(height: SizeConstant.p20);
//   static const h24 = SizedBox(height: SizeConstant.p24);
//   static const h28 = SizedBox(height: SizeConstant.p28);
//   static const h32 = SizedBox(height: SizeConstant.p32);
//   static const h36 = SizedBox(height: SizeConstant.p36);
//   static const h40 = SizedBox(height: SizeConstant.p40);
//   static const h48 = SizedBox(height: SizeConstant.p48);
//   static const h56 = SizedBox(height: SizeConstant.p56);
//   static const h64 = SizedBox(height: SizeConstant.p64);
//   static const h72 = SizedBox(height: SizeConstant.p72);
//   static const h80 = SizedBox(height: SizeConstant.p80);
//   static const h96 = SizedBox(height: SizeConstant.p96);
// }import 'package:get_it/get_it.dart';
// import 'package:injectable/injectable.dart';
//
// import 'injection.config.dart';
//
// final getIt = GetIt.instance;
//
// @InjectableInit(
//   initializerName: 'init',
//   preferRelativeImports: true,
//   asExtension: true,
// )
// void configureDependencies() => getIt.init();// GENERATED CODE - DO NOT MODIFY BY HAND
//
// // **************************************************************************
// // InjectableConfigGenerator
// // **************************************************************************
//
// // ignore_for_file: type=lint
// // coverage:ignore-file
//
// // ignore_for_file: no_leading_underscores_for_library_prefixes
// import 'package:get_it/get_it.dart' as _i174;
// import 'package:injectable/injectable.dart' as _i526;
//
// import '../data/datasource/category_remote_datasource.dart' as _i1005;
// import '../data/datasource/domain_remote_datasource.dart' as _i701;
// import '../data/datasource/services/appwrite_service.dart' as _i193;
// import '../data/datasource/visit_remote_datasource.dart' as _i55;
// import '../data/network/api_client.dart' as _i1013;
// import '../data/repositories/category_repository.dart' as _i136;
// import '../data/repositories/domain_repository.dart' as _i167;
// import '../data/repositories/visit_repository.dart' as _i435;
// import '../presentation/home/bloc/category_bloc.dart' as _i838;
// import '../presentation/home/bloc/profile_bloc.dart' as _i631;
// import '../presentation/home/bloc/visit_bloc.dart' as _i262;
// import 'core_injection.dart' as _i331;
//
// extension GetItInjectableX on _i174.GetIt {
// // initializes the registration of main-scope dependencies inside of GetIt
//   _i174.GetIt init({
//     String? environment,
//     _i526.EnvironmentFilter? environmentFilter,
//   }) {
//     final gh = _i526.GetItHelper(
//       this,
//       environment,
//       environmentFilter,
//     );
//     final coreInjectionModule = _$CoreInjectionModule();
//     gh.lazySingleton<_i1013.ApiClient>(() => coreInjectionModule.apiClient);
//     gh.lazySingleton<_i193.AppwriteService>(() => _i193.AppwriteService());
//     gh.lazySingleton<_i1005.CategoryRemoteDataSource>(
//             () => _i1005.CategoryRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
//     gh.lazySingleton<_i55.VisitRemoteDataSource>(
//             () => _i55.VisitRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
//     gh.lazySingleton<_i701.DomainRemoteDataSource>(
//             () => _i701.DomainRemoteDataSourceImpl(gh<_i1013.ApiClient>()));
//     gh.lazySingleton<_i136.CategoryRepository>(() =>
//         _i136.CategoryRepositoryImpl(gh<_i1005.CategoryRemoteDataSource>()));
//     gh.lazySingleton<_i167.DomainRepository>(
//             () => _i167.DomainRepositoryImpl(gh<_i701.DomainRemoteDataSource>()));
//     gh.factory<_i631.ProfileBloc>(
//             () => _i631.ProfileBloc(gh<_i167.DomainRepository>()));
//     gh.factory<_i838.CategoryBloc>(
//             () => _i838.CategoryBloc(gh<_i136.CategoryRepository>()));
//     gh.lazySingleton<_i435.VisitRepository>(
//             () => _i435.VisitRepositoryImpl(gh<_i55.VisitRemoteDataSource>()));
//     gh.factory<_i262.VisitBloc>(
//             () => _i262.VisitBloc(gh<_i435.VisitRepository>()));
//     return this;
//   }
// }
//
// class _$CoreInjectionModule extends _i331.CoreInjectionModule {}
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/network/api_client.dart';
//
//
//
// @module
// abstract class CoreInjectionModule {
//   @lazySingleton
//   ApiClient get apiClient => ApiClient();
// }
//
//
// import 'package:dartz/dartz.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import '../error/exceptions.dart';
//
// class RepositoryUtil {
//   static Future<Either<Failure, T>> catchOrThrow<T>({
//     required Future<T> Function() body,
//     Future Function(Object e)? error,
//   }) async {
//     try {
//       return Right(await body());
//     } on BaseException catch (e) {
//       if (error != null) await error(e);
//       return Left(Failure(message: e.message ?? 'Something went wrong!'));
//     } catch (e) {
//       if (error != null) await error(e);
//       return const Left(Failure(message: 'Something went wrong!'));
//     }
//   }
// }import 'package:dartz/dartz.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import '../error/exceptions.dart';
//
// class RepositoryUtil {
//   static Future<Either<Failure, T>> catchOrThrow<T>({
//     required Future<T> Function() body,
//     Future Function(Object e)? error,
//   }) async {
//     try {
//       return Right(await body());
//     } on BaseException catch (e) {
//       if (error != null) await error(e);
//       return Left(Failure(message: e.message ?? 'Something went wrong!'));
//     } catch (e) {
//       if (error != null) await error(e);
//       return const Left(Failure(message: 'Something went wrong!'));
//     }
//   }
// }import 'package:flutter/foundation.dart';
// import 'package:link_mita/core/data/network/api_client.dart';
//
// class IsolateParser<T> {
//   final Map<String, dynamic> json;
//
//   ResponseConverter<T> converter;
//
//   IsolateParser(this.json, this.converter);
//
//   Future<T> parseInBackground() async {
//     return compute((message) => _parseListOfJson(message), json);
//   }
//
//   T _parseListOfJson(Map<String, dynamic> json) {
//     return converter(json);
//   }
// }import 'package:dio/dio.dart';
// import '../error/exceptions.dart';
//
// class DataSourceUtil {
//   static Future<T> dioCatchOrThrow<T>(Future<T> Function() body) async {
//     try {
//       return await body();
//     } on DioException catch (e) {
//       throw RemoteException(message: e.response?.statusMessage);
//     } catch (e) {
//       throw RemoteException(message: 'Something went wrong!');
//     }
//   }
// }// lib/core/data/repositories/visit_repository.dart
// import 'package:dartz/dartz.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/visit_remote_datasource.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import 'package:link_mita/core/data/util/repository_util.dart';
//
// abstract class VisitRepository {
//   Future<Either<Failure, void>> increaseVisit(String linkId);
// }
//
// @LazySingleton(as: VisitRepository)
// class VisitRepositoryImpl implements VisitRepository {
//   final VisitRemoteDataSource remoteDataSource;
//
//   const VisitRepositoryImpl(this.remoteDataSource);
//
//   @override
//   Future<Either<Failure, void>> increaseVisit(String linkId) async {
//     return RepositoryUtil.catchOrThrow(
//       body: () => remoteDataSource.increaseVisit(linkId),
//     );
//   }
// }import 'package:dartz/dartz.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/domain_remote_datasource.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import 'package:link_mita/core/data/models/domain_response_model.dart';
// import 'package:link_mita/core/data/util/repository_util.dart';
//
// abstract class DomainRepository {
//   Future<Either<Failure, DomainResponseModel>> sendDomainRequest(String domain);
//   Future<Either<Failure, DomainResponseModel>> sendPathRequest(String path);
// }
//
// @LazySingleton(as: DomainRepository)  // ← این annotation مهم است
// class DomainRepositoryImpl implements DomainRepository {
//   final DomainRemoteDataSource remoteDataSource;
//
//   const DomainRepositoryImpl(this.remoteDataSource);
//
//   @override
//   Future<Either<Failure, DomainResponseModel>> sendDomainRequest(String domain) async {
//     return RepositoryUtil.catchOrThrow(
//       body: () => remoteDataSource.sendDomainRequest(domain),
//     );
//   }
//
//   @override
//   Future<Either<Failure, DomainResponseModel>> sendPathRequest(String path) async {
//     return RepositoryUtil.catchOrThrow(
//       body: () => remoteDataSource.sendPathRequest(path),
//     );
//   }
// }// lib/core/data/repositories/category_repository.dart
// import 'package:dartz/dartz.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/category_remote_datasource.dart';
// import 'package:link_mita/core/data/error/failures.dart';
//
// import 'package:link_mita/core/data/models/category_model.dart';
// import 'package:link_mita/core/data/util/repository_util.dart';
//
// abstract class CategoryRepository {
//   Future<Either<Failure, List<CategoryModel>>> getCategories(String profileId);
//   Future<Either<Failure, List<CategoryItemModel>>> getCategoryItems(
//       String categoryId, {
//         int offset,
//         int limit,
//       });
// }
//
// @LazySingleton(as: CategoryRepository)
// class CategoryRepositoryImpl implements CategoryRepository {
//   final CategoryRemoteDataSource _remoteDataSource;
//
//   const CategoryRepositoryImpl(this._remoteDataSource);
//
//   @override
//   Future<Either<Failure, List<CategoryModel>>> getCategories(
//       String profileId) async {
//     return RepositoryUtil.catchOrThrow(
//       body: () => _remoteDataSource.getCategories(profileId),
//     );
//   }
//
//   @override
//   Future<Either<Failure, List<CategoryItemModel>>> getCategoryItems(
//       String categoryId, {
//         int offset = 0,
//         int limit = 10,
//       }) async {
//     return RepositoryUtil.catchOrThrow(
//       body: () => _remoteDataSource.getCategoryItems(
//         categoryId,
//         offset: offset,
//         limit: limit,
//       ),
//     );
//   }
// }// lib/core/data/network/api_constant.dart
// class ApiConstant {
//   static const String data = 'data.json';
//
//   // API جدید
//   static const String baseUrl = 'https://p.tmapp.ir/';
//   static const String executions = 'executions';
// }import 'package:dio/dio.dart';
// import 'package:dio_http_formatter/dio_http_formatter.dart';
// import 'package:flutter/foundation.dart';
// import 'package:link_mita/core/data/util/data_source_util.dart';
// import 'package:link_mita/core/data/util/isolate_parser.dart';
//
// typedef ResponseConverter<T> = T Function(dynamic response);
//
// class ApiClient {
//
//   late Dio _tmDio; // Dio جدید برای TM API
//
//   ApiClient() {
//
//     _tmDio = _createTMDio(); // Dio مخصوص TM
//   }
//
//
//
//
//
//
//   Dio _createTMDio() {
//     const baseUrl = 'https://api.p.tmapp.ir/executions';
//
//     final dio = Dio()
//       ..options = BaseOptions(
//         baseUrl: baseUrl,
//         headers: {
//
//           'Content-Type': 'application/json',
//           'X-Appwrite-Project': '6a33c3ab002a69762b8d',
//           'X-Appwrite-Key': 'standard_53bd34ab07a4b84de782759cf6a226866b0bbc4a8ae5f82f001a485c034a75e29ffdcab39c98b2f72e5f09cded878d8967fee2e4be1737748fe0ae577dcda11724fdcdf15f8318b3af3479cd9f1a4fe90513af4f83c10e529564fc755e97e4c038bc97c20e4527cf833e55d7c0136cc00cf9109f1fa27d46b6257a7f6a4a0a06',
//         },
//       )
//       ..interceptors.addAll([
//         if (kDebugMode) HttpFormatter(),
//       ]);
//
//     return dio;
//   }
//
//   Future<T> postTM<T>(
//       String url, {
//         required Map<String, dynamic> data,
//         required ResponseConverter<T> converter,
//         bool newIsolate = true,
//       }) async {
//     return DataSourceUtil.dioCatchOrThrow(() async {
//       Response response = await _tmDio.post(
//         url,
//         data: data,
//       );
//
//       final useIsolate = !kIsWeb && newIsolate;
//
//       if (!useIsolate) {
//         return converter(response.data);
//       }
//
//       final isolateParse = IsolateParser<T>(
//         response.data as Map<String, dynamic>,
//         converter,
//       );
//       return await isolateParse.parseInBackground();
//     });
//   }
//
//
//
//
// }// GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'profile_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// ProfileModel _$ProfileModelFromJson(Map<String, dynamic> json) => ProfileModel(
//   fullname: json['fullname'] as String?,
//   brand_name: json['brand_name'] as String?,
//   bio: json['bio'] as String?,
//   phone: json['phone'] as String?,
//   logo_url: json['logo_url'] as String?,
//   path_url: json['path_url'] as String?,
//   domain_url: json['domain_url'] as String?,
//   $id: json[r'$id'] as String?,
//   $createdAt: json[r'$createdAt'] as String?,
//   $updatedAt: json[r'$updatedAt'] as String?,
//   page_type: ProfileModel._pageTypeFromJson(json['page_type']),
//   expire_date: json['expire_date'] as String?,
//   change_logo_color: json['change_logo_color'] as bool?,
//   save_contact: json['save_contact'] as bool?,
//   view_phone_number: json['view_phone_number'] as bool?,
//   bank_cards: (json['bank_cards'] as List<dynamic>?)
//       ?.map((e) => BankCardModel.fromJson(e as Map<String, dynamic>))
//       .toList(),
//   custom: (json['custom'] as List<dynamic>?)
//       ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//       .toList(),
//   address: (json['address'] as List<dynamic>?)
//       ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//       .toList(),
//   links: json['links'] == null
//       ? null
//       : ProfileLinksModel.fromJson(json['links'] as Map<String, dynamic>),
// );
//
// Map<String, dynamic> _$ProfileModelToJson(ProfileModel instance) =>
//     <String, dynamic>{
//       'fullname': instance.fullname,
//       'brand_name': instance.brand_name,
//       'bio': instance.bio,
//       'phone': instance.phone,
//       'logo_url': instance.logo_url,
//       'path_url': instance.path_url,
//       'domain_url': instance.domain_url,
//       r'$id': instance.$id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//       'page_type': ProfileModel._pageTypeToJson(instance.page_type),
//       'expire_date': instance.expire_date,
//       'change_logo_color': instance.change_logo_color,
//       'save_contact': instance.save_contact,
//       'view_phone_number': instance.view_phone_number,
//       'bank_cards': instance.bank_cards,
//       'custom': instance.custom,
//       'address': instance.address,
//       'links': instance.links,
//     };
//
// ProfileLinksModel _$ProfileLinksModelFromJson(Map<String, dynamic> json) =>
//     ProfileLinksModel(
//       social: (json['social'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       audio: (json['audio'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       video: (json['video'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       messenger: (json['messenger'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$ProfileLinksModelToJson(ProfileLinksModel instance) =>
//     <String, dynamic>{
//       'social': instance.social,
//       'audio': instance.audio,
//       'video': instance.video,
//       'messenger': instance.messenger,
//     };
//
// ProfileResponseModel _$ProfileResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     ProfileResponseModel(
//       success: json['success'] as bool,
//       message: json['message'] as String,
//       searchMethod: json['searchMethod'] as String,
//       profile: ProfileModel.fromJson(json['profile'] as Map<String, dynamic>),
//     );
//
// Map<String, dynamic> _$ProfileResponseModelToJson(
//     ProfileResponseModel instance) =>
//     <String, dynamic>{
//       'success': instance.success,
//       'message': instance.message,
//       'searchMethod': instance.searchMethod,
//       'profile': instance.profile,
//     };
//
// BankCardModel _$BankCardModelFromJson(Map<String, dynamic> json) =>
//     BankCardModel(
//       profile_id: json['profile_id'] as String?,
//       card_number: json['card_number'] as String?,
//       shaba_number: json['shaba_number'] as String?,
//       icon_url: json['icon_url'] as String?,
//       name_fa: json['name_fa'] as String?,
//       fullname: json['fullname'] as String?,
//       $id: json[r'$id'] as String?,
//       $createdAt: json[r'$createdAt'] as String?,
//       $updatedAt: json[r'$updatedAt'] as String?,
//     );
//
// Map<String, dynamic> _$BankCardModelToJson(BankCardModel instance) =>
//     <String, dynamic>{
//       'profile_id': instance.profile_id,
//       'card_number': instance.card_number,
//       'shaba_number': instance.shaba_number,
//       'icon_url': instance.icon_url,
//       'name_fa': instance.name_fa,
//       'fullname': instance.fullname,
//       r'$id': instance.$id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//     };
//
// ProfileLinkModel _$ProfileLinkModelFromJson(Map<String, dynamic> json) =>
//     ProfileLinkModel(
//       profile_id: json['profile_id'] as String?,
//       icon_url: json['icon_url'] as String?,
//       name_fa: json['name_fa'] as String?,
//       link_url: json['link_url'] as String?,
//       type: json['type'] as String?,
//       visit: (json['visit'] as num?)?.toInt(),
//       $id: json[r'$id'] as String?,
//       $createdAt: json[r'$createdAt'] as String?,
//       $updatedAt: json[r'$updatedAt'] as String?,
//     );
//
// Map<String, dynamic> _$ProfileLinkModelToJson(ProfileLinkModel instance) =>
//     <String, dynamic>{
//       'profile_id': instance.profile_id,
//       'icon_url': instance.icon_url,
//       'name_fa': instance.name_fa,
//       'link_url': instance.link_url,
//       'type': instance.type,
//       'visit': instance.visit,
//       r'$id': instance.$id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'profile_response_model.g.dart';
//
// // ✅ Enum برای page_type
// enum PageType {
//   @JsonValue('menu')
//   menu,
//   @JsonValue('portfolio')
//   portfolio,
//   @JsonValue('Empty')
//   empty,
// }
//
// @JsonSerializable()
// class ProfileModel {
//   final String? fullname;
//   final String? brand_name;
//   final String? bio;
//   final String? phone;
//   final String? logo_url;
//   final String? path_url;
//   final String? domain_url;
//   final String? $id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   // ✅ فیلدهای جدید از دیتابیس
//   @JsonKey(fromJson: _pageTypeFromJson, toJson: _pageTypeToJson)
//   final List<PageType>? page_type;
//
//   final String? expire_date;
//   final bool? change_logo_color;
//   final bool? save_contact;
//   final bool? view_phone_number;
//
//   final List<BankCardModel>? bank_cards;
//   final List<ProfileLinkModel>? custom;
//   final List<ProfileLinkModel>? address;
//   final ProfileLinksModel? links;
//
//   ProfileModel({
//     this.fullname,
//     this.brand_name,
//     this.bio,
//     this.phone,
//     this.logo_url,
//     this.path_url,
//     this.domain_url,
//     this.$id,
//     this.$createdAt,
//     this.$updatedAt,
//     this.page_type,
//     this.expire_date,
//     this.change_logo_color,
//     this.save_contact,
//     this.view_phone_number,
//     this.bank_cards,
//     this.custom,
//     this.address,
//     this.links,
//   });
//
//   factory ProfileModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileModelToJson(this);
//
//   // ✅ Converters برای page_type
//   static List<PageType>? _pageTypeFromJson(dynamic value) {
//     if (value == null) return null;
//     if (value is String) {
//       // اگه رشته بود (مثل "portfolio, menu")
//       final types = value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);
//       return types.map((s) {
//         switch(s) {
//           case 'menu': return PageType.menu;
//           case 'portfolio': return PageType.portfolio;
//           case 'Empty': return PageType.empty;
//           default: return PageType.empty;
//         }
//       }).toList();
//     } else if (value is List) {
//       // اگه لیست بود
//       return value.map((e) {
//         if (e is String) {
//           switch(e) {
//             case 'menu': return PageType.menu;
//             case 'portfolio': return PageType.portfolio;
//             case 'Empty': return PageType.empty;
//             default: return PageType.empty;
//           }
//         }
//         return PageType.empty;
//       }).toList();
//     }
//     return null;
//   }
//
//   static dynamic _pageTypeToJson(List<PageType>? value) {
//     if (value == null) return null;
//     return value.map((e) => e.toString().split('.').last).toList();
//   }
// }
//
// @JsonSerializable()
// class ProfileLinksModel {
//   final List<ProfileLinkModel>? social;
//   final List<ProfileLinkModel>? audio;
//   final List<ProfileLinkModel>? video;
//   final List<ProfileLinkModel>? messenger;
//
//   ProfileLinksModel({
//     this.social,
//     this.audio,
//     this.video,
//     this.messenger,
//   });
//
//   factory ProfileLinksModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileLinksModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileLinksModelToJson(this);
// }
//
// @JsonSerializable()
// class ProfileResponseModel {
//   final bool success;
//   final String message;
//   final String searchMethod;
//   final ProfileModel profile;
//
//   ProfileResponseModel({
//     required this.success,
//     required this.message,
//     required this.searchMethod,
//     required this.profile,
//   });
//
//   factory ProfileResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileResponseModelToJson(this);
// }
//
// @JsonSerializable()
// class BankCardModel {
//   final String? profile_id;
//   final String? card_number;
//   final String? shaba_number;
//   final String? icon_url;
//   final String? name_fa;
//   final String? fullname;
//   final String? $id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   BankCardModel({
//     this.profile_id,
//     this.card_number,
//     this.shaba_number,
//     this.icon_url,
//     this.name_fa,
//     this.fullname,
//     this.$id,
//     this.$createdAt,
//     this.$updatedAt,
//   });
//
//   factory BankCardModel.fromJson(Map<String, dynamic> json) =>
//       _$BankCardModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$BankCardModelToJson(this);
// }
//
// @JsonSerializable()
// class ProfileLinkModel {
//   final String? profile_id;
//   final String? icon_url;
//   final String? name_fa;
//   final String? link_url;
//   final String? type;
//   final int? visit; // ✅ فیلد بازدید برای هر لینک
//   final String? $id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   ProfileLinkModel({
//     this.profile_id,
//     this.icon_url,
//     this.name_fa,
//     this.link_url,
//     this.type,
//     this.visit,
//     this.$id,
//     this.$createdAt,
//     this.$updatedAt,
//   });
//
//   factory ProfileLinkModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileLinkModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileLinkModelToJson(this);
// }import 'package:equatable/equatable.dart';
//
// class DomainResponseModel extends Equatable {
//   final String type;
//   final String value;
//   final Map<String, dynamic> data;  // کل پاسخ را نگه می‌دارد
//   final int statusCode;
//   final bool isSuccess;
//
//   const DomainResponseModel({
//     required this.type,
//     required this.value,
//     required this.data,
//     required this.statusCode,
//     required this.isSuccess,
//   });
//
//   factory DomainResponseModel.fromJson(Map<String, dynamic> json) {
//     return DomainResponseModel(
//       type: json['type'] ?? 'domain',
//       value: json['value'] ?? '',
//       data: json,  // ← کل json را به عنوان data ذخیره کن
//       statusCode: json['statusCode'] ?? 200,
//       isSuccess: json['isSuccess'] ?? true,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'type': type,
//       'value': value,
//       'data': data,
//       'statusCode': statusCode,
//       'isSuccess': isSuccess,
//     };
//   }
//
//   @override
//   List<Object?> get props => [type, value, statusCode, isSuccess];
// }// GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'category_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
//     CategoryModel(
//       $id: json[r'$id'] as String?,
//       name_fa: json['name_fa'] as String?,
//       type: json['type'] as String?,
//       is_active: json['is_active'] as bool?,
//       profile_id: json['profile_id'] as String?,
//       $createdAt: json[r'$createdAt'] as String?,
//       $updatedAt: json[r'$updatedAt'] as String?,
//     );
//
// Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
//     <String, dynamic>{
//       r'$id': instance.$id,
//       'name_fa': instance.name_fa,
//       'type': instance.type,
//       'is_active': instance.is_active,
//       'profile_id': instance.profile_id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//     };
//
// CategoryItemModel _$CategoryItemModelFromJson(Map<String, dynamic> json) =>
//     CategoryItemModel(
//       $id: json[r'$id'] as String?,
//       title: json['title'] as String?,
//       description: json['description'] as String?,
//       image_url: json['image_url'] as String?,
//       price: json['price'] as String?,
//       click_url: json['click_url'] as String?,
//       is_active: json['is_active'] as bool?,
//       profile_category_id: json['profile_category_id'] as String?,
//       profile_id: json['profile_id'] as String?,
//       $createdAt: json[r'$createdAt'] as String?,
//       $updatedAt: json[r'$updatedAt'] as String?,
//     );
//
// Map<String, dynamic> _$CategoryItemModelToJson(CategoryItemModel instance) =>
//     <String, dynamic>{
//       r'$id': instance.$id,
//       'title': instance.title,
//       'description': instance.description,
//       'image_url': instance.image_url,
//       'price': instance.price,
//       'click_url': instance.click_url,
//       'is_active': instance.is_active,
//       'profile_category_id': instance.profile_category_id,
//       'profile_id': instance.profile_id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//     };
// // lib/core/data/models/category_model.dart
// import 'package:equatable/equatable.dart';
// import 'package:json_annotation/json_annotation.dart';
//
// part 'category_model.g.dart';
//
// @JsonSerializable()
// class CategoryModel extends Equatable {
//   final String? $id;
//   final String? name_fa;
//   final String? type; // 'menu' یا 'portfolio'
//   final bool? is_active;
//   final String? profile_id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   const CategoryModel({
//     this.$id,
//     this.name_fa,
//     this.type,
//     this.is_active,
//     this.profile_id,
//     this.$createdAt,
//     this.$updatedAt,
//   });
//
//   factory CategoryModel.fromJson(Map<String, dynamic> json) =>
//       _$CategoryModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
//
//   @override
//   List<Object?> get props => [$id, name_fa, type];
// }
//
// @JsonSerializable()
// class CategoryItemModel extends Equatable {
//   final String? $id;
//   final String? title;
//   final String? description;
//   final String? image_url;
//   final String? price;
//   final String? click_url;
//   final bool? is_active;
//   final String? profile_category_id;
//   final String? profile_id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   const CategoryItemModel({
//     this.$id,
//     this.title,
//     this.description,
//     this.image_url,
//     this.price,
//     this.click_url,
//     this.is_active,
//     this.profile_category_id,
//     this.profile_id,
//     this.$createdAt,
//     this.$updatedAt,
//   });
//
//   factory CategoryItemModel.fromJson(Map<String, dynamic> json) =>
//       _$CategoryItemModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$CategoryItemModelToJson(this);
//
//   @override
//   List<Object?> get props => [$id, title, price];
// }import 'package:equatable/equatable.dart';
//
// class Failure extends Equatable {
//   final String message;
//
//   const Failure({required this.message});
//
//   @override
//   List<Object?> get props => [message];
// }import 'package:equatable/equatable.dart';
//
// class Failure extends Equatable {
//   final String message;
//
//   const Failure({required this.message});
//
//   @override
//   List<Object?> get props => [message];
// }abstract class BaseException implements Exception {
//   final String? message;
//
//   BaseException(this.message);
// }
//
// class RemoteException extends BaseException {
//   final int? status;
//
//   RemoteException({String? message, this.status}) : super(message);
// }
//
// class LocalException extends BaseException {
//   LocalException({String? message}) : super(message);
// }// lib/core/data/datasource/visit_remote_datasource.dart
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
//
// abstract class VisitRemoteDataSource {
//   Future<void> increaseVisit(String linkId);
// }
//
// @LazySingleton(as: VisitRemoteDataSource)
// class VisitRemoteDataSourceImpl implements VisitRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const VisitRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<void> increaseVisit(String linkId) async {
//     // فقط بازدید رو افزایش بده، هیچ چیزی برنگردون
//     await _appwriteService.increaseVisit(linkId);
//   }
// }
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/models/domain_response_model.dart';
// import 'package:link_mita/core/data/network/api_client.dart';
// import 'package:link_mita/core/data/network/api_constant.dart';
//
// abstract class DomainRemoteDataSource {
//   Future<DomainResponseModel> sendDomainRequest(String domain);
//   Future<DomainResponseModel> sendPathRequest(String path);
// }
//
// @LazySingleton(as: DomainRemoteDataSource)  // ← این annotation مهم است
// class DomainRemoteDataSourceImpl implements DomainRemoteDataSource {
//   final ApiClient apiClient;
//
//   const DomainRemoteDataSourceImpl(this.apiClient);
//
//   @override
//   Future<DomainResponseModel> sendDomainRequest(String domain) {
//
//     print('az domain mizaneh');
//     print(domain);
//     return apiClient.postTM(
//       ApiConstant.executions,
//       data: {'domain': domain},
//       converter: (e) => DomainResponseModel.fromJson(e),
//     );
//   }
//
//   @override
//   Future<DomainResponseModel> sendPathRequest(String path) {
//
//     print('az path mizaneh');
//     print(path);
//     return apiClient.postTM(
//
//       ApiConstant.executions,
//       data: {'path': path},
//       converter: (e) => DomainResponseModel.fromJson(e),
//     );
//   }
// }// lib/core/data/datasource/category_remote_datasource.dart
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
// import 'package:link_mita/core/data/models/category_model.dart';
//
// abstract class CategoryRemoteDataSource {
//   Future<List<CategoryModel>> getCategories(String profileId);
//   Future<List<CategoryItemModel>> getCategoryItems(
//       String categoryId, {
//         int offset,
//         int limit,
//       });
// }
//
// @LazySingleton(as: CategoryRemoteDataSource)
// class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const CategoryRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<List<CategoryModel>> getCategories(String profileId) async {
//     final data = await _appwriteService.getCategories(profileId);
//     return data.map((e) => CategoryModel.fromJson(e)).toList();
//   }
//
//   @override
//   Future<List<CategoryItemModel>> getCategoryItems(
//       String categoryId, {
//         int offset = 0,
//         int limit = 10,
//       }) async {
//     final data = await _appwriteService.getCategoryItems(
//       categoryId,
//       offset: offset,
//       limit: limit,
//     );
//     return data.map((e) => CategoryItemModel.fromJson(e)).toList();
//   }
// }// lib/core/data/services/appwrite_service.dart
// import 'package:appwrite/appwrite.dart';
// import 'package:injectable/injectable.dart';
//
// @lazySingleton
// class AppwriteService {
//   late final Client _client;
//   late final Databases _databases;
//
//   static const String endpoint = 'https://p.tmapp.ir/v1';
//   static const String projectId = '6a33c3ab002a69762b8d';
//   static const String databaseId = '6a33c3d8002c94b1221a';
//   static const String collectionId = 'profile_links';
//
//   // کالکشن‌های جدید
//   static const String categoriesCollection = 'profile_categories';
//   static const String itemsCollection = 'category_items';
//
//   AppwriteService() {
//     _client = Client()
//         .setEndpoint(endpoint)
//         .setProject(projectId);
//     _databases = Databases(_client);
//   }
//
//   Future<void> increaseVisit(String documentId) async {
//     try {
//       await _databases.incrementDocumentAttribute(
//         databaseId: databaseId,
//         collectionId: collectionId,
//         documentId: documentId,
//         attribute: 'visit',
//         value: 1,
//       );
//     } on AppwriteException catch (e) {
//       print('❌ Appwrite ERROR: ${e.message}');
//     } catch (e) {
//       print('❌ Unknown ERROR: $e');
//     }
//   }
//
//   // متدهای جدید برای کالکشن‌ها
//   Future<List<Map<String, dynamic>>> getCategories(String profileId) async {
//     try {
//       final response = await _databases.listDocuments(
//         databaseId: databaseId,
//         collectionId: categoriesCollection,
//         queries: [
//           Query.equal('profile_id', profileId),
//           Query.equal('is_active', true),
//         ],
//       );
//       return response.documents.map((e) => e.data).toList();
//     } catch (e) {
//       print('❌ Error fetching categories: $e');
//       return [];
//     }
//   }
//
//   Future<List<Map<String, dynamic>>> getCategoryItems(
//       String categoryId, {
//         int offset = 0,
//         int limit = 10,
//       }) async {
//     try {
//       final response = await _databases.listDocuments(
//         databaseId: databaseId,
//         collectionId: itemsCollection,
//         queries: [
//           Query.equal('profile_category_id', categoryId),
//           Query.equal('is_active', true),
//           Query.limit(limit),
//           Query.offset(offset),
//         ],
//       );
//       return response.documents.map((e) => e.data).toList();
//     } catch (e) {
//       print('❌ Error fetching category items: $e');
//       return [];
//     }
//   }
// }
// import 'package:flutter/material.dart';
//
//
// // lib/config/theme/theme.dart
// import 'package:flutter/material.dart';
//
// ThemeData buildThemeData({
//   required BuildContext context,
//   bool isDarkTheme = false,
// }) {
//   // ✅ درست - استفاده از ThemeData به جای copyWith
//   return ThemeData(
//     // useMaterial3: true,
//     fontFamily: 'mh',  // ← اینجا درست کار میکنه
//     brightness: isDarkTheme ? Brightness.dark : Brightness.light,
//     colorScheme: isDarkTheme ? flexSchemeDark : flexSchemeLight,
//     textTheme: isDarkTheme ? _darkTextTheme : _lightextTheme,
//   );
// }
//
// // ✅ ساخت TextTheme با فونت mh به صورت دستی
// TextTheme get _darkTextTheme {
//   return const TextTheme(
//     displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w300, letterSpacing: -0.25),
//     displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400),
//     displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
//     headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
//     headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
//     headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
//     titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//     titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15),
//     titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5),
//     bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25),
//     bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4),
//     labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//     labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//   ).apply(
//     fontFamily: 'mh',  // ← فونت رو اینجا هم اعمال کن
//     bodyColor: Colors.white,
//     displayColor: Colors.white,
//   );
// }
//
// TextTheme get _lightextTheme {
//   return const TextTheme(
//     displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w300, letterSpacing: -0.25),
//     displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400),
//     displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
//     headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
//     headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
//     headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
//     titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//     titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15),
//     titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5),
//     bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25),
//     bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4),
//     labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//     labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//   ).apply(
//     fontFamily: 'mh',  // ← فونت رو اینجا هم اعمال کن
//     bodyColor: Colors.black87,
//     displayColor: Colors.black87,
//   );
// }
//
// // ColorSchemes (همون قبلی)
// const ColorScheme flexSchemeLight = ColorScheme(
//   brightness: Brightness.light,
//   primary: Color(0xff1460a5),
//   onPrimary: Color(0xffffffff),
//   primaryContainer: Color(0xffd3e4ff),
//   onPrimaryContainer: Color(0xff001c38),
//   secondary: Color(0xff545f70),
//   onSecondary: Color(0xffffffff),
//   secondaryContainer: Color(0xffd7e3f8),
//   onSecondaryContainer: Color(0xff111c2b),
//   tertiary: Color(0xff6c5677),
//   onTertiary: Color(0xffffffff),
//   tertiaryContainer: Color(0xfff5d9ff),
//   onTertiaryContainer: Color(0xff261431),
//   error: Color(0xffba1a1a),
//   onError: Color(0xffffffff),
//   errorContainer: Color(0xffffdad6),
//   onErrorContainer: Color(0xff410002),
//   background: Color(0xfffdfcff),
//   onBackground: Color(0xff1a1c1e),
//   surface: Color(0xfffdfcff),
//   onSurface: Color(0xff1a1c1e),
//   surfaceVariant: Color(0xffdfe2eb),
//   onSurfaceVariant: Color(0xff43474e),
//   outline: Color(0xff73777f),
//   outlineVariant: Color(0xffc3c6cf),
//   shadow: Color(0xff000000),
//   scrim: Color(0xff000000),
//   inverseSurface: Color(0xff2f3033),
//   onInverseSurface: Color(0xfff1f0f4),
//   inversePrimary: Color(0xffa2c9ff),
//   surfaceTint: Color(0xff1460a5),
// );
//
// const ColorScheme flexSchemeDark = ColorScheme(
//   brightness: Brightness.dark,
//   primary: Color(0xffa0c9ff),
//   onPrimary: Color(0xff003259),
//   primaryContainer: Color(0xff00497f),
//   onPrimaryContainer: Color(0xffd2e4ff),
//   secondary: Color(0xffbbc7db),
//   onSecondary: Color(0xff253141),
//   secondaryContainer: Color(0xff3c4858),
//   onSecondaryContainer: Color(0xffd7e3f8),
//   tertiary: Color(0xffd7bde4),
//   onTertiary: Color(0xff3b2947),
//   tertiaryContainer: Color(0xff533f5f),
//   onTertiaryContainer: Color(0xfff3daff),
//   error: Color(0xffffb4ab),
//   onError: Color(0xff690005),
//   errorContainer: Color(0xff93000a),
//   onErrorContainer: Color(0xffffb4ab),
//   background: Color(0xff1a1c1e),
//   onBackground: Color(0xffe3e2e6),
//   surface: Color(0xff1a1c1e),
//   onSurface: Color(0xffe3e2e6),
//   surfaceVariant: Color(0xff43474e),
//   onSurfaceVariant: Color(0xffc3c6cf),
//   outline: Color(0xff8d9199),
//   outlineVariant: Color(0xff43474e),
//   shadow: Color(0xff000000),
//   scrim: Color(0xff000000),
//   inverseSurface: Color(0xffe3e2e6),
//   onInverseSurface: Color(0xff2f3033),
//   inversePrimary: Color(0xff0b61a4),
//   surfaceTint: Color(0xffa0c9ff),
// );
//
