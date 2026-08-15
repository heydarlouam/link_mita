//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:fluttericon/typicons_icons.dart';
// import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_event.dart';
//
// import '../../../../../../../config/util/date_utils.dart';
// import '../bloc/appointment_bloc.dart';
// import '../bloc/appointment_state.dart';
//
// class SearchAppointmentContent extends StatefulWidget {
//   final String profileId;
//   final ScrollController scrollController;
//
//   const SearchAppointmentContent({
//     required this.profileId,
//     required this.scrollController,
//   });
//
//   @override
//   State<SearchAppointmentContent> createState() =>
//       _SearchAppointmentContentState();
// }
//
// class _SearchAppointmentContentState
//     extends State<SearchAppointmentContent> {
//   final TextEditingController _phoneController = TextEditingController();
//
//   @override
//   void dispose() {
//     _phoneController.dispose();
//     super.dispose();
//   }
//
//   void _searchAppointments() {
//     final phone = _phoneController.text.trim();
//     if (phone.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('لطفاً شماره تلفن را وارد کنید'),
//           backgroundColor: Colors.orange,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//       return;
//     }
//     context.read<AppointmentBloc>().add(
//       SearchAppointments(
//         profileId: widget.profileId,
//         phone: phone,
//       ),
//     );
//   }
//
//   void _clearSearch() {
//     _phoneController.clear();
//     context.read<AppointmentBloc>().add(ClearSearchResults());
//   }
//
//   String _formatDateForDisplay(String dateString) {
//     try {
//       final parts = dateString.split('-');
//       if (parts.length == 3) {
//         final year = int.parse(parts[0]);
//         final month = int.parse(parts[1]);
//         final day = int.parse(parts[2]);
//         const monthNames = [
//           'فروردین',
//           'اردیبهشت',
//           'خرداد',
//           'تیر',
//           'مرداد',
//           'شهریور',
//           'مهر',
//           'آبان',
//           'آذر',
//           'دی',
//           'بهمن',
//           'اسفند'
//         ];
//         return '${day} ${monthNames[month - 1]} ${year}';
//       }
//       return dateString;
//     } catch (e) {
//       return dateString;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final textTheme = Theme.of(context).textTheme;
//     final Color textColor = isDark ? Colors.white : Colors.black87;
//     final Color hintColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
//     final Color borderColor = isDark ? Colors.grey[700]! : Colors.grey[300]!;
//     final Color backgroundColor = isDark ? Colors.grey[800]! : Colors.white;
//     final Color cardColor = isDark ? Colors.grey[850]! : Colors.white;
//
//     return BlocBuilder<AppointmentBloc, AppointmentState>(
//       builder: (context, state) {
//         final bool hasResults = state.searchResults.isNotEmpty;
//         final bool isSearching = state.isSearching;
//         final bool hasError = state.errorMessage != null;
//         final bool noResults = state.hasSearched && !isSearching && !hasResults && !hasError;
//
//         return Directionality(
//           textDirection: TextDirection.rtl,
//           child: CustomScrollView(
//             controller: widget.scrollController,
//             slivers: [
//               SliverPadding(
//                 padding: const EdgeInsets.all(20),
//                 sliver: SliverList(
//                   delegate: SliverChildListDelegate([
//                     const SizedBox(height: 20),
//                     Text(
//                       'جستجوی رزرو با شماره تلفن',
//                       style: textTheme.titleLarge?.copyWith(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: textColor,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'شماره تلفن خود را وارد کنید تا رزروهای شما نمایش داده شود',
//                       style: textTheme.bodyMedium?.copyWith(color: hintColor),
//                     ),
//                     const SizedBox(height: 20),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: _phoneController,
//                             keyboardType: TextInputType.phone,
//                             style: textTheme.bodyLarge?.copyWith(
//                               color: textColor,
//                               fontSize: 16,
//                             ),
//                             inputFormatters: [
//                               FilteringTextInputFormatter.allow(
//                                   RegExp(r'[0-9۰-۹]')),
//                               PhoneInputFormatter(),
//                               LengthLimitingTextInputFormatter(11),
//                             ],
//                             decoration: InputDecoration(
//                               hintText: 'مثال: 09123456789',
//                               hintStyle: textTheme.bodyMedium?.copyWith(
//                                 color: hintColor,
//                               ),
//                               prefixIcon: const Icon(Typicons.search,
//                                   color: Color(0xffa0c9ff)),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: borderColor),
//                               ),
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: borderColor),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: const BorderSide(
//                                     color: Color(0xffa0c9ff), width: 2),
//                               ),
//                               filled: true,
//                               fillColor: backgroundColor,
//                               suffixIcon: hasResults
//                                   ? IconButton(
//                                 icon: Icon(Typicons.loop, color: hintColor),
//                                 onPressed: _clearSearch,
//                               )
//                                   : null,
//                             ),
//                             onSubmitted: (_) => _searchAppointments(),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         ElevatedButton(
//                           onPressed: isSearching ? null : _searchAppointments,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xffa0c9ff),
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 20, vertical: 16),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                           child: isSearching
//                               ? const SizedBox(
//                             height: 20,
//                             width: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor: AlwaysStoppedAnimation<Color>(
//                                   Colors.white),
//                             ),
//                           )
//                               : Text(
//                             'جستجو',
//                             style: textTheme.labelLarge?.copyWith(
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (isSearching) ...[
//                       const SizedBox(height: 40),
//                       Center(
//                         child: Column(
//                           children: [
//                             const CircularProgressIndicator(
//                               valueColor: AlwaysStoppedAnimation<Color>(
//                                   Color(0xffa0c9ff)),
//                             ),
//                             const SizedBox(height: 16),
//                             Text(
//                               'در حال جستجو...',
//                               style: textTheme.bodyMedium?.copyWith(
//                                 color: hintColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                     if (!isSearching &&
//                         !hasResults &&
//                         !hasError &&
//                         !state.hasSearched) ...[
//                       const SizedBox(height: 40),
//                       Center(
//                         child: Column(
//                           children: [
//                             Icon(Typicons.search, size: 60, color: hintColor),
//                             const SizedBox(height: 16),
//                             Text(
//                               'شماره تلفن خود را وارد کنید',
//                               style: textTheme.titleMedium?.copyWith(
//                                 color: hintColor,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               'پس از جستجو، رزروهای شما نمایش داده می‌شود',
//                               style: textTheme.bodyMedium?.copyWith(
//                                 color: hintColor,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                     if (noResults) ...[
//                       const SizedBox(height: 40),
//                       Center(
//                         child: Column(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(20),
//                               decoration: BoxDecoration(
//                                 color: isDark
//                                     ? Colors.grey[850]
//                                     : Colors.grey.shade50,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Icon(
//                                 Typicons.search,
//                                 size: 60,
//                                 color: hintColor,
//                               ),
//                             ),
//                             const SizedBox(height: 20),
//                             Text(
//                               'هیچ رزروی پیدا نشد!',
//                               style: textTheme.headlineSmall?.copyWith(
//                                 fontWeight: FontWeight.bold,
//                                 color: textColor,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               'برای شماره ${_phoneController.text} هیچ رزروی پیدا نشد',
//                               style: textTheme.bodyMedium?.copyWith(
//                                 color: hintColor,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                             const SizedBox(height: 16),
//                             TextButton.icon(
//                               onPressed: _clearSearch,
//                               icon: const Icon(Typicons.loop, size: 20),
//                               label: const Text('تلاش مجدد'),
//                               style: TextButton.styleFrom(
//                                 foregroundColor: const Color(0xffa0c9ff),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                     if (state.hasSearched && hasError && !noResults) ...[
//                       const SizedBox(height: 20),
//                       Container(
//                         padding: const EdgeInsets.all(20),
//                         decoration: BoxDecoration(
//                           color: isDark ? Colors.grey[850] : Colors.grey.shade50,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                               color: Colors.red.withOpacity(0.3)),
//                         ),
//                         child: Column(
//                           children: [
//                             Icon(
//                               Typicons.attention,
//                               size: 40,
//                               color: Colors.red,
//                             ),
//                             const SizedBox(height: 10),
//                             Text(
//                               state.errorMessage!,
//                               style: textTheme.bodyMedium?.copyWith(
//                                 color: Colors.red,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                     if (hasResults) ...[
//                       const SizedBox(height: 20),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 12, vertical: 8),
//                         decoration: BoxDecoration(
//                           color: const Color(0xffa0c9ff).withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'تعداد رزروها: ${state.searchResults.length}',
//                               style: textTheme.titleSmall?.copyWith(
//                                 fontWeight: FontWeight.bold,
//                                 color: const Color(0xffa0c9ff),
//                               ),
//                             ),
//                             TextButton(
//                               onPressed: _clearSearch,
//                               child: Text(
//                                 'پاک کردن',
//                                 style: textTheme.bodyMedium?.copyWith(
//                                   color: Colors.orange,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       ListView.separated(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: state.searchResults.length,
//                         separatorBuilder: (context, index) =>
//                             Divider(color: borderColor),
//                         itemBuilder: (context, index) {
//                           final appointment = state.searchResults[index];
//                           final date = appointment.appointment_date_only ?? '';
//                           final time = appointment.appointment_time ?? '';
//                           final fullname = appointment.user_fullname ?? '';
//                           final phone = appointment.user_phone ?? '';
//                           final status = appointment.status?.join(', ') ?? '';
//
//                           return Container(
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: cardColor,
//                               borderRadius: BorderRadius.circular(10),
//                               border: Border.all(color: borderColor),
//                             ),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text(
//                                       _formatDateForDisplay(date),
//                                       style: textTheme.titleMedium?.copyWith(
//                                         color: Colors.orange,
//                                       ),
//                                     ),
//                                     Container(
//                                       padding: const EdgeInsets.symmetric(
//                                           horizontal: 10, vertical: 4),
//                                       decoration: BoxDecoration(
//                                         color: status.contains('confirmed')
//                                             ? Colors.green.withOpacity(0.2)
//                                             : Colors.blue.withOpacity(0.2),
//                                         borderRadius: BorderRadius.circular(20),
//                                       ),
//                                       child: Text(
//                                         status.contains('confirmed')
//                                             ? 'تایید شده'
//                                             : 'ثبت شده',
//                                         style: textTheme.labelSmall?.copyWith(
//                                           color: status.contains('confirmed')
//                                               ? Colors.green.shade700
//                                               : const Color(0xffa0c9ff),
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Row(
//                                   children: [
//                                     Icon(Typicons.user_outline,
//                                         size: 16, color: hintColor),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       fullname,
//                                       style: textTheme.bodyMedium?.copyWith(
//                                         color: textColor,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 16),
//                                     Icon(Typicons.phone_outline,
//                                         size: 16, color: hintColor),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       phone,
//                                       style: textTheme.bodyMedium?.copyWith(
//                                         color: textColor,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Row(
//                                   children: [
//                                     Icon(Typicons.clock,
//                                         size: 16, color: hintColor),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       'ساعت: $time',
//                                       style: textTheme.bodyMedium?.copyWith(
//                                         color: textColor,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                     const SizedBox(height: 40),
//                   ]),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_event.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_state.dart';

import '../appointment_bottom_sheet_content/appointment_reserve_content.dart';


class SearchAppointmentContent extends StatefulWidget {
  final String profileId;
  final ScrollController scrollController;

  const SearchAppointmentContent({
    super.key,
    required this.profileId,
    required this.scrollController,
  });

  @override
  State<SearchAppointmentContent> createState() =>
      _SearchAppointmentContentState();
}

class _SearchAppointmentContentState extends State<SearchAppointmentContent> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _searchAppointments() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لطفاً شماره تلفن را وارد کنید'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    context.read<AppointmentBloc>().add(
      SearchAppointments(
        profileId: widget.profileId,
        phone: phone,
      ),
    );
  }

  void _clearSearch() {
    _phoneController.clear();
    context.read<AppointmentBloc>().add(ClearSearchResults());
  }

  String _formatDateForDisplay(String dateString) {
    try {
      final parts = dateString.split('-');
      if (parts.length == 3) {
        final year = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final day = int.parse(parts[2]);
        const monthNames = [
          'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
          'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
        ];
        return '${day} ${monthNames[month - 1]} ${year}';
      }
      return dateString;
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color hintColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final Color borderColor = isDark ? Colors.grey[700]! : Colors.grey[300]!;
    final Color backgroundColor = isDark ? Colors.grey[800]! : Colors.white;
    final Color cardColor = isDark ? Colors.grey[850]! : Colors.white;

    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final bool hasResults = state.searchResults.isNotEmpty;
        final bool isSearching = state.isSearching;
        final bool hasError = state.error != null;
        final bool noResults = state.hasSearched && !isSearching && !hasResults && !hasError;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: CustomScrollView(
            controller: widget.scrollController,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 20),
                    Text(
                      'جستجوی رزرو با شماره تلفن',
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'شماره تلفن خود را وارد کنید تا رزروهای شما نمایش داده شود',
                      style: textTheme.bodyMedium?.copyWith(color: hintColor),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: textTheme.bodyLarge?.copyWith(
                              color: textColor,
                              fontSize: 16,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9۰-۹]')),
                              PhoneInputFormatter(),
                              LengthLimitingTextInputFormatter(11),
                            ],
                            decoration: InputDecoration(
                              hintText: 'مثال: 09123456789',
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                color: hintColor,
                              ),
                              prefixIcon: const Icon(Typicons.search,
                                  color: Color(0xffa0c9ff)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Color(0xffa0c9ff), width: 2),
                              ),
                              filled: true,
                              fillColor: backgroundColor,
                              suffixIcon: hasResults
                                  ? IconButton(
                                icon: Icon(Typicons.loop, color: hintColor),
                                onPressed: _clearSearch,
                              )
                                  : null,
                            ),
                            onSubmitted: (_) => _searchAppointments(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: isSearching ? null : _searchAppointments,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xffa0c9ff),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isSearching
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white),
                            ),
                          )
                              : Text(
                            'جستجو',
                            style: textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isSearching) ...[
                      const SizedBox(height: 40),
                      Center(
                        child: Column(
                          children: [
                            const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xffa0c9ff)),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'در حال جستجو...',
                              style: textTheme.bodyMedium?.copyWith(
                                color: hintColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (!isSearching &&
                        !hasResults &&
                        !hasError &&
                        !state.hasSearched) ...[
                      const SizedBox(height: 40),
                      Center(
                        child: Column(
                          children: [
                            Icon(Typicons.search, size: 60, color: hintColor),
                            const SizedBox(height: 16),
                            Text(
                              'شماره تلفن خود را وارد کنید',
                              style: textTheme.titleMedium?.copyWith(
                                color: hintColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'پس از جستجو، رزروهای شما نمایش داده می‌شود',
                              style: textTheme.bodyMedium?.copyWith(
                                color: hintColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (noResults) ...[
                      const SizedBox(height: 40),
                      Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.grey[850]
                                    : Colors.grey.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Typicons.search,
                                size: 60,
                                color: hintColor,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'هیچ رزروی پیدا نشد!',
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'برای شماره ${_phoneController.text} هیچ رزروی پیدا نشد',
                              style: textTheme.bodyMedium?.copyWith(
                                color: hintColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            TextButton.icon(
                              onPressed: _clearSearch,
                              icon: const Icon(Typicons.loop, size: 20),
                              label: const Text('تلاش مجدد'),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xffa0c9ff),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (state.hasSearched && hasError && !noResults) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[850] : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Typicons.attention,
                              size: 40,
                              color: Colors.red,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              state.error!,
                              style: textTheme.bodyMedium?.copyWith(
                                color: Colors.red,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (hasResults) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xffa0c9ff).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'تعداد رزروها: ${state.searchResults.length}',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xffa0c9ff),
                              ),
                            ),
                            TextButton(
                              onPressed: _clearSearch,
                              child: Text(
                                'پاک کردن',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.searchResults.length,
                        separatorBuilder: (context, index) =>
                            Divider(color: borderColor),
                        itemBuilder: (context, index) {
                          final appointment = state.searchResults[index];
                          final date = appointment.appointmentDateOnly;
                          final time = appointment.appointmentTimeStart;
                          final fullname = appointment.userFullname;
                          final phone = appointment.userPhone;
                          final status = appointment.status.join(', ');

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatDateForDisplay(date),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: Colors.orange,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: status.contains('confirmed')
                                            ? Colors.green.withOpacity(0.2)
                                            : Colors.blue.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        status.contains('confirmed')
                                            ? 'تایید شده'
                                            : 'ثبت شده',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: status.contains('confirmed')
                                              ? Colors.green.shade700
                                              : const Color(0xffa0c9ff),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Typicons.user_outline,
                                        size: 16, color: hintColor),
                                    const SizedBox(width: 6),
                                    Text(
                                      fullname,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Icon(Typicons.phone_outline,
                                        size: 16, color: hintColor),
                                    const SizedBox(width: 6),
                                    Text(
                                      phone,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Typicons.clock,
                                        size: 16, color: hintColor),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ساعت: $time',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

