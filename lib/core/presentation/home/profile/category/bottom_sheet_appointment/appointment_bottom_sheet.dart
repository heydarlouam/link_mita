


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/appointment_bottom_sheet_content/appointment_reserve_content.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/search_appointment_content/search_appointment_content.dart';

import 'bloc/appointment_bloc.dart';
import 'bloc/appointment_event.dart';
import 'bloc/appointment_state.dart';

// class AppointmentBottomSheet extends StatefulWidget {
//   final String profileId;
//   const AppointmentBottomSheet({Key? key, required this.profileId})
//       : super(key: key);
//
//   @override
//   State<AppointmentBottomSheet> createState() => _AppointmentBottomSheetState();
// }
//
// class _AppointmentBottomSheetState extends State<AppointmentBottomSheet>
//     with SingleTickerProviderStateMixin {
//   bool _isInitialized = false;
//   late TabController _tabController;
//
//   // ✅ هر تب یک ScrollController جداگانه
//   final ScrollController _reserveScrollController = ScrollController();
//   final ScrollController _searchScrollController = ScrollController();
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!_isInitialized && mounted) {
//         _isInitialized = true;
//         context.read<AppointmentBloc>().add(
//           AppointmentStarted(profileId: widget.profileId),
//         );
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     _reserveScrollController.dispose();
//     _searchScrollController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final screenHeight = MediaQuery.of(context).size.height;
//     final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
//
//     return BlocConsumer<AppointmentBloc, AppointmentState>(
//       listener: (context, state) {
//         final messenger = ScaffoldMessenger.of(context);
//
//         if (state.errorMessage != null) {
//           messenger.showSnackBar(
//             SnackBar(
//               content: Text(state.errorMessage!),
//               backgroundColor: Colors.red,
//               behavior: SnackBarBehavior.floating,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               margin: EdgeInsets.only(
//                 bottom: screenHeight - 100,
//                 left: 20,
//                 right: 20,
//               ),
//             ),
//           );
//           context.read<AppointmentBloc>().add(ResetError());
//         }
//         if (state.successMessage != null) {
//           messenger.showSnackBar(
//             SnackBar(
//               content: Text(state.successMessage!),
//               backgroundColor: Colors.green,
//               behavior: SnackBarBehavior.floating,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               margin: EdgeInsets.only(
//                 bottom: screenHeight - 100,
//                 left: 20,
//                 right: 20,
//               ),
//               duration: const Duration(seconds: 5),
//             ),
//           );
//           context.read<AppointmentBloc>().add(ResetSuccess());
//         }
//       },
//       builder: (context, state) {
//         return Padding(
//           padding: EdgeInsets.only(bottom: keyboardHeight),
//           child: DraggableScrollableSheet(
//             initialChildSize: 0.9,
//             minChildSize: 0.3,
//             maxChildSize: 0.9,
//             expand: false,
//             builder: (context, scrollController) {
//               return Container(
//                 decoration: BoxDecoration(
//                   color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
//                   borderRadius: const BorderRadius.vertical(
//                     top: Radius.circular(30),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Center(
//                       child: Padding(
//                         padding: const EdgeInsets.only(top: 8),
//                         child: Container(
//                           width: 50,
//                           height: 5,
//                           decoration: BoxDecoration(
//                             color: isDark ? Colors.grey[700] : Colors.grey[300],
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                       ),
//                     ),
//                     Container(
//                       margin: const EdgeInsets.symmetric(
//                         horizontal: 20,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         color: isDark ? Colors.grey[800] : Colors.grey.shade100,
//                         borderRadius: BorderRadius.circular(18),
//                       ),
//                       child: TabBar(
//                         controller: _tabController,
//                         labelColor: Colors.white,
//                         unselectedLabelColor:
//                         isDark ? Colors.grey[400] : Colors.grey[600],
//                         indicatorSize: TabBarIndicatorSize.tab,
//                         indicator: BoxDecoration(
//                           color: const Color(0xffa0c9ff),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         labelStyle: Theme.of(context)
//                             .textTheme
//                             .titleSmall
//                             ?.copyWith(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 14,
//                           color: Colors.white,
//                         ) ??
//                             const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 14,
//                               color: Colors.white,
//                             ),
//                         unselectedLabelStyle: Theme.of(context)
//                             .textTheme
//                             .titleSmall
//                             ?.copyWith(
//                           fontWeight: FontWeight.normal,
//                           fontSize: 14,
//                         ) ??
//                             const TextStyle(
//                               fontWeight: FontWeight.normal,
//                               fontSize: 14,
//                             ),
//                         tabs: const [
//                           Tab(text: 'رزرو جدید'),
//                           Tab(text: 'جستجوی رزرو'),
//                         ],
//                       ),
//                     ),
//                     Expanded(
//                       child: TabBarView(
//                         controller: _tabController,
//                         children: [
//                           AppointmentBottomSheetContent(
//                             profileId: widget.profileId,
//                             scrollController: _reserveScrollController,
//                           ),
//                           SearchAppointmentContent(
//                             profileId: widget.profileId,
//                             scrollController: _searchScrollController,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:get_it/get_it.dart';

