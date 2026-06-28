//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:link_mita/core/data/models/profile_response_model.dart';
// import 'package:link_mita/core/di/injection.dart';
// import 'package:link_mita/core/presentation/constant/gap_constant.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
// import 'package:link_mita/core/presentation/home/bloc/profile_bloc.dart';
// import 'package:link_mita/core/presentation/home/bloc/profile_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/profile_state.dart';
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
//
// import 'package:flutter_markdown/flutter_markdown.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/foundation.dart';
//
// import 'package:open_file/open_file.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:universal_html/html.dart' as html;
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
//         // دکمه تماس
//         _ContactButton(
//           icon: Icons.phone,
//           label: 'تماس',
//           onTap: () => MakePhoneCall(phoneNumber),
//           color: Colors.green,
//         ),
//         GapConstant.w16,
//         // دکمه پیامک
//         _ContactButton(
//           icon: Icons.sms,
//           label: 'پیامک',
//           onTap: () => SendSms(phoneNumber),
//           color: Colors.blue,
//         ),
//       ],
//     );
//   }
//   void MakePhoneCall(String phoneNumber) async {
//     final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
//     try {
//       if (await canLaunchUrl(phoneUri)) {
//         await launchUrl(phoneUri);
//       }
//     } catch (e) {
//       debugPrint('Error making phone call: $e');
//     }
//   }
//
//   void SendSms(String phoneNumber) async {
//     final Uri smsUri = Uri(
//       scheme: 'sms',
//       path: phoneNumber,
//     );
//     try {
//       if (await canLaunchUrl(smsUri)) {
//         await launchUrl(smsUri);
//       }
//     } catch (e) {
//       debugPrint('Error sending SMS: $e');
//     }
//   }
//
//
//
// }
//
// // ===== دکمه تماس و پیامک =====
// class _ContactButton extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final VoidCallback onTap;
//   final Color color;
//
//   const _ContactButton({
//     required this.icon,
//     required this.label,
//     required this.onTap,
//     required this.color,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDarkMode;
//
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: Container(
//         width:88,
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
//             Icon(
//               icon,
//               color: color,
//               size: 20,
//             ),
//             GapConstant.w8,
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
//     // ✅ نمایش شماره تماس - مستقل از save_contact
//     final showPhone = (profile.view_phone_number ?? false) && phone.isNotEmpty;
//
//     // ✅ نمایش دکمه ذخیره در مخاطبین - مستقل از view_phone_number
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
//           Text(
//             textAlign: TextAlign.end,
//             bio,
//             style: context.bodyMedium,
//           ),
//         if (bio.isNotEmpty) GapConstant.h16,
//
//         // ✅ نمایش شماره تماس و آیکون‌ها - بر اساس view_phone_number
//         if (showPhone) ...[
//           Text(
//             textAlign: TextAlign.end,
//             phone,
//             style: context.bodyMedium?.copyWith(
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           if (phone.isNotEmpty) GapConstant.h16,
//           _ContactActions(phoneNumber: phone),
//           GapConstant.h16,
//         ],
//
//         // ✅ دکمه ذخیره در مخاطبین - بر اساس save_contact (مستقل از view_phone_number)
//         if (showSaveContact)
//           _buttonConnect(context),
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
//             side: BorderSide(
//               color: borderColor,
//               width: 0.5,
//             ),
//           ),
//         ),
//         onPressed: () {
//           _saveContact(context);
//         },
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.person_add_alt_1,
//               size: 20,
//               color: isDark ? Colors.white : Colors.black87,
//             ),
//             GapConstant.w8,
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
//       // ===== اطلاعات پایه از ProfileModel =====
//       final fullname = profile.fullname ?? '';
//       final phone = profile.phone ?? '';
//       final brandName = profile.brand_name ?? '';
//
//       // ===== ساخت vCard ساده =====
//       StringBuffer vcf = StringBuffer();
//       vcf.writeln('BEGIN:VCARD');
//       vcf.writeln('VERSION:3.0');
//       vcf.writeln('PRODID:-//Apple Inc.//iPhone OS 15.8.5//EN');
//
//       // ===== 1. نام کامل =====
//       vcf.writeln('N:;$fullname;;;');
//       vcf.writeln('FN:$fullname');
//
//       // ===== 2. شرکت =====
//       if (brandName.isNotEmpty) {
//         vcf.writeln('ORG:$brandName;');
//       }
//
//       // ===== 3. شماره تلفن =====
//       if (phone.isNotEmpty) {
//         vcf.writeln('TEL;type=CELL;type=VOICE;type=pref:$phone');
//       }
//
//       vcf.writeln('END:VCARD');
//
//       final vcfContent = vcf.toString();
//       final fileName = "${fullname.replaceAll(' ', '_')}_Contact.vcf";
//
//       // ===== ذخیره بر اساس پلتفرم =====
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
//       } else if (Platform.isAndroid) {
//         // ===== اندروید =====
//         final directory = await getTemporaryDirectory();
//         final file = File('${directory.path}/$fileName');
//         await file.writeAsString(vcfContent);
//
//         final result = await OpenFile.open(
//           file.path,
//           type: 'text/vcard',
//         );
//
//         if (result.type != ResultType.done && context.mounted) {
//           await Share.shareXFiles(
//             [XFile(file.path, mimeType: 'text/vcard')],
//             text: 'ذخیره تماس $fullname',
//           );
//         }
//
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('✅ مخاطب ذخیره شد'),
//               duration: Duration(seconds: 2),
//             ),
//           );
//         }
//       } else if (Platform.isIOS) {
//         // ===== iOS =====
//         final directory = await getTemporaryDirectory();
//         final file = File('${directory.path}/$fileName');
//         await file.writeAsString(vcfContent);
//
//         await Share.shareXFiles(
//           [XFile(file.path, mimeType: 'text/vcard')],
//           text: 'ذخیره تماس $fullname',
//         );
//
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('✅ مخاطب ذخیره شد'),
//               duration: Duration(seconds: 2),
//             ),
//           );
//         }
//       } else {
//         // ===== سایر =====
//         final directory = await getTemporaryDirectory();
//         final file = File('${directory.path}/$fileName');
//         await file.writeAsString(vcfContent);
//
//         await Share.shareXFiles(
//           [XFile(file.path, mimeType: 'text/vcard')],
//           text: 'ذخیره تماس $fullname',
//         );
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
//       debugPrint('Error saving contact: $e');
//     }
//   }
//
// }
// // class _ProfileHeader extends StatelessWidget {
// //   final ProfileModel profile;
// //
// //   const _ProfileHeader({required this.profile});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return HomeBackground(
// //       child: ResponsiveRowColumn(
// //         columnMainAxisAlignment: MainAxisAlignment.center,
// //         columnSpacing: 32,
// //         rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         layout: context.isDisplayLargeThanTablet
// //             ? ResponsiveRowColumnType.ROW
// //             : ResponsiveRowColumnType.COLUMN,
// //         children: [
// //           ResponsiveRowColumnItem(
// //             rowFlex: 4,
// //             columnOrder: 1,
// //             child: _rightLayout(context),
// //           ),
// //           ResponsiveRowColumnItem(
// //             rowFlex: 5,
// //             columnOrder: 2,
// //             child: _leftLayout(context),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _rightLayout(BuildContext context) {
// //     final logoUrl = profile.logo_url ?? '';
// //     if (logoUrl.isEmpty) return const SizedBox.shrink();
// //
// //     final shouldChangeColor = profile.change_logo_color ?? false;
// //
// //     return ConstrainedBox(
// //       constraints: BoxConstraints(
// //         maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
// //       ),
// //       child: ImageLoader(
// //         logoUrl,
// //         height: context.isDisplayLargeThanTablet ? 340 : 280,
// //         width: context.isDisplayLargeThanTablet ? 340 : 280,
// //         fit: BoxFit.cover,
// //         useLoading: true,
// //         changeColorByTheme: shouldChangeColor,
// //         lightModeColor: Colors.black,
// //         darkModeColor: Colors.white,
// //       ),
// //     );
// //   }
// //
// //   Widget _leftLayout(BuildContext context) {
// //     final fullname = profile.fullname ?? '';
// //     final bio = profile.bio ?? '';
// //     final phone = profile.phone ?? '';
// //
// //     // ✅ بررسی نمایش شماره تماس
// //     final showPhone = (profile.view_phone_number ?? false) && phone.isNotEmpty;
// //
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.end,
// //       children: [
// //         if (fullname.isNotEmpty)
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.end,
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               Lottie.asset('assets/lottie/lo_hello.json', width: 70),
// //               Text(
// //                 fullname,
// //                 style: context.displaySmall?.copyWith(
// //                   fontWeight: FontWeight.w900,
// //                 ),
// //                 textScaleFactor: context.titleScaleFactor,
// //               ),
// //             ],
// //           ),
// //         if (fullname.isNotEmpty) GapConstant.h16,
// //
// //         if (bio.isNotEmpty)
// //           Text(
// //             textAlign: TextAlign.end,
// //             bio,
// //             style: context.bodyMedium,
// //           ),
// //         if (bio.isNotEmpty) GapConstant.h16,
// //
// //         // ✅ نمایش شماره تماس و آیکون‌ها
// //         if (showPhone) ...[
// //           Text(
// //             textAlign: TextAlign.end,
// //             phone,
// //             style: context.bodyMedium?.copyWith(
// //               fontWeight: FontWeight.w500,
// //             ),
// //           ),
// //           if (phone.isNotEmpty) GapConstant.h16,
// //           _ContactActions(phoneNumber: phone),
// //           GapConstant.h16,
// //         ],
// //
// //
// //           _buttonConnect(context),
// //       ],
// //     );
// //   }
// //
// //   Widget _buttonConnect(BuildContext context) {
// //     final colorScheme = Theme.of(context).colorScheme;
// //     final isDark = context.isDarkMode;
// //
// //     final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
// //     final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
// //
// //     return SizedBox(
// //       height: 56,
// //       width: 190,
// //       child: ElevatedButton(
// //         style: ElevatedButton.styleFrom(
// //           elevation: 0,
// //           backgroundColor: buttonColor,
// //           foregroundColor: isDark ? Colors.white : Colors.black87,
// //           overlayColor: Colors.transparent,
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //             side: BorderSide(
// //               color: borderColor,
// //               width: 0.5,
// //             ),
// //           ),
// //         ),
// //         onPressed: () {
// //           // action
// //           _saveContact();
// //         },
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(
// //               Icons.person_add_alt_1,
// //               size: 20,
// //               color: isDark ? Colors.white : Colors.black87,
// //             ),
// //             GapConstant.w8,
// //             Text(
// //               'ذخیره در مخاطبین',
// //               style: context.bodyMedium?.copyWith(
// //                 color: isDark ? Colors.white : Colors.black87,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   void _saveContact() {
// //     // TODO: پیاده‌سازی ذخیره در مخاطبین
// //     // می‌توانید از package contact_service استفاده کنید
// //     debugPrint('Save contact: ${profile.fullname} - ${profile.phone}');
// //   }
// // }
// // class _ProfileHeader extends StatelessWidget {
// //   final ProfileModel profile;
// //
// //   const _ProfileHeader({required this.profile});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return HomeBackground(
// //       child: ResponsiveRowColumn(
// //         columnMainAxisAlignment: MainAxisAlignment.center,
// //         columnSpacing: 32,
// //         rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         layout: context.isDisplayLargeThanTablet
// //             ? ResponsiveRowColumnType.ROW
// //             : ResponsiveRowColumnType.COLUMN,
// //         children: [
// //           ResponsiveRowColumnItem(
// //             rowFlex: 4,
// //             columnOrder: 1,
// //             child: _rightLayout(context),
// //           ),
// //           ResponsiveRowColumnItem(
// //             rowFlex: 5,
// //             columnOrder: 2,
// //             child: _leftLayout(context),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _rightLayout(BuildContext context) {
// //     final logoUrl = profile.logo_url ?? '';
// //     if (logoUrl.isEmpty) return const SizedBox.shrink();
// //
// //     final shouldChangeColor = profile.change_logo_color ?? false;
// //
// //     return ConstrainedBox(
// //       constraints: BoxConstraints(
// //         maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
// //       ),
// //       child: ImageLoader(
// //         logoUrl,
// //         height: context.isDisplayLargeThanTablet ? 340 : 280,
// //         width: context.isDisplayLargeThanTablet ? 340 : 280,
// //         fit: BoxFit.cover,
// //         useLoading: true,
// //         changeColorByTheme: shouldChangeColor,
// //         lightModeColor: Colors.black,
// //         darkModeColor: Colors.white,
// //       ),
// //     );
// //   }
// //
// //   Widget _leftLayout(BuildContext context) {
// //     final fullname = profile.fullname ?? '';
// //     final bio = profile.bio ?? '';
// //     final phone = profile.phone ?? '';
// //
// //     // ✅ بررسی نمایش شماره تماس
// //     final showPhone = (profile.view_phone_number ?? false) && phone.isNotEmpty;
// //
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.end,
// //       children: [
// //         if (fullname.isNotEmpty)
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.end,
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               Lottie.asset('assets/lottie/lo_hello.json', width: 70),
// //               Text(
// //                 fullname,
// //                 style: context.displaySmall?.copyWith(
// //                   fontWeight: FontWeight.w900,
// //                 ),
// //                 textScaleFactor: context.titleScaleFactor,
// //               ),
// //             ],
// //           ),
// //         if (fullname.isNotEmpty) GapConstant.h16,
// //
// //         if (bio.isNotEmpty)
// //           Text(
// //             textAlign: TextAlign.end,
// //             bio,
// //             style: context.bodyMedium,
// //           ),
// //         if (bio.isNotEmpty) GapConstant.h16,
// //
// //         // ✅ نمایش شماره تماس و آیکون‌ها
// //         if (showPhone) ...[
// //           Text(
// //             textAlign: TextAlign.end,
// //             phone,
// //             style: context.bodyMedium?.copyWith(
// //               fontWeight: FontWeight.w500,
// //             ),
// //           ),
// //           if (phone.isNotEmpty) GapConstant.h16,
// //           _ContactActions(phoneNumber: phone),
// //           GapConstant.h16,
// //         ],
// //
// //         // دکمه ذخیره در مخاطبین
// //         if (showPhone)
// //           _buttonConnect(context),
// //       ],
// //     );
// //   }
// //
// //   Widget _buttonConnect(BuildContext context) {
// //     final colorScheme = Theme.of(context).colorScheme;
// //     final isDark = context.isDarkMode;
// //
// //     final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
// //     final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
// //
// //     return SizedBox(
// //       height: 56,
// //       width: 190,
// //       child: ElevatedButton(
// //         style: ElevatedButton.styleFrom(
// //           elevation: 0,
// //           backgroundColor: buttonColor,
// //           foregroundColor: isDark ? Colors.white : Colors.black87,
// //           overlayColor: Colors.transparent,
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //             side: BorderSide(
// //               color: borderColor,
// //               width: 0.5,
// //             ),
// //           ),
// //         ),
// //         onPressed: () {
// //           // action
// //         },
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(
// //               Icons.person_add_alt_1,
// //               size: 20,
// //               color: isDark ? Colors.white : Colors.black87,
// //             ),
// //             GapConstant.w8,
// //             Text(
// //               'ذخیره در مخاطبین',
// //               style: context.bodyMedium?.copyWith(
// //                 color: isDark ? Colors.white : Colors.black87,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// class ProfilePage extends StatefulWidget {
//   final String domain;
//   final String? path;
//
//   const ProfilePage({
//     super.key,
//     required this.domain,
//     this.path,
//   });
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
//       ..add(
//         GetProfileEvent(
//           domain: widget.domain,
//           path: widget.path,
//         ),
//       );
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
//     return BlocProvider.value(
//       value: _profileBloc,
//       child: _buildContent(),
//     );
//   }
//
//   Widget _buildContent() {
//     return ValueListenableBuilder(
//       valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
//       builder: (context, _, __) {
//         return Scaffold(
//           appBar: _appBar(context),
//           body: _body(context),
//           endDrawer: _drawer(context),
//         );
//       },
//     );
//   }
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
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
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
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.orange,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 24),
//                 ElevatedButton(
//                   onPressed: () {
//                     context.read<ProfileBloc>().add(
//                       GetProfileEvent(
//                         domain: widget.domain,
//                         path: widget.path,
//                       ),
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
//     final hasHeaderInfo = (profile.fullname != null && profile.fullname!.isNotEmpty) ||
//         (profile.bio != null && profile.bio!.isNotEmpty) ||
//         (profile.phone != null && profile.phone!.isNotEmpty) ||
//         (profile.logo_url != null && profile.logo_url!.isNotEmpty);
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
//     final hasLinks = profile.links != null &&
//         ((profile.links!.social ?? []).isNotEmpty ||
//             (profile.links!.audio ?? []).isNotEmpty ||
//             (profile.links!.video ?? []).isNotEmpty ||
//             (profile.links!.messenger ?? []).isNotEmpty);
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
//
//     // ===== 7. بخش Contact (ثابت) =====
//     items.add(
//       Container(
//         key: _contactKey,
//         child: ContactLayout(
//           isGrey: greyIndex % 2 == 0,
//         ),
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
//     items.add(_ToolbarItem(
//       text: 'اطلاعات من',
//       onTap: () => _scrollToKey(_profileHeaderKey),
//     ));
//
//     // 2. بخش page_type
//     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
//       final filteredTypes = profile.page_type!
//           .where((type) => type != PageType.empty)
//           .toList();
//
//       if (filteredTypes.isNotEmpty) {
//         items.add(_ToolbarItem(
//           text: 'نوع صفحه',
//           onTap: () => _scrollToKey(_pageTypeKey),
//         ));
//       }
//     }
//
//     // 3. شماره کارت
//     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
//       items.add(_ToolbarItem(
//         text: 'شماره کارت',
//         onTap: () => _scrollToKey(_bankCardsKey),
//       ));
//     }
//
//     // 4. ارتباط با من
//     final hasLinks = profile.links != null &&
//         ((profile.links!.social != null && profile.links!.social!.isNotEmpty) ||
//             (profile.links!.audio != null && profile.links!.audio!.isNotEmpty) ||
//             (profile.links!.video != null && profile.links!.video!.isNotEmpty) ||
//             (profile.links!.messenger != null && profile.links!.messenger!.isNotEmpty));
//
//     if (hasLinks) {
//       items.add(_ToolbarItem(
//         text: 'ارتباط با من',
//         onTap: () => _scrollToKey(_linksKey),
//       ));
//     }
//
//     // 5. آدرس
//     if (profile.address != null && profile.address!.isNotEmpty) {
//       items.add(_ToolbarItem(
//         text: 'آدرس',
//         onTap: () => _scrollToKey(_addressKey),
//       ));
//     }
//
//     // 6. لینک‌های سفارشی
//     if (profile.custom != null && profile.custom!.isNotEmpty) {
//       items.add(_ToolbarItem(
//         text: 'لینک‌های سفارشی',
//         onTap: () => _scrollToKey(_customLinksKey),
//       ));
//     }
//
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
// // ===== هدر پروفایل =====
// // class _ProfileHeader extends StatelessWidget {
// //   final ProfileModel profile;
// //
// //   const _ProfileHeader({required this.profile});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return HomeBackground(
// //       child: ResponsiveRowColumn(
// //         columnMainAxisAlignment: MainAxisAlignment.center,
// //         columnSpacing: 32,
// //         rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         layout: context.isDisplayLargeThanTablet
// //             ? ResponsiveRowColumnType.ROW
// //             : ResponsiveRowColumnType.COLUMN,
// //         children: [
// //           ResponsiveRowColumnItem(
// //             rowFlex: 4,
// //             columnOrder: 1,
// //             child: _rightLayout(context),
// //           ),
// //           ResponsiveRowColumnItem(
// //             rowFlex: 5,
// //             columnOrder: 2,
// //             child: _leftLayout(context),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _rightLayout(BuildContext context) {
// //     final logoUrl = profile.logo_url ?? '';
// //     if (logoUrl.isEmpty) return const SizedBox.shrink();
// //
// //     final shouldChangeColor = profile.change_logo_color ?? false;
// //
// //     return ConstrainedBox(
// //       constraints: BoxConstraints(
// //         maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
// //       ),
// //       child: ImageLoader(
// //         logoUrl,
// //         height: context.isDisplayLargeThanTablet ? 340 : 280,
// //         width: context.isDisplayLargeThanTablet ? 340 : 280,
// //         fit: BoxFit.cover,
// //         useLoading: true,
// //         changeColorByTheme: shouldChangeColor,
// //         lightModeColor: Colors.black,
// //         darkModeColor: Colors.white,
// //       ),
// //     );
// //   }
// //
// //   Widget _leftLayout(BuildContext context) {
// //     final fullname = profile.fullname ?? '';
// //     final bio = profile.bio ?? '';
// //     final phone = profile.phone ?? '';
// //
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.end,
// //       children: [
// //         if (fullname.isNotEmpty)
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.end,
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               Lottie.asset('assets/lottie/lo_hello.json', width: 70),
// //               Text(
// //                 fullname,
// //                 style: context.displaySmall?.copyWith(
// //                   fontWeight: FontWeight.w900,
// //                 ),
// //                 textScaleFactor: context.titleScaleFactor,
// //               ),
// //             ],
// //           ),
// //         if (fullname.isNotEmpty) GapConstant.h16,
// //         if (bio.isNotEmpty)
// //           Text(
// //             textAlign: TextAlign.end,
// //             bio,
// //             style: context.bodyMedium,
// //           ),
// //         if (bio.isNotEmpty) GapConstant.h16,
// //         if (phone.isNotEmpty)
// //           Text(
// //             textAlign: TextAlign.end,
// //             phone,
// //             style: context.bodyMedium,
// //           ),
// //         if (phone.isNotEmpty) GapConstant.h16,
// //         if (phone.isNotEmpty)
// //           _buttonConnect(context),
// //       ],
// //     );
// //   }
// //
// //   Widget _buttonConnect(BuildContext context) {
// //     final colorScheme = Theme.of(context).colorScheme;
// //     final isDark = context.isDarkMode;
// //
// //     final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
// //     final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
// //
// //     return SizedBox(
// //       height: 56,
// //       width: 190,
// //       child: ElevatedButton(
// //         style: ElevatedButton.styleFrom(
// //           elevation: 0,
// //           backgroundColor: buttonColor,
// //           foregroundColor: isDark ? Colors.white : Colors.black87,
// //           overlayColor: Colors.transparent,
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //             side: BorderSide(
// //               color: borderColor,
// //               width: 0.5,
// //             ),
// //           ),
// //         ),
// //         onPressed: () {
// //           // action
// //         },
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(
// //               Icons.person_add_alt_1,
// //               size: 20,
// //               color: isDark ? Colors.white : Colors.black87,
// //             ),
// //             GapConstant.w8,
// //             Text(
// //               'ذخیره در مخاطبین',
// //               style: context.bodyMedium?.copyWith(
// //                 color: isDark ? Colors.white : Colors.black87,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
//
// // ===== بخش لینک‌ها =====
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
//     final allLinks = [
//       ...social,
//       ...audio,
//       ...video,
//       ...messenger,
//     ];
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
//   const _BankCardsSection({
//     required this.cards,
//     this.isGrey = false,
//   });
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
//   void _copyToClipboard(BuildContext context, String text, String label) {
//     if (text.isEmpty) return;
//     Clipboard.setData(ClipboardData(text: text));
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$label کپی شد!'),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }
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
//                     onPressed: () =>
//                         _copyToClipboard(context, cardNumber, 'شماره کارت'),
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
//                     onPressed: () =>
//                         _copyToClipboard(context, shabaNumber, 'شماره شبا'),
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
// // ===== سکشن لینک‌ها =====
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
//     final nameFa = link.name_fa ?? '';
//     final linkUrl = link.link_url ?? '';
//
//     return GestureDetector(
//       onTap: () {
//         if (linkUrl.isNotEmpty) {
//           LaunchUtil.launchWeb(linkUrl);
//         }
//       },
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
//                   width: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
//                   height: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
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
// // ===== سکشن لینک‌های سفارشی =====
// class _CustomLinksSection extends StatelessWidget {
//   final List<ProfileLinkModel> items;
//   final bool isGrey;
//
//   const _CustomLinksSection({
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
//     final iconUrl = link.icon_url ?? '';
//     final linkUrl = link.link_url ?? '';
//
//     String displayText = nameFa;
//     if (displayText.length > 100) {
//       displayText = displayText.substring(0, 100);
//     }
//
//     return InkWell(
//       onTap: () {
//         if (linkUrl.isNotEmpty) {
//           LaunchUtil.launchWeb(linkUrl);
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
// // ===== سکشن Page Type =====
// class _PageTypeSection extends StatelessWidget {
//   final List<PageType> pageTypes;
//   final bool isGrey;
//
//   const _PageTypeSection({
//     required this.pageTypes,
//     this.isGrey = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     if (pageTypes.isEmpty) return const SizedBox.shrink();
//
//     final List<String> typeNames = pageTypes.map((type) {
//       switch(type) {
//         case PageType.menu:
//           return 'منو';
//         case PageType.portfolio:
//           return 'نمونه کارها';
//         case PageType.empty:
//           return '';
//       }
//     }).where((name) => name.isNotEmpty).toList();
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
//             children: typeNames.map((name) => _PageTypeItem(name: name)).toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ===== آیتم Page Type =====
// class _PageTypeItem extends StatelessWidget {
//   final String name;
//
//   const _PageTypeItem({required this.name});
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.isDarkMode;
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
//     return ConstrainedBox(
//       constraints: const BoxConstraints(maxWidth: 210, minHeight: 90),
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
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Text(
//               name,
//               style: context.titleMedium?.copyWith(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 18
//
//               ),
//               textScaleFactor: context.titleScaleFactor,
//               textAlign: TextAlign.end,
//             ),
//             // ✅ Lottie با تغییر رنگ
//             _ThemedLottie(
//               assetPath: getLottieAsset(),
//               width: 80,
//               height: 80,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ===== ویجت Lottie با قابلیت تغییر رنگ =====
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
//             colorFilter: ColorFilter.mode(
//               color,
//               BlendMode.srcIn,
//             ),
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
// class ContactLayout extends StatelessWidget {
//   final bool isGrey;
//
//   const ContactLayout({
//     super.key,
//     this.isGrey = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//
//           GapConstant.h48,
//           SizedBox(
//             width: 700,
//             child: const Text(
//               'من برنامه‌نویس این پروژه هستم. اگر شما هم می‌خواهید یک پروفایل اختصاصی داشته باشید، از طریق ایمیل زیر با من در ارتباط باشید.',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 16,
//               ),
//             ),
//           ),
//           GapConstant.h48,
//           _emailLayout(context),
//           // GapConstant.h32,
//           // _socialLinksLayout(context),
//         ],
//       ),
//     );
//   }
//
//   Widget _emailLayout(BuildContext context) {
//     const String email = 'phone.sync.heydarloo@gmail.com';
//
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         const Icon(
//           Icons.email_outlined,
//           size: 32,
//         ),
//         if (context.isDisplayLargeThanTablet)
//           GapConstant.w24
//         else
//           GapConstant.w16,
//         Text(
//           email,
//           style: context.headlineSmall?.copyWith(
//             fontWeight: FontWeight.bold,
//           ),
//           textScaleFactor: context.titleScaleFactor,
//         ),
//         if (context.isDisplayLargeThanTablet)
//           GapConstant.w16
//         else
//           GapConstant.w8,
//         IconButton(
//           onPressed: () {
//             _launchUrl('mailto:$email');
//           },
//           icon: const Icon(Icons.open_in_new),
//         ),
//       ],
//     );
//   }
//
//   Widget _socialLinksLayout(BuildContext context) {
//     // لینک‌های ثابت
//     final List<Map<String, String>> socialLinks = [
//       {
//         'icon': 'https://cdn-icons-png.flaticon.com/512/2111/2111646.png',
//         'url': 'https://t.me/heydarlouam',
//         'name': 'تلگرام',
//       },
//       {
//         'icon': 'https://cdn-icons-png.flaticon.com/512/2111/2111463.png',
//         'url': 'https://instagram.com/heydarlouam',
//         'name': 'اینستاگرام',
//       },
//       {
//         'icon': 'https://cdn-icons-png.flaticon.com/512/2111/2111623.png',
//         'url': 'https://linkedin.com/in/heydarlouam',
//         'name': 'لینکدین',
//       },
//       {
//         'icon': 'https://cdn-icons-png.flaticon.com/512/1384/1384060.png',
//         'url': 'https://youtube.com/@heydarlouam',
//         'name': 'یوتیوب',
//       },
//       {
//         'icon': 'https://cdn-icons-png.flaticon.com/512/2111/2111710.png',
//         'url': 'https://wa.me/989123456789',
//         'name': 'واتساپ',
//       },
//     ];
//
//     return Wrap(
//       alignment: WrapAlignment.center,
//       spacing: 24,
//       runSpacing: 24,
//       children: socialLinks.map((link) {
//         final iconUrl = link['icon'] ?? '';
//         final url = link['url'] ?? '';
//         final name = link['name'] ?? '';
//
//         return InkWell(
//           onTap: () {
//             if (url.isNotEmpty) {
//               _launchUrl(url);
//             }
//           },
//           child: Column(
//             children: [
//               if (iconUrl.isNotEmpty)
//                 Image.network(
//                   iconUrl,
//                   width: 56,
//                   height: 56,
//                   errorBuilder: (context, error, stackTrace) {
//                     return Container(
//                       width: 56,
//                       height: 56,
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade300,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: const Icon(Icons.link, color: Colors.grey),
//                     );
//                   },
//                 ),
//               if (iconUrl.isNotEmpty) GapConstant.h8,
//               if (name.isNotEmpty)
//                 Text(
//                   name,
//                   style: context.bodySmall,
//                 ),
//             ],
//           ),
//         );
//       }).toList(),
//     );
//   }
//
//   void _launchUrl(String url) {
//     LaunchUtil.launchWeb(url);
//   }
// }
//
// // ===== فوتر =====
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
//             LaunchUtil.launchWeb(href);
//           },
//           styleSheet: MarkdownStyleSheet(
//             textAlign: WrapAlignment.center,
//             p: TextStyle(
//               color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
//               fontSize: 14,
//             ),
//             a: TextStyle(
//               color: isDark ? Colors.lightBlueAccent : Theme.of(context).primaryColor,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
//
// // class ProfilePage extends StatefulWidget {
// //   final String domain;
// //   final String? path;
// //
// //   const ProfilePage({
// //     super.key,
// //     required this.domain,
// //     this.path,
// //   });
// //
// //   @override
// //   State<ProfilePage> createState() => _ProfilePageState();
// // }
// //
// // class _ProfilePageState extends State<ProfilePage> {
// //   late final ProfileBloc _profileBloc;
// //   final ItemScrollController _itemScrollController = ItemScrollController();
// //
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //
// //     debugPrint('================================');
// //     debugPrint('PROFILE PAGE');
// //     debugPrint('DOMAIN=${widget.domain}');
// //     debugPrint('PATH=${widget.path}');
// //     debugPrint('================================');
// //
// //     _profileBloc = getIt<ProfileBloc>()
// //       ..add(
// //         GetProfileEvent(
// //           domain: widget.domain,
// //           path: widget.path,
// //         ),
// //       );
// //   }
// //   @override
// //   void dispose() {
// //     _profileBloc.close();
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocProvider.value(
// //       value: _profileBloc,
// //       child: _buildContent(),
// //     );
// //   }
// //
// //   Widget _buildContent() {
// //     return ValueListenableBuilder(
// //       valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
// //       builder: (context, _, __) {
// //         return Scaffold(
// //           appBar: _appBar(context),
// //           body: _body(context),
// //           endDrawer: _drawer(context),
// //         );
// //       },
// //     );
// //   }
// //
// //   AppBar _appBar(BuildContext context) {
// //     return AppBar(
// //       centerTitle: false,
// //       automaticallyImplyLeading: false,
// //       titleSpacing: 32,
// //       titleTextStyle: Theme.of(context).textTheme.titleSmall,
// //       scrolledUnderElevation: 4,
// //       shadowColor: Colors.grey.shade50.withOpacity(0.2),
// //       title: _appBarContent(context),
// //     );
// //   }
// //
// //   Widget _appBarContent(BuildContext context) {
// //     return BlocBuilder<ProfileBloc, ProfileState>(
// //       builder: (context, state) {
// //         String brandName = '@TmLink';
// //         ProfileModel? profile;
// //
// //         if (state is GetProfileLoaded) {
// //           final profileData = state.data.data;
// //           if (profileData.containsKey('profile')) {
// //             profile = ProfileModel.fromJson(profileData['profile']);
// //             final name = profile?.brand_name ?? '';
// //             brandName = name.isNotEmpty ? '@$name' : '@TmLink';
// //           }
// //         }
// //
// //         return Center(
// //           child: ConstrainedBox(
// //             constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
// //             child: Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Text(
// //                   brandName,
// //                   style: Theme.of(context).textTheme.titleMedium?.copyWith(
// //                     fontWeight: FontWeight.w900,
// //                   ),
// //                 ),
// //                 if (context.isDisplayLargeThanTablet && profile != null)
// //                   _toolbarItems(context, profile!),
// //               ],
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }
// //
// //   Widget _toolbarItems(BuildContext context, ProfileModel profile) {
// //     final items = _generateToolbarItem(profile).reversed.toList();
// //
// //     return Row(
// //       children: [
// //         ...items
// //             .map(
// //               (e) => Padding(
// //             padding: const EdgeInsets.only(left: 24),
// //             child: ToolbarTextWidget(text: e.text, onTap: e.onTap),
// //           ),
// //         )
// //             .toList(),
// //         GapConstant.w24,
// //         const DarkModeWidget(),
// //       ],
// //     );
// //   }
// //
// //   Widget? _drawer(BuildContext context) {
// //     if (context.isDisplayLargeThanTablet) return null;
// //
// //     return BlocBuilder<ProfileBloc, ProfileState>(
// //       builder: (context, state) {
// //         if (state is GetProfileLoaded) {
// //           final profileData = state.data.data;
// //           if (profileData.containsKey('profile')) {
// //             final profile = ProfileModel.fromJson(profileData['profile']);
// //             return _ProfileDrawer(items: _generateToolbarItem(profile));
// //           }
// //         }
// //         return const SizedBox.shrink();
// //       },
// //     );
// //   }
// //
// //   Widget _body(BuildContext context) {
// //     return BlocBuilder<ProfileBloc, ProfileState>(
// //       builder: (context, state) {
// //         if (state is GetProfileLoading) {
// //           return const Center(child: CircularProgressIndicator.adaptive());
// //         }
// //
// //         if (state is GetProfileError) {
// //           return Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Text('خطا: ${state.message}'),
// //                 const SizedBox(height: 16),
// //                 ElevatedButton(
// //                   onPressed: () {
// //                     context.read<ProfileBloc>().add(
// //                       GetProfileEvent(
// //                         domain: widget.domain,
// //                         path: widget.path,
// //                       ),
// //                     );
// //                   },
// //                   child: const Text('تلاش دوباره'),
// //                 ),
// //               ],
// //             ),
// //           );
// //         }
// //
// //         if (state is GetProfileLoaded) {
// //           final profileData = state.data.data;
// //           if (profileData.containsKey('profile')) {
// //             final profile = ProfileModel.fromJson(profileData['profile']);
// //             final items = _buildBodyItems(profile);
// //
// //             return ScrollablePositionedList.builder(
// //               itemCount: items.length,
// //               itemBuilder: (context, index) => items[index],
// //               itemScrollController: _itemScrollController,
// //             );
// //           }
// //           return const SizedBox.shrink();
// //         }
// //
// //         return const SizedBox.shrink();
// //       },
// //     );
// //   }
// //   List<Widget> _buildBodyItems(ProfileModel profile) {
// //     List<Widget> items = [];
// //     int greyIndex = 0; // ✅ شمارنده برای تعیین ترتیب isGrey
// //
// //     // هدر پروفایل - همیشه بدون isGrey (پس‌زمینه سفید/شفاف)
// //     final hasHeaderInfo = (profile.fullname != null && profile.fullname!.isNotEmpty) ||
// //         (profile.bio != null && profile.bio!.isNotEmpty) ||
// //         (profile.phone != null && profile.phone!.isNotEmpty) ||
// //         (profile.logo_url != null && profile.logo_url!.isNotEmpty);
// //
// //     if (hasHeaderInfo) {
// //       items.add(_ProfileHeader(profile: profile));
// //       // هدر شمارنده ندارد چون isGrey ندارد
// //     }
// //
// //     // ✅ بخش page_type - بعد از هدر، اولین بخش با isGrey
// //     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
// //       final filteredTypes = profile.page_type!
// //           .where((type) => type != PageType.empty)
// //           .toList();
// //
// //       if (filteredTypes.isNotEmpty) {
// //         items.add(_PageTypeSection(
// //           pageTypes: filteredTypes,
// //           isGrey: greyIndex % 2 == 0, // true برای اولین، false برای دومی و به همین ترتیب
// //         ));
// //         greyIndex++;
// //       }
// //     }
// //
// //     // ✅ شماره کارت
// //     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
// //       items.add(_BankCardsSection(
// //         cards: profile.bank_cards!,
// //         isGrey: greyIndex % 2 == 0,
// //       ));
// //       greyIndex++;
// //     }
// //
// //     // ✅ لینک‌ها
// //     final hasLinks = profile.links != null &&
// //         ((profile.links!.social ?? []).isNotEmpty ||
// //             (profile.links!.audio ?? []).isNotEmpty ||
// //             (profile.links!.video ?? []).isNotEmpty ||
// //             (profile.links!.messenger ?? []).isNotEmpty);
// //
// //     if (hasLinks) {
// //       items.add(_AllLinksSection(
// //         social: profile.links!.social ?? [],
// //         audio: profile.links!.audio ?? [],
// //         video: profile.links!.video ?? [],
// //         messenger: profile.links!.messenger ?? [],
// //         isGrey: greyIndex % 2 == 0,
// //       ));
// //       greyIndex++;
// //     }
// //
// //     // ✅ آدرس
// //     if (profile.address != null && profile.address!.isNotEmpty) {
// //       items.add(_LinksSection(
// //         title: 'آدرس',
// //         items: profile.address!,
// //         isGrey: greyIndex % 2 == 0,
// //       ));
// //       greyIndex++;
// //     }
// //
// //     // ✅ لینک‌های سفارشی
// //     if (profile.custom != null && profile.custom!.isNotEmpty) {
// //       items.add(_CustomLinksSection(
// //         items: profile.custom!,
// //         isGrey: greyIndex % 2 == 0,
// //       ));
// //       greyIndex++;
// //     }
// //
// //     // اگر هیچ آیتمی وجود نداشت، پیام خالی نشون بده
// //     if (items.isEmpty) {
// //       items.add(const _EmptyState());
// //     }
// //
// //     // فوتر همیشه در انتها
// //     items.add(const BottomLayout());
// //
// //     return items;
// //   }
// //   // List<Widget> _buildBodyItems(ProfileModel profile) {
// //   //   List<Widget> items = [];
// //   //
// //   //   // هدر پروفایل
// //   //   final hasHeaderInfo = (profile.fullname != null && profile.fullname!.isNotEmpty) ||
// //   //       (profile.bio != null && profile.bio!.isNotEmpty) ||
// //   //       (profile.phone != null && profile.phone!.isNotEmpty) ||
// //   //       (profile.logo_url != null && profile.logo_url!.isNotEmpty);
// //   //
// //   //   if (hasHeaderInfo) {
// //   //     items.add(_ProfileHeader(profile: profile));
// //   //   }
// //   //
// //   //   // ✅ بخش page_type - قبل از شماره کارت
// //   //   if (profile.page_type != null && profile.page_type!.isNotEmpty) {
// //   //     // فیلتر کردن Empty
// //   //     final filteredTypes = profile.page_type!
// //   //         .where((type) => type != PageType.empty)
// //   //         .toList();
// //   //
// //   //     if (filteredTypes.isNotEmpty) {
// //   //       items.add(_PageTypeSection(pageTypes: filteredTypes));
// //   //     }
// //   //   }
// //   //
// //   //   // شماره کارت
// //   //   if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
// //   //     items.add(_BankCardsSection(cards: profile.bank_cards!));
// //   //   }
// //   //
// //   //   // لینک‌ها
// //   //   final hasLinks = profile.links != null &&
// //   //       ((profile.links!.social ?? []).isNotEmpty ||
// //   //           (profile.links!.audio ?? []).isNotEmpty ||
// //   //           (profile.links!.video ?? []).isNotEmpty ||
// //   //           (profile.links!.messenger ?? []).isNotEmpty);
// //   //
// //   //   if (hasLinks) {
// //   //     items.add(_AllLinksSection(
// //   //       social: profile.links!.social ?? [],
// //   //       audio: profile.links!.audio ?? [],
// //   //       video: profile.links!.video ?? [],
// //   //       messenger: profile.links!.messenger ?? [],
// //   //     ));
// //   //   }
// //   //
// //   //   // آدرس
// //   //   if (profile.address != null && profile.address!.isNotEmpty) {
// //   //     items.add(_LinksSection(
// //   //       title: 'آدرس',
// //   //       items: profile.address!,
// //   //       isGrey: true,
// //   //     ));
// //   //   }
// //   //
// //   //   // لینک‌های سفارشی
// //   //   if (profile.custom != null && profile.custom!.isNotEmpty) {
// //   //     items.add(_CustomLinksSection(items: profile.custom!));
// //   //   }
// //   //
// //   //   // اگر هیچ آیتمی وجود نداشت، پیام خالی نشون بده
// //   //   if (items.isEmpty) {
// //   //     items.add(const _EmptyState());
// //   //   }
// //   //
// //   //   // فوتر همیشه در انتها
// //   //   items.add(const BottomLayout());
// //   //
// //   //   return items;
// //   // }
// // //   List<Widget> _buildBodyItems(ProfileModel profile) {
// // //     List<Widget> items = [];
// // //
// // //     // هدر پروفایل
// // //     final hasHeaderInfo = (profile.fullname != null && profile.fullname!.isNotEmpty) ||
// // //         (profile.bio != null && profile.bio!.isNotEmpty) ||
// // //         (profile.phone != null && profile.phone!.isNotEmpty) ||
// // //         (profile.logo_url != null && profile.logo_url!.isNotEmpty);
// // //
// // //     if (hasHeaderInfo) {
// // //       items.add(_ProfileHeader(profile: profile));
// // //     }
// // //
// // //     // شماره کارت
// // //     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
// // //       items.add(_BankCardsSection(cards: profile.bank_cards!));
// // //     }
// // //
// // //     // لینک‌ها
// // // // به این (ساده‌تر و امن‌تر)
// // //     final hasLinks = profile.links != null &&
// // //         ((profile.links!.social ?? []).isNotEmpty ||
// // //             (profile.links!.audio ?? []).isNotEmpty ||
// // //             (profile.links!.video ?? []).isNotEmpty ||
// // //             (profile.links!.messenger ?? []).isNotEmpty);
// // //
// // //     if (hasLinks) {
// // //       items.add(_AllLinksSection(
// // //         social: profile.links!.social ?? [],
// // //         audio: profile.links!.audio ?? [],
// // //         video: profile.links!.video ?? [],
// // //         messenger: profile.links!.messenger ?? [],
// // //       ));
// // //     }
// // //
// // //     // آدرس
// // //     if (profile.address != null && profile.address!.isNotEmpty) {
// // //       items.add(_LinksSection(
// // //         title: 'آدرس',
// // //         items: profile.address!,
// // //         isGrey: true,
// // //       ));
// // //     }
// // //
// // //     // لینک‌های سفارشی
// // //     if (profile.custom != null && profile.custom!.isNotEmpty) {
// // //       items.add(_CustomLinksSection(items: profile.custom!));
// // //     }
// // //
// // //     // اگر هیچ آیتمی وجود نداشت، پیام خالی نشون بده
// // //     if (items.isEmpty) {
// // //       items.add(const _EmptyState());
// // //     }
// // //
// // //     // فوتر همیشه در انتها
// // //     items.add(const BottomLayout());
// // //
// // //     return items;
// // //   }
// //   List<_ToolbarItem> _generateToolbarItem(ProfileModel profile) {
// //     List<_ToolbarItem> items = [];
// //     int index = 0;
// //
// //     // اطلاعات من - همیشه
// //     items.add(_ToolbarItem(text: 'اطلاعات من', onTap: () => _changeToIndex(index)));
// //     index++;
// //
// //     // بخش page_type
// //     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
// //       final filteredTypes = profile.page_type!
// //           .where((type) => type != PageType.empty)
// //           .toList();
// //
// //       if (filteredTypes.isNotEmpty) {
// //         items.add(_ToolbarItem(text: 'نوع صفحه', onTap: () => _changeToIndex(index)));
// //         index++;
// //       }
// //     }
// //
// //     // شماره کارت
// //     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
// //       items.add(_ToolbarItem(text: 'شماره کارت', onTap: () => _changeToIndex(index)));
// //       index++;
// //     }
// //
// //     // ارتباط با من
// //     final hasLinks = profile.links != null &&
// //         ((profile.links!.social != null && profile.links!.social!.isNotEmpty) ||
// //             (profile.links!.audio != null && profile.links!.audio!.isNotEmpty) ||
// //             (profile.links!.video != null && profile.links!.video!.isNotEmpty) ||
// //             (profile.links!.messenger != null && profile.links!.messenger!.isNotEmpty));
// //
// //     if (hasLinks) {
// //       items.add(_ToolbarItem(text: 'ارتباط با من', onTap: () => _changeToIndex(index)));
// //       index++;
// //     }
// //
// //     // آدرس
// //     if (profile.address != null && profile.address!.isNotEmpty) {
// //       items.add(_ToolbarItem(text: 'آدرس', onTap: () => _changeToIndex(index)));
// //       index++;
// //     }
// //
// //     // لینک‌های سفارشی
// //     if (profile.custom != null && profile.custom!.isNotEmpty) {
// //       items.add(_ToolbarItem(text: 'لینک‌های سفارشی', onTap: () => _changeToIndex(index)));
// //       index++;
// //     }
// //
// //     return items;
// //   }
// // //   List<_ToolbarItem> _generateToolbarItem(ProfileModel profile) {
// // //     List<_ToolbarItem> items = [];
// // //     int index = 0;
// // //
// // //     // اطلاعات من - همیشه
// // //     items.add(_ToolbarItem(text: 'اطلاعات من', onTap: () => _changeToIndex(index)));
// // //     index++;
// // //
// // //     // ✅ بخش page_type
// // //     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
// // //       final filteredTypes = profile.page_type!
// // //           .where((type) => type != PageType.empty)
// // //           .toList();
// // //
// // //       if (filteredTypes.isNotEmpty) {
// // //         items.add(_ToolbarItem(text: 'نوع صفحه', onTap: () => _changeToIndex(index)));
// // //         index++;
// // //       }
// // //     }
// // //
// // //     // شماره کارت
// // //     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
// // //       items.add(_ToolbarItem(text: 'شماره کارت', onTap: () => _changeToIndex(index)));
// // //       index++;
// // //     }
// // //
// // //     // ارتباط با من
// // //     final hasLinks = profile.links != null &&
// // //         ((profile.links!.social != null && profile.links!.social!.isNotEmpty) ||
// // //             (profile.links!.audio != null && profile.links!.audio!.isNotEmpty) ||
// // //             (profile.links!.video != null && profile.links!.video!.isNotEmpty) ||
// // //             (profile.links!.messenger != null && profile.links!.messenger!.isNotEmpty));
// // //
// // //     if (hasLinks) {
// // //       items.add(_ToolbarItem(text: 'ارتباط با من', onTap: () => _changeToIndex(index)));
// // //       index++;
// // //     }
// // //
// // //     // آدرس
// // //     if (profile.address != null && profile.address!.isNotEmpty) {
// // //       items.add(_ToolbarItem(text: 'آدرس', onTap: () => _changeToIndex(index)));
// // //       index++;
// // //     }
// // //
// // //     // لینک‌های سفارشی
// // //     if (profile.custom != null && profile.custom!.isNotEmpty) {
// // //       items.add(_ToolbarItem(text: 'لینک‌های سفارشی', onTap: () => _changeToIndex(index)));
// // //       index++;
// // //     }
// // //
// // //     return items;
// // //   }
// //   // List<_ToolbarItem> _generateToolbarItem(ProfileModel profile) {
// //   //   List<_ToolbarItem> items = [];
// //   //   int index = 0;
// //   //
// //   //   // اطلاعات من - همیشه
// //   //   items.add(_ToolbarItem(text: 'اطلاعات من', onTap: () => _changeToIndex(index)));
// //   //   index++;
// //   //
// //   //   // شماره کارت
// //   //   if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
// //   //     items.add(_ToolbarItem(text: 'شماره کارت', onTap: () => _changeToIndex(index)));
// //   //     index++;
// //   //   }
// //   //
// //   //   // ارتباط با من
// //   //   final hasLinks = profile.links != null &&
// //   //       ((profile.links!.social != null && profile.links!.social!.isNotEmpty) ||
// //   //           (profile.links!.audio != null && profile.links!.audio!.isNotEmpty) ||
// //   //           (profile.links!.video != null && profile.links!.video!.isNotEmpty) ||
// //   //           (profile.links!.messenger != null && profile.links!.messenger!.isNotEmpty));
// //   //
// //   //   if (hasLinks) {
// //   //     items.add(_ToolbarItem(text: 'ارتباط با من', onTap: () => _changeToIndex(index)));
// //   //     index++;
// //   //   }
// //   //
// //   //   // آدرس
// //   //   if (profile.address != null && profile.address!.isNotEmpty) {
// //   //     items.add(_ToolbarItem(text: 'آدرس', onTap: () => _changeToIndex(index)));
// //   //     index++;
// //   //   }
// //   //
// //   //   // لینک‌های سفارشی
// //   //   if (profile.custom != null && profile.custom!.isNotEmpty) {
// //   //     items.add(_ToolbarItem(text: 'لینک‌های سفارشی', onTap: () => _changeToIndex(index)));
// //   //     index++;
// //   //   }
// //   //
// //   //   return items;
// //   // }
// //
// //   void _changeToIndex(int i) {
// //     _itemScrollController.scrollTo(
// //       index: i,
// //       duration: const Duration(milliseconds: 300),
// //     );
// //   }
// // }
// //
// // // ===== وضعیت خالی =====
// // class _EmptyState extends StatelessWidget {
// //   const _EmptyState();
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return SizedBox(
// //       height: MediaQuery.of(context).size.height * 0.6,
// //       child: const Center(
// //         child: Padding(
// //           padding: EdgeInsets.all(32.0),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               Icon(Icons.info_outline, size: 64, color: Colors.grey),
// //               SizedBox(height: 16),
// //               Text(
// //                 'هیچ اطلاعاتی برای نمایش وجود ندارد',
// //                 style: TextStyle(fontSize: 16, color: Colors.grey),
// //                 textAlign: TextAlign.center,
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// //
// //
// // class _ProfileHeader extends StatelessWidget {
// //   final ProfileModel profile;
// //
// //   const _ProfileHeader({required this.profile});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return HomeBackground(
// //       child: ResponsiveRowColumn(
// //         columnMainAxisAlignment: MainAxisAlignment.center,
// //         columnSpacing: 32,
// //         rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         layout: context.isDisplayLargeThanTablet
// //             ? ResponsiveRowColumnType.ROW
// //             : ResponsiveRowColumnType.COLUMN,
// //         children: [
// //           ResponsiveRowColumnItem(
// //             rowFlex: 4,
// //             columnOrder: 1,
// //             child: _rightLayout(context),
// //           ),
// //           ResponsiveRowColumnItem(
// //             rowFlex: 5,
// //             columnOrder: 2,
// //             child: _leftLayout(context),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _rightLayout(BuildContext context) {
// //     final logoUrl = profile.logo_url ?? '';
// //     if (logoUrl.isEmpty) return const SizedBox.shrink();
// //
// //     // ✅ بررسی وضعیت change_logo_color
// //     final shouldChangeColor = profile.change_logo_color ?? false;
// //
// //     return ConstrainedBox(
// //       constraints: BoxConstraints(
// //         maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
// //       ),
// //       child: ImageLoader(
// //         logoUrl,
// //         height: context.isDisplayLargeThanTablet ? 340 : 280,
// //         width: context.isDisplayLargeThanTablet ? 340 : 280,
// //         fit: BoxFit.cover,
// //         useLoading: true,
// //         // ✅ تنظیمات تغییر رنگ بر اساس تم
// //         changeColorByTheme: shouldChangeColor,
// //         lightModeColor: Colors.black,
// //         darkModeColor: Colors.white,
// //         // اگر change_logo_color false باشد، color مقدار پیش‌فرض null می‌ماند
// //         // و تصویر بدون تغییر رنگ نمایش داده می‌شود
// //       ),
// //     );
// //   }
// //
// //   Widget _leftLayout(BuildContext context) {
// //     final fullname = profile.fullname ?? '';
// //     final bio = profile.bio ?? '';
// //     final phone = profile.phone ?? '';
// //
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.end,
// //       children: [
// //         if (fullname.isNotEmpty)
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.end,
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               Lottie.asset('assets/lottie/lo_hello.json', width: 70),
// //               Text(
// //                 fullname,
// //                 style: context.displaySmall?.copyWith(
// //                   fontWeight: FontWeight.w900,
// //                 ),
// //                 textScaleFactor: context.titleScaleFactor,
// //               ),
// //             ],
// //           ),
// //         if (fullname.isNotEmpty) GapConstant.h16,
// //         if (bio.isNotEmpty)
// //           Text(
// //             textAlign: TextAlign.end,
// //             bio,
// //             style: context.bodyMedium,
// //           ),
// //         if (bio.isNotEmpty) GapConstant.h16,
// //         if (phone.isNotEmpty)
// //           Text(
// //             textAlign: TextAlign.end,
// //             phone,
// //             style: context.bodyMedium,
// //           ),
// //         if (phone.isNotEmpty) GapConstant.h16,
// //         if (phone.isNotEmpty)
// //           _buttonConnect(context),
// //       ],
// //     );
// //   }
// //
// //   Widget _buttonConnect(BuildContext context) {
// //     final colorScheme = Theme.of(context).colorScheme;
// //     final isDark = context.isDarkMode;
// //
// //     final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
// //     final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
// //
// //     return SizedBox(
// //       height: 56,
// //       width: 190,
// //       child: ElevatedButton(
// //         style: ElevatedButton.styleFrom(
// //           elevation: 0,
// //           backgroundColor: buttonColor,
// //           foregroundColor: isDark ? Colors.white : Colors.black87,
// //           overlayColor: Colors.transparent,
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //             side: BorderSide(
// //               color: borderColor,
// //               width: 0.5,
// //             ),
// //           ),
// //         ),
// //         onPressed: () {
// //           // action
// //         },
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(
// //               Icons.person_add_alt_1,
// //               size: 20,
// //               color: isDark ? Colors.white : Colors.black87,
// //             ),
// //             GapConstant.w8,
// //             Text(
// //               'ذخیره در مخاطبین',
// //               style: context.bodyMedium?.copyWith(
// //                 color: isDark ? Colors.white : Colors.black87,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// // }
// // // ===== هدر پروفایل =====
// // // class _ProfileHeader extends StatelessWidget {
// // //   final ProfileModel profile;
// // //
// // //   const _ProfileHeader({required this.profile});
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return HomeBackground(
// // //       child: ResponsiveRowColumn(
// // //         columnMainAxisAlignment: MainAxisAlignment.center,
// // //         columnSpacing: 32,
// // //         rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //         layout: context.isDisplayLargeThanTablet
// // //             ? ResponsiveRowColumnType.ROW
// // //             : ResponsiveRowColumnType.COLUMN,
// // //         children: [
// // //           ResponsiveRowColumnItem(
// // //             rowFlex: 4,
// // //             columnOrder: 1,
// // //             child: _rightLayout(context),
// // //           ),
// // //           ResponsiveRowColumnItem(
// // //             rowFlex: 5,
// // //             columnOrder: 2,
// // //             child: _leftLayout(context),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _rightLayout(BuildContext context) {
// // //     final logoUrl = profile.logo_url ?? '';
// // //     if (logoUrl.isEmpty) return const SizedBox.shrink();
// // //
// // //     return ConstrainedBox(
// // //       constraints: BoxConstraints(
// // //         maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
// // //       ),
// // //       child: ImageLoader(
// // //         logoUrl,
// // //         height: context.isDisplayLargeThanTablet ? 340 : 280,
// // //         color: context.isDarkMode ? Colors.white : Colors.black,
// // //         fit: BoxFit.cover,
// // //         useLoading: true,
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _leftLayout(BuildContext context) {
// // //     final fullname = profile.fullname ?? '';
// // //     final bio = profile.bio ?? '';
// // //     final phone = profile.phone ?? '';
// // //
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.end,
// // //       children: [
// // //         if (fullname.isNotEmpty)
// // //           Row(
// // //             mainAxisAlignment: MainAxisAlignment.end,
// // //             crossAxisAlignment: CrossAxisAlignment.end,
// // //             children: [
// // //               Lottie.asset('assets/lottie/lo_hello.json', width: 70),
// // //               Text(
// // //                 fullname,
// // //                 style: context.displaySmall?.copyWith(
// // //                   fontWeight: FontWeight.w900,
// // //                 ),
// // //                 textScaleFactor: context.titleScaleFactor,
// // //               ),
// // //             ],
// // //           ),
// // //         if (fullname.isNotEmpty) GapConstant.h16,
// // //         if (bio.isNotEmpty)
// // //           Text(
// // //             textAlign: TextAlign.end,
// // //             bio,
// // //             style: context.bodyMedium,
// // //           ),
// // //         if (bio.isNotEmpty) GapConstant.h16,
// // //         if (phone.isNotEmpty)
// // //           Text(
// // //             textAlign: TextAlign.end,
// // //             phone,
// // //             style: context.bodyMedium,
// // //           ),
// // //         if (phone.isNotEmpty) GapConstant.h16,
// // //         if (phone.isNotEmpty)
// // //           _buttonConnect(context),
// // //       ],
// // //     );
// // //   }
// //
// //   // Widget _buttonConnect(BuildContext context) {
// //   //   final colorScheme = Theme.of(context).colorScheme;
// //   //   final isDark = context.isDarkMode;
// //   //
// //   //   final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
// //   //   final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
// //   //
// //   //   return SizedBox(
// //   //     height: 56,
// //   //     width: 190,
// //   //     child: ElevatedButton(
// //   //       style: ElevatedButton.styleFrom(
// //   //         elevation: 0,
// //   //         backgroundColor: buttonColor,
// //   //         foregroundColor: isDark ? Colors.white : Colors.black87,
// //   //         overlayColor: Colors.transparent,
// //   //         shape: RoundedRectangleBorder(
// //   //           borderRadius: BorderRadius.circular(12),
// //   //           side: BorderSide(
// //   //             color: borderColor,
// //   //             width: 0.5,
// //   //           ),
// //   //         ),
// //   //       ),
// //   //       onPressed: () {
// //   //         // action
// //   //       },
// //   //       child: Row(
// //   //         mainAxisAlignment: MainAxisAlignment.center,
// //   //         children: [
// //   //           Icon(
// //   //             Icons.person_add_alt_1,
// //   //             size: 20,
// //   //             color: isDark ? Colors.white : Colors.black87,
// //   //           ),
// //   //           GapConstant.w8,
// //   //           Text(
// //   //             'ذخیره در مخاطبین',
// //   //             style: context.bodyMedium?.copyWith(
// //   //               color: isDark ? Colors.white : Colors.black87,
// //   //             ),
// //   //           ),
// //   //         ],
// //   //       ),
// //   //     ),
// //   //   );
// //   // }
// // // }
// //
// //
// // class _AllLinksSection extends StatelessWidget {
// //   final List<ProfileLinkModel> social;
// //   final List<ProfileLinkModel> audio;
// //   final List<ProfileLinkModel> video;
// //   final List<ProfileLinkModel> messenger;
// //   final bool isGrey; // ✅ پارامتر جدید
// //
// //   const _AllLinksSection({
// //     required this.social,
// //     required this.audio,
// //     required this.video,
// //     required this.messenger,
// //     this.isGrey = false,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final allLinks = [
// //       ...social,
// //       ...audio,
// //       ...video,
// //       ...messenger,
// //     ];
// //
// //     if (allLinks.isEmpty) return const SizedBox.shrink();
// //
// //     return HomeBackground(
// //       isGrey: isGrey, // ✅ استفاده از isGrey
// //       child: Column(
// //         children: [
// //           const ChipWidget(text: 'ارتباط با من'),
// //           GapConstant.h56,
// //           Wrap(
// //             alignment: WrapAlignment.center,
// //             runSpacing: 32,
// //             spacing: context.isDisplayLargeThanTablet ? 64 : 32,
// //             children: allLinks.map((link) => _LinkItem(link: link)).toList(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// // // ===== بخش لینک‌ها =====
// // // class _AllLinksSection extends StatelessWidget {
// // //   final List<ProfileLinkModel> social;
// // //   final List<ProfileLinkModel> audio;
// // //   final List<ProfileLinkModel> video;
// // //   final List<ProfileLinkModel> messenger;
// // //
// // //   const _AllLinksSection({
// // //     required this.social,
// // //     required this.audio,
// // //     required this.video,
// // //     required this.messenger,
// // //   });
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final allLinks = [
// // //       ...social,
// // //       ...audio,
// // //       ...video,
// // //       ...messenger,
// // //     ];
// // //
// // //     if (allLinks.isEmpty) return const SizedBox.shrink();
// // //
// // //     return HomeBackground(
// // //       isGrey: false,
// // //       child: Column(
// // //         children: [
// // //           const ChipWidget(text: 'ارتباط با من'),
// // //           GapConstant.h56,
// // //           Wrap(
// // //             alignment: WrapAlignment.center,
// // //             runSpacing: 32,
// // //             spacing: context.isDisplayLargeThanTablet ? 64 : 32,
// // //             children: allLinks.map((link) => _LinkItem(link: link)).toList(),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// //
// // // ===== دراور =====
// // class _ProfileDrawer extends StatelessWidget {
// //   final List<_ToolbarItem> items;
// //
// //   const _ProfileDrawer({required this.items});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Drawer(
// //       child: Column(
// //         children: [
// //           GapConstant.h16,
// //           ...items
// //               .map(
// //                 (e) => ListTile(
// //               title: Text(e.text),
// //               onTap: () => _onItemClicked(e, context),
// //             ),
// //           )
// //               .toList(),
// //           GapConstant.h8,
// //           const Divider(thickness: 0.4),
// //           GapConstant.h8,
// //           _switchTheme(context),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   void _onItemClicked(_ToolbarItem e, BuildContext context) {
// //     Scaffold.of(context).closeEndDrawer();
// //     e.onTap?.call();
// //   }
// //
// //   Widget _switchTheme(BuildContext context) {
// //     return ListTile(
// //       title: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           Text('تغییر تم', style: context.bodyLarge),
// //           const DarkModeWidget(),
// //         ],
// //       ),
// //       onTap: () {
// //         context.setDarkOrLight();
// //       },
// //     );
// //   }
// // }
// //
// // class _ToolbarItem {
// //   final String text;
// //   final GestureTapCallback? onTap;
// //
// //   _ToolbarItem({required this.text, this.onTap});
// // }
// //
// // class _BankCardsSection extends StatelessWidget {
// //   final List<BankCardModel> cards;
// //   final bool isGrey; // ✅ پارامتر جدید
// //
// //   const _BankCardsSection({
// //     required this.cards,
// //     this.isGrey = false,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     if (cards.isEmpty) return const SizedBox.shrink();
// //
// //     return HomeBackground(
// //       isGrey: isGrey, // ✅ استفاده از isGrey
// //       child: Column(
// //         children: [
// //           const ChipWidget(text: 'شماره کارت'),
// //           GapConstant.h56,
// //           _listCards(context),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _listCards(BuildContext context) {
// //     return Wrap(
// //       alignment: WrapAlignment.center,
// //       runSpacing: 24,
// //       spacing: 24,
// //       children: cards.map((card) => _BankCardItem(card: card)).toList(),
// //     );
// //   }
// // }
// // // ===== سکشن بانک‌ها =====
// // // class _BankCardsSection extends StatelessWidget {
// // //   final List<BankCardModel> cards;
// // //
// // //   const _BankCardsSection({required this.cards});
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     if (cards.isEmpty) return const SizedBox.shrink();
// // //
// // //     return HomeBackground(
// // //       isGrey: true,
// // //       child: Column(
// // //         children: [
// // //           const ChipWidget(text: 'شماره کارت'),
// // //           GapConstant.h56,
// // //           _listCards(context),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _listCards(BuildContext context) {
// // //     return Wrap(
// // //       alignment: WrapAlignment.center,
// // //       runSpacing: 24,
// // //       spacing: 24,
// // //       children: cards.map((card) => _BankCardItem(card: card)).toList(),
// // //     );
// // //   }
// // // }
// //
// // class _BankCardItem extends StatelessWidget {
// //   final BankCardModel card;
// //
// //   const _BankCardItem({required this.card});
// //
// //   void _copyToClipboard(BuildContext context, String text, String label) {
// //     if (text.isEmpty) return;
// //     Clipboard.setData(ClipboardData(text: text));
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Text('$label کپی شد!'),
// //         duration: const Duration(seconds: 2),
// //       ),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final isDark = context.isDarkMode;
// //     final cardNumber = card.card_number ?? '';
// //     final shabaNumber = card.shaba_number ?? '';
// //     final nameFa = card.name_fa ?? '';
// //     final fullname = card.fullname ?? '';
// //
// //     return ConstrainedBox(
// //       constraints: const BoxConstraints(maxWidth: 390),
// //       child: Container(
// //         decoration: BoxDecoration(
// //           color: Theme.of(context).colorScheme.onInverseSurface,
// //           borderRadius: BorderRadius.circular(16),
// //           border: Border.all(
// //             color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
// //             width: 0.4,
// //           ),
// //           boxShadow: [
// //             BoxShadow(
// //               color: isDark
// //                   ? Colors.black.withOpacity(0.3)
// //                   : Colors.grey.withOpacity(0.5),
// //               blurRadius: 8,
// //               offset: const Offset(0, 4),
// //               spreadRadius: 2,
// //             ),
// //           ],
// //         ),
// //         padding: const EdgeInsets.all(12),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             if (card.icon_url != null && card.icon_url!.isNotEmpty)
// //               ClipRRect(
// //                 borderRadius: BorderRadius.circular(12),
// //                 child: Image.network(
// //                   card.icon_url!,
// //                   width: 42,
// //                   height: 42,
// //                   errorBuilder: (context, error, stackTrace) {
// //                     return Container(
// //                       width: 32,
// //                       height: 32,
// //                       color: Colors.grey.shade300,
// //                       child: const Icon(
// //                         Icons.credit_card,
// //                         size: 20,
// //                         color: Colors.grey,
// //                       ),
// //                     );
// //                   },
// //                 ),
// //               ),
// //             if (card.icon_url != null && card.icon_url!.isNotEmpty)
// //               GapConstant.h28,
// //             if (cardNumber.isNotEmpty)
// //               Row(
// //                 children: [
// //                   IconButton(
// //                     onPressed: () =>
// //                         _copyToClipboard(context, cardNumber, 'شماره کارت'),
// //                     icon: const Icon(Icons.copy, size: 20),
// //                     tooltip: 'کپی شماره کارت',
// //                     constraints: const BoxConstraints(),
// //                     padding: const EdgeInsets.all(4),
// //                   ),
// //                   GapConstant.w8,
// //                   Expanded(
// //                     child: Text(
// //                       cardNumber,
// //                       style: context.titleLarge,
// //                       textScaleFactor: context.titleScaleFactor,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             if (cardNumber.isNotEmpty) GapConstant.h16,
// //             if (cardNumber.isNotEmpty)
// //               Container(color: Colors.grey.shade600, width: 120, height: 2),
// //             if (cardNumber.isNotEmpty) GapConstant.h16,
// //             if (shabaNumber.isNotEmpty)
// //               Row(
// //                 children: [
// //                   IconButton(
// //                     onPressed: () =>
// //                         _copyToClipboard(context, shabaNumber, 'شماره شبا'),
// //                     icon: const Icon(Icons.copy, size: 20),
// //                     tooltip: 'کپی شماره شبا',
// //                     constraints: const BoxConstraints(),
// //                     padding: const EdgeInsets.all(4),
// //                   ),
// //                   GapConstant.w8,
// //                   Expanded(child: Text(shabaNumber)),
// //                 ],
// //               ),
// //             if (shabaNumber.isNotEmpty) GapConstant.h8,
// //             if (nameFa.isNotEmpty || fullname.isNotEmpty)
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   if (nameFa.isNotEmpty)
// //                     Text(
// //                       nameFa,
// //                       style: context.bodyMedium?.copyWith(
// //                         fontWeight: FontWeight.w500,
// //                       ),
// //                     ),
// //                   if (fullname.isNotEmpty)
// //                     Text(
// //                       fullname,
// //                       style: context.bodySmall,
// //                       textAlign: TextAlign.end,
// //                     ),
// //                 ],
// //               ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // class _LinksSection extends StatelessWidget {
// //   final String title;
// //   final List<ProfileLinkModel> items;
// //   final bool isGrey; // ✅ پارامتر جدید (حذف isGrey قبلی)
// //
// //   const _LinksSection({
// //     required this.title,
// //     required this.items,
// //     this.isGrey = false,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) return const SizedBox.shrink();
// //
// //     return HomeBackground(
// //       isGrey: isGrey, // ✅ استفاده از isGrey
// //       child: Column(
// //         children: [
// //           ChipWidget(text: title),
// //           GapConstant.h56,
// //           Wrap(
// //             alignment: WrapAlignment.center,
// //             runSpacing: 32,
// //             spacing: context.isDisplayLargeThanTablet ? 64 : 32,
// //             children: items.map((link) => _LinkItem(link: link)).toList(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// // // ===== سکشن لینک‌ها =====
// // // class _LinksSection extends StatelessWidget {
// // //   final String title;
// // //   final List<ProfileLinkModel> items;
// // //   final bool isGrey;
// // //
// // //   const _LinksSection({
// // //     required this.title,
// // //     required this.items,
// // //     required this.isGrey,
// // //   });
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     if (items.isEmpty) return const SizedBox.shrink();
// // //
// // //     return HomeBackground(
// // //       isGrey: isGrey,
// // //       child: Column(
// // //         children: [
// // //           ChipWidget(text: title),
// // //           GapConstant.h56,
// // //           Wrap(
// // //             alignment: WrapAlignment.center,
// // //             runSpacing: 32,
// // //             spacing: context.isDisplayLargeThanTablet ? 64 : 32,
// // //             children: items.map((link) => _LinkItem(link: link)).toList(),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// //
// // class _LinkItem extends StatelessWidget {
// //   final ProfileLinkModel link;
// //
// //   const _LinkItem({required this.link});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     const double tabletSize = 84;
// //     const double phoneSize = 64;
// //     const double borderRadius = 16;
// //     final isDark = context.isDarkMode;
// //
// //     final iconUrl = link.icon_url ?? '';
// //     final nameFa = link.name_fa ?? '';
// //     final linkUrl = link.link_url ?? '';
// //
// //     return GestureDetector(
// //       onTap: () {
// //         if (linkUrl.isNotEmpty) {
// //           LaunchUtil.launchWeb(linkUrl);
// //         }
// //       },
// //       child: Column(
// //         children: [
// //           if (iconUrl.isNotEmpty)
// //             Container(
// //               decoration: BoxDecoration(
// //                 borderRadius: BorderRadius.circular(borderRadius),
// //                 boxShadow: [
// //                   BoxShadow(
// //                     color: isDark
// //                         ? Colors.black.withOpacity(0.3)
// //                         : Colors.grey.withOpacity(0.2),
// //                     blurRadius: 8,
// //                     offset: const Offset(0, 4),
// //                     spreadRadius: 2,
// //                   ),
// //                 ],
// //               ),
// //               child: ClipRRect(
// //                 borderRadius: BorderRadius.circular(borderRadius),
// //                 child: ImageLoader(
// //                   iconUrl,
// //                   width: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
// //                   height: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
// //                 ),
// //               ),
// //             ),
// //           if (iconUrl.isNotEmpty) GapConstant.h16,
// //           if (nameFa.isNotEmpty)
// //             Text(
// //               nameFa,
// //               style: context.bodyMedium,
// //               textAlign: TextAlign.center,
// //               textScaleFactor: context.titleScaleFactor,
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// //
// // class _CustomLinksSection extends StatelessWidget {
// //   final List<ProfileLinkModel> items;
// //   final bool isGrey; // ✅ پارامتر جدید
// //
// //   const _CustomLinksSection({
// //     required this.items,
// //     this.isGrey = false,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     if (items.isEmpty) return const SizedBox.shrink();
// //
// //     return HomeBackground(
// //       isGrey: isGrey, // ✅ استفاده از isGrey
// //       child: Column(
// //         children: [
// //           const ChipWidget(text: 'لینک‌های سفارشی'),
// //           GapConstant.h56,
// //           _listCustomLinks(context),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _listCustomLinks(BuildContext context) {
// //     return Wrap(
// //       alignment: WrapAlignment.center,
// //       runSpacing: 24,
// //       spacing: 24,
// //       children: items.map((link) => _CustomLinkItem(link: link)).toList(),
// //     );
// //   }
// // }
// // // ===== سکشن لینک‌های سفارشی =====
// // // class _CustomLinksSection extends StatelessWidget {
// // //   final List<ProfileLinkModel> items;
// // //
// // //   const _CustomLinksSection({required this.items});
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     if (items.isEmpty) return const SizedBox.shrink();
// // //
// // //     return HomeBackground(
// // //       isGrey: false,
// // //       child: Column(
// // //         children: [
// // //           const ChipWidget(text: 'لینک‌های سفارشی'),
// // //           GapConstant.h56,
// // //           _listCustomLinks(context),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _listCustomLinks(BuildContext context) {
// // //     return Wrap(
// // //       alignment: WrapAlignment.center,
// // //       runSpacing: 24,
// // //       spacing: 24,
// // //       children: items.map((link) => _CustomLinkItem(link: link)).toList(),
// // //     );
// // //   }
// // // }
// //
// // class _CustomLinkItem extends StatelessWidget {
// //   final ProfileLinkModel link;
// //
// //   const _CustomLinkItem({required this.link});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final isDark = context.isDarkMode;
// //     final nameFa = link.name_fa ?? '';
// //     final iconUrl = link.icon_url ?? '';
// //     final linkUrl = link.link_url ?? '';
// //
// //     String displayText = nameFa;
// //     if (displayText.length > 100) {
// //       displayText = displayText.substring(0, 100);
// //     }
// //
// //     return InkWell(
// //       onTap: () {
// //         if (linkUrl.isNotEmpty) {
// //           LaunchUtil.launchWeb(linkUrl);
// //         }
// //       },
// //       borderRadius: BorderRadius.circular(16),
// //       child: ConstrainedBox(
// //         constraints: const BoxConstraints(maxWidth: 390, minHeight: 100),
// //         child: Container(
// //           decoration: BoxDecoration(
// //             color: Theme.of(context).colorScheme.onInverseSurface,
// //             borderRadius: BorderRadius.circular(16),
// //             border: Border.all(
// //               color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
// //               width: 0.4,
// //             ),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: isDark
// //                     ? Colors.black.withOpacity(0.3)
// //                     : Colors.grey.withOpacity(0.5),
// //                 blurRadius: 8,
// //                 offset: const Offset(0, 4),
// //                 spreadRadius: 2,
// //               ),
// //             ],
// //           ),
// //           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
// //           child: Row(
// //             mainAxisAlignment: MainAxisAlignment.end,
// //             crossAxisAlignment: CrossAxisAlignment.center,
// //             children: [
// //               if (displayText.isNotEmpty)
// //                 Flexible(
// //                   child: Text(
// //                     displayText,
// //                     style: context.titleMedium?.copyWith(
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                     textScaleFactor: context.titleScaleFactor,
// //                     maxLines: 10,
// //                     overflow: TextOverflow.visible,
// //                     textAlign: TextAlign.end,
// //                   ),
// //                 ),
// //               if (displayText.isNotEmpty) GapConstant.w16,
// //               if (iconUrl.isNotEmpty)
// //                 ClipRRect(
// //                   borderRadius: BorderRadius.circular(12),
// //                   child: Image.network(
// //                     iconUrl,
// //                     width: 90,
// //                     height: 90,
// //                     errorBuilder: (context, error, stackTrace) {
// //                       return Container(
// //                         width: 90,
// //                         height: 90,
// //                         color: Colors.grey.shade300,
// //                         child: const Icon(
// //                           Icons.link,
// //                           size: 24,
// //                           color: Colors.grey,
// //                         ),
// //                       );
// //                     },
// //                   ),
// //                 ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // // ===== فوتر =====
// // class BottomLayout extends StatelessWidget {
// //   const BottomLayout({super.key});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final isDark = context.isDarkMode;
// //
// //     return Container(
// //       padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
// //       color: Theme.of(context).colorScheme.background,
// //       child: Center(
// //         child: MarkdownBody(
// //           data:
// //           'Created with ❤️ by [heydarlouam](https://heydarlouam.ir/) ©TmGroup 2026',
// //           onTapLink: (text, href, title) {
// //             LaunchUtil.launchWeb(href);
// //           },
// //           styleSheet: MarkdownStyleSheet(
// //             textAlign: WrapAlignment.center,
// //             p: TextStyle(
// //               color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
// //               fontSize: 14,
// //             ),
// //             a: TextStyle(
// //               color: isDark ? Colors.lightBlueAccent : Theme.of(context).primaryColor,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // // ===== سکشن Page Type =====
// // class _PageTypeSection extends StatelessWidget {
// //   final List<PageType> pageTypes;
// //   final bool isGrey; // ✅ پارامتر جدید
// //
// //   const _PageTypeSection({
// //     required this.pageTypes,
// //     this.isGrey = false,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     if (pageTypes.isEmpty) return const SizedBox.shrink();
// //
// //     final List<String> typeNames = pageTypes.map((type) {
// //       switch(type) {
// //         case PageType.menu:
// //           return 'منو';
// //         case PageType.portfolio:
// //           return 'نمونه کارها';
// //         case PageType.empty:
// //           return '';
// //       }
// //     }).where((name) => name.isNotEmpty).toList();
// //
// //     if (typeNames.isEmpty) return const SizedBox.shrink();
// //
// //     return HomeBackground(
// //       isGrey: isGrey, // ✅ استفاده از isGrey
// //       child: Column(
// //         children: [
// //           const ChipWidget(text: 'نوع صفحه'),
// //           GapConstant.h56,
// //           Wrap(
// //             alignment: WrapAlignment.center,
// //             runSpacing: 24,
// //             spacing: 24,
// //             children: typeNames.map((name) => _PageTypeItem(name: name)).toList(),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// // // ===== سکشن Page Type =====
// // // class _PageTypeSection extends StatelessWidget {
// // //   final List<PageType> pageTypes;
// // //
// // //   const _PageTypeSection({required this.pageTypes});
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     if (pageTypes.isEmpty) return const SizedBox.shrink();
// // //
// // //     // تبدیل enum به لیست رشته‌ها برای نمایش
// // //     final List<String> typeNames = pageTypes.map((type) {
// // //       switch(type) {
// // //         case PageType.menu:
// // //           return 'منو';
// // //         case PageType.portfolio:
// // //           return 'نمونه کارها';
// // //         case PageType.empty:
// // //           return '';
// // //       }
// // //     }).where((name) => name.isNotEmpty).toList();
// // //
// // //     if (typeNames.isEmpty) return const SizedBox.shrink();
// // //
// // //     return HomeBackground(
// // //       isGrey: false,
// // //       child: Column(
// // //         children: [
// // //           const ChipWidget(text: 'نوع صفحه'),
// // //           GapConstant.h56,
// // //           _buildPageTypeItems(context, typeNames),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildPageTypeItems(BuildContext context, List<String> typeNames) {
// // //     return Wrap(
// // //       alignment: WrapAlignment.center,
// // //       runSpacing: 24,
// // //       spacing: 24,
// // //       children: typeNames.map((name) => _PageTypeItem(name: name)).toList(),
// // //     );
// // //   }
// // // }
// //
// // // ===== آیتم Page Type =====
// // class _PageTypeItem extends StatelessWidget {
// //   final String name;
// //
// //   const _PageTypeItem({required this.name});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final isDark = context.isDarkMode;
// //
// //     // انتخاب آیکون بر اساس نوع
// //     IconData getIcon() {
// //       if (name == 'منو') {
// //         return Icons.menu_book;
// //       } else if (name == 'نمونه کارها') {
// //         return Icons.work_outline;
// //       }
// //       return Icons.info_outline;
// //     }
// //
// //     return ConstrainedBox(
// //       constraints: const BoxConstraints(maxWidth: 390, minHeight: 100),
// //       child: Container(
// //         decoration: BoxDecoration(
// //           color: Theme.of(context).colorScheme.onInverseSurface,
// //           borderRadius: BorderRadius.circular(16),
// //           border: Border.all(
// //             color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
// //             width: 0.4,
// //           ),
// //           boxShadow: [
// //             BoxShadow(
// //               color: isDark
// //                   ? Colors.black.withOpacity(0.3)
// //                   : Colors.grey.withOpacity(0.5),
// //               blurRadius: 8,
// //               offset: const Offset(0, 4),
// //               spreadRadius: 2,
// //             ),
// //           ],
// //         ),
// //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.end,
// //           crossAxisAlignment: CrossAxisAlignment.center,
// //           children: [
// //             Flexible(
// //               child: Text(
// //                 name,
// //                 style: context.titleMedium?.copyWith(
// //                   fontWeight: FontWeight.w600,
// //                 ),
// //                 textScaleFactor: context.titleScaleFactor,
// //                 textAlign: TextAlign.end,
// //               ),
// //             ),
// //             GapConstant.w16,
// //             Icon(
// //               getIcon(),
// //               size: 42,
// //               color: isDark ? Colors.white : Colors.black87,
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
