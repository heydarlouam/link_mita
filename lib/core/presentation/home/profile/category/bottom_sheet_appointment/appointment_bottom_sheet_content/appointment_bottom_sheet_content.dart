



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/config/util/date_utils.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../bloc/appointment_bloc.dart';
import '../bloc/appointment_event.dart';
import '../bloc/appointment_state.dart';

class AppointmentBottomSheetContent extends StatefulWidget {
  final String profileId;
  final ScrollController scrollController;

  const AppointmentBottomSheetContent({
    required this.profileId,
    required this.scrollController,
  });

  @override
  State<AppointmentBottomSheetContent> createState() =>
      _AppointmentBottomSheetContentState();
}

class _AppointmentBottomSheetContentState
    extends State<AppointmentBottomSheetContent>
    with AutomaticKeepAliveClientMixin {
  // ✅ PageController برای تقویم
  late PageController _pageController;
  int _currentPage = 0;
  Jalali? _currentDisplayMonth;

  // ✅ کلید برای حفظ وضعیت PageView
  final PageStorageKey _pageStorageKey = const PageStorageKey('calendar_page');

  // ✅ برای جلوگیری از بازسازی غیرضروری
  DateTime? _previousSelectedDate;

  static const int START_YEAR = 1405;
  static const int START_MONTH = 1;
  static const int TOTAL_MONTHS = 24;
  late int _minPage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    // محاسبه صفحه اول بر اساس تاریخ امروز
    final now = Jalali.now();
    int currentMonthPage = (now.year - START_YEAR) * 12 + (now.month - START_MONTH);
    _minPage = currentMonthPage.clamp(0, TOTAL_MONTHS - 1);
    _currentPage = _minPage;
    _currentDisplayMonth = _getDateFromPage(_currentPage);

    // ✅ ایجاد PageController با صفحه اول
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Jalali _getDateFromPage(int page) {
    int validPage = page.clamp(0, TOTAL_MONTHS - 1);
    int year = START_YEAR + (validPage ~/ 12);
    int month = (validPage % 12) + 1;
    return Jalali(year, month, 1);
  }

  bool _isSameDate(DateTime date1, DateTime date2) =>
      date1.year == date2.year &&
          date1.month == date2.month &&
          date1.day == date2.day;

  bool _isToday(DateTime date) => _isSameDate(date, DateTime.now());

  bool _isDayFull(AppointmentState state) {
    if (state.selectedDate == null) return false;
    final dateString = DateUtils_tm.toPersianDate(state.selectedDate);
    final appointmentCount =
        state.monthlyAppointments[dateString]?.length ?? 0;
    final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;
    return appointmentCount >= totalCapacity;
  }

  void _closeFormIfDateChanged(DateTime newDate) {
    final bloc = context.read<AppointmentBloc>();
    if (bloc.state.showForm &&
        _previousSelectedDate != null &&
        !_isSameDate(_previousSelectedDate!, newDate)) {
      bloc.add(CloseForm());
    }
    _previousSelectedDate = newDate;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocBuilder<AppointmentBloc, AppointmentState>(
      buildWhen: (previous, current) {
        return previous.selectedDate != current.selectedDate ||
            previous.monthlyAppointments != current.monthlyAppointments ||
            previous.selectedTime != current.selectedTime ||
            previous.availableSlots != current.availableSlots ||
            previous.showForm != current.showForm ||
            previous.isSubmitting != current.isSubmitting ||
            previous.errorMessage != current.errorMessage ||
            previous.fullname != current.fullname ||
            previous.phone != current.phone ||
            previous.isFormValid != current.isFormValid ||
            previous.isNameValid != current.isNameValid ||
            previous.isPhoneValid != current.isPhoneValid ||
            previous.nameValidationMessage != current.nameValidationMessage ||
            previous.phoneValidationMessage != current.phoneValidationMessage;
      },
      builder: (context, state) {
        if (state.selectedDate != null) {
          _closeFormIfDateChanged(state.selectedDate!);
        }

        final bool hasValidTime = state.selectedTime != null &&
            state.selectedTime!.isNotEmpty;
        final bool isDayFull = _isDayFull(state);
        final bool showForm = state.showForm && hasValidTime && !isDayFull;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            controller: widget.scrollController,
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(9),
            child: Column(
              children: [
                const SizedBox(height:4),
                _buildCalendarWithCustomControls(context, state),
                _buildSelectedDayInfo(context, state),
                const SizedBox(height: 8),
                if (state.selectedDate != null) ...[
                  _buildTimeSlots(context, state),
                  const SizedBox(height: 14),
                ],
                _buildBottomButton(context, state),
                if (showForm) ...[
                  const SizedBox(height: 9),
                  Divider(
                    thickness: 2,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[700]
                        : Colors.grey[300],
                  ),
                  const SizedBox(height: 9),
                  _buildReservationForm(context, widget.profileId, state),
                ],
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // متدهای ساخت ویجت‌ها
  // ============================================================

  Widget _buildCalendarWithCustomControls(
      BuildContext context, AppointmentState state) {
    Map<DateTime, List<Map<String, dynamic>>> events = {};
    final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;

    state.monthlyAppointments.forEach((dateString, appointments) {
      final parts = dateString.split('-');
      if (parts.length == 3) {
        final year = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final day = int.parse(parts[2]);
        final jalaliDate = Jalali(year, month, day);
        final gregorianDate = jalaliDate.toDateTime();
        events[gregorianDate] =
            appointments.map((doc) => doc.toJson()).toList();
      }
    });

    return Column(
      children: [
        _buildCustomHeader(context, state),
        const SizedBox(height: 3),
        _buildCustomDaysOfWeek(context),
        SizedBox(
          height: 320,
          child: PageView.builder(

            key: _pageStorageKey,
            controller: _pageController,
            physics: const ClampingScrollPhysics(),
            onPageChanged: (int page) {
              if (_currentPage != page) {
                setState(() {
                  _currentPage = page;
                  _currentDisplayMonth = _getDateFromPage(page);
                });

                final jalaliDate = _getDateFromPage(page);
                final gregorianDate = jalaliDate.toDateTime();
                context.read<AppointmentBloc>().add(
                  LoadMonthlyAppointments(
                    profileId: widget.profileId,
                    month: gregorianDate,
                  ),
                );
              }
            },
            itemCount: TOTAL_MONTHS,
            itemBuilder: (context, index) {
              int year = START_YEAR + (index ~/ 12);
              int month = (index % 12) + 1;
              Jalali firstDayOfMonth = Jalali(year, month, 1);
              return _buildGridView(
                context,
                state,
                year,
                month,
                firstDayOfMonth.monthLength,
                firstDayOfMonth.weekDay,
                events,
                totalCapacity,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCustomHeader(BuildContext context, AppointmentState state) {
    final currentDisplay =
        _currentDisplayMonth ?? Jalali(START_YEAR, START_MONTH, 1);
    const monthNames = [
      'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
      'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
    ];
    final textTheme = Theme.of(context).textTheme;
    final bool canGoBack = _currentPage > _minPage;
    final bool canGoForward = _currentPage < TOTAL_MONTHS - 1;

    return Container(
      padding: const EdgeInsets.all(5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Typicons.right_open, color: Colors.orange),
            onPressed: canGoBack
                ? () {
              if (_currentPage > _minPage) {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.ease,
                );
              }
            }
                : null,
          ),
          Text(
            '${monthNames[currentDisplay.month - 1]} ${currentDisplay.year}',
            style: TextStyle(fontSize: 20)?.copyWith(color: Colors.orange),
          ),
          IconButton(
            icon: const Icon(Typicons.left_open, color: Colors.orange),
            onPressed: canGoForward
                ? () {
              if (_currentPage < TOTAL_MONTHS - 1) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.ease,
                );
              }
            }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomDaysOfWeek(BuildContext context) {
    const daysOfWeek = [
      'شنبه', 'یکشنبه', 'دوشنبه', 'سه شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final Color textColor = isDark ? Colors.white : Colors.black87;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (index) {
        final fridayColor = daysOfWeek[index] == 'جمعه' ? Colors.red : null;
        return Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Center(
              child: Text(
                daysOfWeek[index],
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: fridayColor ?? textColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildGridView(
      BuildContext context,
      AppointmentState state,
      int year,
      int month,
      int daysInMonth,
      int startingWeekday,
      Map<DateTime, List<Map<String, dynamic>>> events,
      int totalCapacity,
      ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final Color disabledColor = isDark ? Colors.grey[600]! : Colors.grey[400]!;

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 5,
        mainAxisExtent: 50,
      ),
      itemCount: daysInMonth + (startingWeekday - 1),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        if (index < startingWeekday - 1) return Container();
        int day = index - (startingWeekday - 2);
        if (day > daysInMonth) day = daysInMonth;
        Jalali date = Jalali(year, month, day);
        DateTime gregorianDate = date.toDateTime();

        final now = DateTime.now();
        final isPastDate = gregorianDate.isBefore(now) &&
            !_isSameDate(gregorianDate, now);
        bool isSelected = _isSameDate(gregorianDate, state.selectedDate);
        bool isToday = _isToday(gregorianDate);
        final eventsForDay = events[gregorianDate] ?? [];
        final count = eventsForDay.length;
        final bool isFull = count >= totalCapacity;

        Color? bgColor;
        Color textColorFinal = isDark ? Colors.white : Colors.black87;

        if (isSelected) {
          bgColor = Colors.orange;
          textColorFinal = Colors.white;
        } else if (isToday) {
          bgColor = isDark
              ? Colors.orange.withOpacity(0.3)
              : Colors.orange.shade50;
          textColorFinal = isDark ? Colors.orange.shade300 : Colors.orange;
        } else if (date.weekDay == 7) {
          textColorFinal = Colors.red;
        } else if (isFull) {
          bgColor = isDark ? Colors.red.withOpacity(0.3) : Colors.red.shade50;
          textColorFinal = isDark ? Colors.red.shade300 : Colors.red.shade700;
        } else if (count >= totalCapacity * 0.7) {
          bgColor = isDark
              ? Colors.deepOrange.withOpacity(0.3)
              : Colors.deepOrange.shade50;
          textColorFinal = isDark
              ? Colors.deepOrange.shade300
              : Colors.deepOrange.shade700;
        } else if (count >= totalCapacity * 0.4) {
          bgColor = isDark
              ? Colors.orange.withOpacity(0.3)
              : Colors.orange.shade50;
          textColorFinal = isDark ? Colors.orange.shade300 : Colors.orange.shade700;
        } else if (count > 0) {
          bgColor = isDark ? Colors.green.withOpacity(0.3) : Colors.green.shade50;
          textColorFinal = isDark ? Colors.green.shade300 : Colors.green.shade700;
        }

        final isEnabled = !isPastDate;

        return GestureDetector(
          onTap: isEnabled
              ? () {
            final bloc = context.read<AppointmentBloc>();
            if (isFull) {
              bloc.add(SelectDate(
                gregorianDate,
                profileId: widget.profileId,
              ));
              bloc.add(SelectTime(''));
            } else {
              bloc.add(SelectDate(
                gregorianDate,
                profileId: widget.profileId,
              ));
              bloc.add(LoadAvailableSlots(
                profileId: widget.profileId,
                date: gregorianDate,
              ));
            }
          }
              : null,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isEnabled
                      ? (bgColor ?? Colors.transparent)
                      : disabledColor.withOpacity(0.3),
                  border: isSelected
                      ? Border.all(color: Colors.orange, width: 3)
                      : null,
                ),
                child: Center(
                  child: Text(
                    '${date.day}',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isEnabled ? textColorFinal : disabledColor,
                    ),
                  ),
                ),
              ),
              if (count > 0 && isEnabled)
                Positioned(
                  top: -9,
                  right: -5,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFull
                          ? Colors.red
                          : count >= totalCapacity * 0.7
                          ? Colors.deepOrange
                          : count >= totalCapacity * 0.4
                          ? Colors.orange
                          : Colors.green,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 22,
                      minHeight: 22,
                    ),
                    child: Center(
                      child: Text(
                        count.toString(),
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSelectedDayInfo(BuildContext context, AppointmentState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    if (state.selectedDate == null) return const SizedBox.shrink();

    final dateString = DateUtils_tm.toPersianDate(state.selectedDate);
    final appointmentCount =
        state.monthlyAppointments[dateString]?.length ?? 0;
    final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;

    if (appointmentCount == 0) return const SizedBox.shrink();

    String status;
    Color statusColor;
    IconData statusIcon;

    if (appointmentCount >= totalCapacity) {
      status = 'کاملاً پر';
      statusColor = Colors.red;
      statusIcon = Typicons.cancel_circled;
    } else if (appointmentCount >= totalCapacity * 0.7) {
      status = 'تقریباً پر';
      statusColor = Colors.deepOrange;
      statusIcon = Typicons.attention;
    } else if (appointmentCount >= totalCapacity * 0.4) {
      status = 'نیمه‌پر';
      statusColor = Colors.orange;
      statusIcon = Typicons.clock;
    } else {
      status = 'دارای ظرفیت';
      statusColor = Colors.green;
      statusIcon = Typicons.ok;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'وضعیت روز: $status',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$appointmentCount از $totalCapacity',
              style: textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlots(BuildContext context, AppointmentState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color hintColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final Color borderColor = isDark ? Colors.grey[700]! : Colors.grey[300]!;

    if (state.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xffa0c9ff)),
          ),
        ),
      );
    }

    if (state.availableSlots.isEmpty) {
      if (state.selectedDate == null) return const SizedBox.shrink();

      final dateString = DateUtils_tm.toPersianDate(state.selectedDate);
      final appointmentCount =
          state.monthlyAppointments[dateString]?.length ?? 0;
      final totalSlots = state.allSlots.length;

      String message;
      Color iconColor;
      IconData iconData;

      if (appointmentCount >= totalSlots && totalSlots > 0) {
        message = '⛔ روز مورد نظر کاملاً پر شده است';
        iconColor = Colors.red;
        iconData = Typicons.cancel_circled;
      } else if (state.errorMessage != null) {
        message = state.errorMessage!;
        iconColor = Colors.orange;
        iconData = Typicons.attention;
      } else {
        message = 'هیچ زمانی برای این روز موجود نیست';
        iconColor = hintColor;
        iconData = Typicons.clock;
      }

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: message.contains('پر شده')
              ? Colors.red.withOpacity(0.1)
              : isDark
              ? Colors.grey[850]
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: message.contains('پر شده')
              ? Border.all(color: Colors.red.withOpacity(0.3))
              : null,
        ),
        child: Column(
          children: [
            Icon(iconData, size: 40, color: iconColor),
            const SizedBox(height: 10),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: iconColor,
                fontWeight: message.contains('پر شده')
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
            if (appointmentCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'تعداد رزروها: $appointmentCount از $totalSlots',
                  style: textTheme.bodySmall?.copyWith(color: hintColor),
                ),
              ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'زمان‌های خالی',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Text(
                '${state.availableSlots.length} زمان موجود',
                style: textTheme.labelSmall?.copyWith(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: state.availableSlots.map((time) {
            final isSelected = state.selectedTime == time;
            return GestureDetector(
              onTap: () =>
                  context.read<AppointmentBloc>().add(SelectTime(time)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                    colors: [Colors.orange, Colors.orangeAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : null,
                  color: isSelected
                      ? null
                      : isDark
                      ? Colors.grey[800]
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: isSelected ? Colors.orange : borderColor,
                      width: 2),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                        color: Colors.orange.withOpacity(0.6),
                        spreadRadius: 2,
                        blurRadius: 8)
                  ]
                      : null,
                ),
                child: Text(
                  time,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : textColor,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBottomButton(BuildContext context, AppointmentState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    final bool isDayFull = _isDayFull(state);
    final bool hasValidTime =
        state.selectedTime != null && state.selectedTime!.isNotEmpty;
    final bool isEnabled = !state.isSubmitting &&
        hasValidTime &&
        !isDayFull &&
        !state.showForm;

    String buttonText;
    Color buttonTextColor;

    if (isDayFull) {
      buttonText = '⛔ روز پر است';
      buttonTextColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    } else if (!hasValidTime) {
      buttonText = 'ابتدا زمان را انتخاب کنید';
      buttonTextColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    } else if (state.showForm) {
      buttonText = '✅ فرم باز است';
      buttonTextColor = isDark ? Colors.white : Colors.black87;
    } else {
      buttonText = 'ثبت رزرو';
      buttonTextColor = Colors.white;
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isEnabled
            ? () {
          context.read<AppointmentBloc>().add(OpenForm());
        }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled
              ? Colors.orange
              : (isDark ? Colors.grey[700] : Colors.grey[300]),
          foregroundColor: isEnabled ? Colors.white : buttonTextColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: state.isSubmitting
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : Text(
          buttonText,
          style: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: buttonTextColor,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Reservation Form - بدون خطاهای قرمز
  // ============================================================
  Widget _buildReservationForm(
      BuildContext context, String profileId, AppointmentState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color hintColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final Color borderColor = isDark ? Colors.grey[700]! : Colors.grey[300]!;
    final Color backgroundColor = isDark ? Colors.grey[800]! : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Typicons.user_outline, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'اطلاعات شما',
                  style: textTheme.titleLarge?.copyWith(color: textColor),
                ),
              ],
            ),
            IconButton(
              onPressed: () {
                context.read<AppointmentBloc>().add(CloseForm());
              },
              icon: Icon(Typicons.cancel, color: Colors.grey[400], size: 24),
              tooltip: 'بستن فرم',
            ),
          ],
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.orange.withOpacity(0.9)),
          ),
          child: Row(
            children: [
              Icon(Typicons.clock, color: Colors.orange, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'زمان انتخابی: ${state.selectedDate != null ? DateUtils_tm.toPersianDate(state.selectedDate) : ''} ${state.selectedTime ?? ''}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // ✅ فیلد نام - بدون خطای قرمز
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            TextFormField(
              initialValue: state.fullname,
              style: textTheme.bodyLarge?.copyWith(
                color: textColor,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                labelText: 'نام و نام خانوادگی',
                labelStyle: textTheme.bodyMedium?.copyWith(
                  color: state.isNameValid ? Colors.green : hintColor,
                ),
                hintText: 'مثال: علی رضایی',
                hintStyle: textTheme.bodyMedium?.copyWith(color: hintColor),
                prefixIcon: Icon(
                  state.isNameValid ? Typicons.ok : Typicons.user_outline,
                  color: state.isNameValid ? Colors.green : hintColor,
                ),
                helperText: state.isNameValid
                    ? state.nameValidationMessage
                    : (state.fullname.isNotEmpty && state.fullname.length < 3
                    ? '⚠️ حداقل ۳ حرف وارد کنید'
                    : ''),
                helperStyle: textTheme.bodyMedium?.copyWith(
                  color: state.isNameValid
                      ? Colors.green
                      : (state.fullname.isNotEmpty && state.fullname.length < 3
                      ? Colors.orange
                      : Colors.transparent),
                  fontWeight: state.isNameValid ? FontWeight.bold : FontWeight.normal,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: state.isNameValid ? Colors.green : borderColor,
                    width: state.isNameValid ? 2 : 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: state.isNameValid ? Colors.green : borderColor,
                    width: state.isNameValid ? 2 : 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: state.isNameValid ? Colors.green : Colors.orange,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: backgroundColor,
              ),
              onChanged: (value) {
                context.read<AppointmentBloc>().add(UpdateFullname(value));
              },
            ),
          ],
        ),

        const SizedBox(height: 5),
        // ✅ فیلد تلفن - بدون خطای قرمز
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              initialValue: state.phone,
              style: textTheme.bodyLarge?.copyWith(
                color: textColor,
                fontSize: 16,
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹]')),
                PhoneInputFormatter(),
                LengthLimitingTextInputFormatter(11),
              ],
              decoration: InputDecoration(
                labelText: 'شماره تماس',
                labelStyle: textTheme.bodyMedium?.copyWith(
                  color: state.isPhoneValid ? Colors.green : hintColor,
                ),
                hintText: 'مثال: 09123456789',
                hintStyle: textTheme.bodyMedium?.copyWith(color: hintColor),
                prefixIcon: Icon(
                  state.isPhoneValid ? Typicons.ok : Typicons.phone_outline,
                  color: state.isPhoneValid ? Colors.green : hintColor,
                ),
                helperText: state.isPhoneValid
                    ? state.phoneValidationMessage
                    : (state.phone.isNotEmpty && (state.phone.length != 11 || !state.phone.startsWith('09'))
                    ? '⚠️ شماره باید ۱۱ رقم و با ۰۹ شروع شود'
                    : ''),
                helperStyle: textTheme.bodyMedium?.copyWith(
                  color: state.isPhoneValid
                      ? Colors.green
                      : (state.phone.isNotEmpty && (state.phone.length != 11 || !state.phone.startsWith('09'))
                      ? Colors.orange
                      : Colors.transparent),
                  fontWeight: state.isPhoneValid ? FontWeight.bold : FontWeight.normal,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: state.isPhoneValid ? Colors.green : borderColor,
                    width: state.isPhoneValid ? 2 : 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: state.isPhoneValid ? Colors.green : borderColor,
                    width: state.isPhoneValid ? 2 : 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: state.isPhoneValid ? Colors.green : Colors.orange,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: backgroundColor,
              ),
              onChanged: (value) {
                context.read<AppointmentBloc>().add(UpdatePhone(value));
              },
            ),
          ],
        ),

        const SizedBox(height: 10),

        // ✅ دکمه ثبت با وضعیت فعال/غیرفعال بر اساس isFormValid
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: state.isSubmitting
                    ? null
                    : () {
                  context.read<AppointmentBloc>().add(CloseForm());
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: borderColor),
                  foregroundColor: textColor,
                ),
                child: Text(
                  'بازگشت',
                  style: textTheme.labelLarge?.copyWith(color: textColor),
                ),
              ),
            ),
            const SizedBox(width: 1),
            Expanded(
              child: ElevatedButton(
                onPressed: state.isSubmitting || !state.isFormValid
                    ? null
                    : () {
                  context.read<AppointmentBloc>().add(
                    SubmitReservation(
                      profileId: profileId,
                      fullname: state.fullname,
                      phone: state.phone,
                      date: state.selectedDate != null
                          ? DateUtils_tm.toPersianDate(state.selectedDate)
                          : '',
                      time: state.selectedTime!,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: state.isFormValid ? Colors.orange : Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: state.isSubmitting
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Text(
                  'ثبت نهایی',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}