import 'bloc/appointment_bloc.dart';
import 'bloc/appointment_event.dart';
import 'bloc/appointment_state.dart';
// import 'appointment_reserve_content.dart';
// import 'search_appointment_content.dart';



@injectable
class AppointmentBottomSheet extends StatefulWidget {
  final String profileId;
  const AppointmentBottomSheet({super.key, required this.profileId});

  @override
  State<AppointmentBottomSheet> createState() => _AppointmentBottomSheetState();
}

class _AppointmentBottomSheetState extends State<AppointmentBottomSheet>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;
  final ScrollController _reserveScrollController = ScrollController();
  final ScrollController _searchScrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppointmentBloc>().add(
          LoadInitialData(profileId: widget.profileId),
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _reserveScrollController.dispose();
    _searchScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return BlocConsumer<AppointmentBloc, AppointmentState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);

        if (state.error != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: EdgeInsets.only(
                bottom: screenHeight - 100,
                left: 20,
                right: 20,
              ),
            ),
          );
          context.read<AppointmentBloc>().add(ResetError());
        }
        if (state.successMessage != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: EdgeInsets.only(
                bottom: screenHeight - 100,
                left: 20,
                right: 20,
              ),
              duration: const Duration(seconds: 5),
            ),
          );
          context.read<AppointmentBloc>().add(ResetSuccess());
        }
      },
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(bottom: keyboardHeight),
          child: DraggableScrollableSheet(
            initialChildSize: 0.87,  // ✅ 0.8 → 0.85
            minChildSize: 0.5,
            maxChildSize: 0.87,
            expand: false,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    // Drag Handle
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[700] : Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    // TabBar
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: TabBar(
                        dividerColor: Colors.transparent, // <- این خط را اضافه کنید
                        controller: _tabController,
                        labelColor: Colors.white,
                        unselectedLabelColor:
                        isDark ? Colors.grey[400] : Colors.grey[600],
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: const Color(0xffa0c9ff),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        labelStyle: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.white,
                        ) ??
                            const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                        unselectedLabelStyle: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                          fontWeight: FontWeight.normal,
                          fontSize: 14,
                        ) ??
                            const TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 14,
                            ),
                        tabs: const [
                          Tab(text: 'رزرو جدید'),
                          Tab(text: 'جستجوی رزرو'),
                        ],
                      ),
                    ),
                    // TabBarView
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          AppointmentReserveContent(
                            profileId: widget.profileId,
                            scrollController: _reserveScrollController,
                          ),
                          SearchAppointmentContent(
                            profileId: widget.profileId,
                            scrollController: _searchScrollController,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}