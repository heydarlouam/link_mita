import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/core/data/models/appointment_domain.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_event.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_state.dart';
import 'package:persian_horizontal_date_picker/persian_horizontal_date_picker.dart';
import 'package:shamsi_date/shamsi_date.dart';



class AppointmentReserveContent extends StatelessWidget {
  final String profileId;
  final ScrollController scrollController;

  const AppointmentReserveContent({
    super.key,
    required this.profileId,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<AppointmentBloc, AppointmentState>(
        builder: (context, state) {
          if (state.error != null && state.workingHours.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text(state.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<AppointmentBloc>().add(
                        LoadInitialData(profileId: profileId),
                      );
                    },
                    child: const Text('تلاش مجدد'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDatePicker(context),
                const SizedBox(height: 2),
                _buildSlots(context),
                const SizedBox(height: 15),
                _buildBottomButton(context),
                if (state.showForm) _buildReservationForm(context),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // DATE PICKER
  // ============================================================
  Widget _buildDatePicker(BuildContext context) {
    final state = context.read<AppointmentBloc>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ✅ محاسبه روزهای کاری
    List<DateTime> workingDays = [];
    for (int i = 0; i < 31; i++) {
      final date = DateTime.now().add(Duration(days: i));
      final jalali = Jalali.fromDateTime(date);
      if (state.activeDays.contains(jalali.weekDay)) {
        workingDays.add(date);
      }
    }

    // ✅ رنگ‌های پویا برای دارک/لایت
    final Color bgColor = isDark
        ? Colors.grey[850]!
        : Colors.grey[100]!;

    final Color selectedBgColor = isDark
        ? Colors.orange[600]!
        : Colors.orange[500]!;

    final Color onBgColor = isDark
        ? Colors.orange[700]!
        : Colors.orange[600]!;

    final Color selectedOnBgColor = Colors.white;

    final Color weekDayColor = isDark
        ? Colors.grey[400]!
        : Colors.grey[600]!;

    final Color dayColor = isDark
        ? Colors.white
        : Colors.grey[900]!;

    final Color monthColor = isDark
        ? Colors.grey[500]!
        : Colors.grey[500]!;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.grey).withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: 0,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: PersianHorizontalDatePicker(
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
          initialSelectedDate: state.selectedDate.toDateTime(),
          markedDates: workingDays,
          onDateSelected: (DateTime? dateTime) {
            if (dateTime != null) {
              final jalali = Jalali.fromDateTime(dateTime);
              context.read<AppointmentBloc>().add(
                SelectDate(date: jalali, profileId: profileId),
              );
            }
          },
          isPersianDate: true,
          datePickerHeight: 140,
          gap: 10,
          width: 76,
          verticalPadding: 12,
          radius: 18,

          // ✅ رنگ‌ها
          backgroundColor: bgColor,
          selectedBackgroundColor: selectedBgColor,
          onBackgroundColor: onBgColor,
          selectedOnBackgroundColor: selectedOnBgColor,

          // ✅ استایل‌ها
          weekDayTextStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: weekDayColor,
          ),
          dayTextStyle: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: dayColor,
          ),
          monthTextStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: monthColor,
          ),

          // ✅ سایه
          hasShadow: true,
          shadows: [
            BoxShadow(
              color: (isDark ? Colors.black : Colors.grey).withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSlots(BuildContext context) {
    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        if (state.loadingAppointments) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                ),
                const SizedBox(height: 16),
                Text(
                  'در حال بارگذاری زمان‌ها...',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }

        if (state.isHoliday) {
          return Center(
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              color: Colors.orange.shade50,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 300, minHeight: 180),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Typicons.cancel,
                        size: 40,
                        color: Colors.orange.shade700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'تعطیل',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.getPersianDateString(state.selectedDate),
                      style: TextStyle(fontSize: 14, color: Colors.orange.shade700),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (state.timeSlots.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Typicons.edit, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  'ساعتی برای این روز وجود ندارد',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        final slotUIList = state.slotUIList;

        return GridView.builder(

          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: slotUIList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 8,
            childAspectRatio: 2.5,
          ),
          itemBuilder: (context, index) {
            return _buildSlot(context, slotUIList[index]);
          },
        );
      },
    );
  }

  Widget _buildSlot(BuildContext context, SlotUI slot) {
    final selected = slot.isSelected;
    final disabled = slot.isDisabled;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: disabled
          ? null
          : () {
        final timeSlot = context.read<AppointmentBloc>().state.timeSlots.firstWhere(
              (ts) => ts.startTime == slot.startTime,
        );
        context.read<AppointmentBloc>().add(SelectSlot(slot: timeSlot));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _getSlotColor(context, slot),
          border: Border.all(
            color: _getSlotBorderColor(context, slot),
            width: selected ? 2.5 : 1.5,
          ),
          boxShadow: selected
              ? [
            BoxShadow(
              color: const Color(0xffa0c9ff).withOpacity(0.4),
              blurRadius: 8,
              //offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    slot.endTime,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _getSlotTextColor(context, slot).withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '→',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getSlotTextColor(context, slot).withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    slot.startTime,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _getSlotTextColor(context, slot),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                slot.statusText,
                style: TextStyle(
                  fontSize: 11,
                  color: _getSlotStatusColor(context, slot),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getSlotColor(BuildContext context, SlotUI slot) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (slot.isSelected) {
      return Colors.orange;
    }
    if (slot.isPast) {
      return isDark ? Colors.grey[800]! : Colors.grey[200]!;
    }
    if (slot.isOccupied) {
      return isDark ? Colors.red[900]! : Colors.red[100]!;
    }
    if (slot.isLunch) {
      return isDark ? Colors.amber[900]! : Colors.amber[100]!;
    }
    // ✅ قابل رزرو - همون آبی در هر دو تم
    return const Color(0xffa0c9ff).withOpacity(0.25);  // ✅ یکسان در دارک و لایت
  }

  Color _getSlotBorderColor(BuildContext context, SlotUI slot) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (slot.isSelected) {
      return Colors.orange;
    }
    if (slot.isPast) {
      return Colors.grey[400]!;
    }
    if (slot.isOccupied) {
      return Colors.red[400]!;
    }
    if (slot.isLunch) {
      return Colors.amber[400]!;
    }
    // ✅ قابل رزرو
    return const Color(0xffa0c9ff).withOpacity(0.6);
  }

  Color _getSlotTextColor(BuildContext context, SlotUI slot) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (slot.isSelected) {
      return Colors.white;
    }
    if (slot.isPast) {
      return isDark ? Colors.grey[600]! : Colors.grey[500]!;
    }
    if (slot.isOccupied) {
      return isDark ? Colors.red[300]! : Colors.red[700]!;
    }
    if (slot.isLunch) {
      return isDark ? Colors.amber[300]! : Colors.amber[700]!;
    }
    // ✅ قابل رزرو - دارک مود سفید، لایت مود آبی
    return isDark ? Colors.white : const Color(0xffa0c9ff);
  }

  Color _getSlotStatusColor(BuildContext context, SlotUI slot) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (slot.isSelected) {
      return Colors.white70;
    }
    if (slot.isPast) {
      return isDark ? Colors.grey[600]! : Colors.grey[500]!;
    }
    if (slot.isOccupied) {
      return isDark ? Colors.red[300]! : Colors.red[500]!;
    }
    if (slot.isLunch) {
      return isDark ? Colors.amber[300]! : Colors.amber[600]!;
    }
    // ✅ قابل رزرو
    return isDark ? Colors.white70 : const Color(0xffa0c9ff);
  }
  // ============================================================
  // BOTTOM BUTTON
  // ============================================================

  Widget _buildBottomButton(BuildContext context) {
    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        final hasSelectedSlot = state.selectedSlot != null;

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (hasSelectedSlot && !state.isHoliday && !state.loadingAppointments)
                ? () {
              context.read<AppointmentBloc>().add(ToggleForm());
            }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: (hasSelectedSlot && !state.isHoliday && !state.loadingAppointments)
                  ? Colors.orange
                  : Colors.grey[300],
              foregroundColor: (hasSelectedSlot && !state.isHoliday && !state.loadingAppointments)
                  ? Colors.white
                  : Colors.grey[600],
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              state.loadingAppointments
                  ? 'در حال بارگذاری...'
                  : state.isHoliday
                  ? 'روز تعطیل است'
                  : (!hasSelectedSlot
                  ? 'یک ساعت انتخاب کنید'
                  : state.showForm
                  ? 'بستن فرم'
                  : 'ثبت رزرو (${state.selectedSlot!.startTime} - ${state.selectedSlot!.endTime})'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // RESERVATION FORM
  // ============================================================

  Widget _buildReservationForm(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color hintColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final Color borderColor = isDark ? Colors.grey[700]! : Colors.grey[300]!;
    final Color backgroundColor = isDark ? Colors.grey[800]! : Colors.white;

    return BlocBuilder<AppointmentBloc, AppointmentState>(
      builder: (context, state) {
        return Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.orange.withOpacity(0.3)),
          ),
          child: Column(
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
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      context.read<AppointmentBloc>().add(CloseForm());
                    },
                    icon: Icon(Typicons.cancel, color: Colors.grey[400], size: 21),
                    tooltip: 'بستن فرم',
                  ),
                ],
              ),
              const SizedBox(height: 12),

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
                        'زمان انتخابی: ${state.getPersianDateString(state.selectedDate)} ${state.selectedSlot!.startTime} - ${state.selectedSlot!.endTime}',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                initialValue: state.name,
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
                    size: 20,
                    state.isNameValid ? Typicons.ok : Typicons.user_outline,
                    color: state.isNameValid ? Colors.green : hintColor,
                  ),
                  helperText: state.isNameValid
                      ? state.nameValidationMessage
                      : (state.name.isNotEmpty && state.name.length < 3
                      ? '⚠️ حداقل ۳ حرف وارد کنید'
                      : ''),
                  helperStyle: textTheme.bodyMedium?.copyWith(
                    color: state.isNameValid
                        ? Colors.green
                        : (state.name.isNotEmpty && state.name.length < 3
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
                  context.read<AppointmentBloc>().add(UpdateName(name: value));
                },
              ),
              const SizedBox(height: 12),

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
                    size: 20,
                    state.isPhoneValid ? Typicons.ok : Typicons.phone_outline,
                    color: state.isPhoneValid ? Colors.green : hintColor,
                  ),
                  helperText: state.isPhoneValid
                      ? state.phoneValidationMessage
                      : (state.phone.isNotEmpty &&
                      (state.phone.length != 11 ||
                          !state.phone.startsWith('09'))
                      ? '⚠️ شماره باید ۱۱ رقم و با ۰۹ شروع شود'
                      : ''),
                  helperStyle: textTheme.bodyMedium?.copyWith(
                    color: state.isPhoneValid
                        ? Colors.green
                        : (state.phone.isNotEmpty &&
                        (state.phone.length != 11 ||
                            !state.phone.startsWith('09'))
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
                  context.read<AppointmentBloc>().add(UpdatePhone(phone: value));
                },
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (state.isSubmitting || !state.isFormValid || state.loadingAppointments)
                          ? null
                          : () {
                        context.read<AppointmentBloc>().add(
                          SubmitReservation(
                            profileId: profileId,
                            name: state.name,
                            phone: state.phone,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: (state.isFormValid && !state.loadingAppointments) ? Colors.orange : Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: state.isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                          : Text(
                        state.loadingAppointments ? 'در حال بارگذاری...' : 'ثبت نهایی',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: state.isSubmitting
                          ? null
                          : () {
                        context.read<AppointmentBloc>().add(CloseForm());
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: borderColor),
                        foregroundColor: textColor,
                      ),
                      child: Text(
                        'بازگشت',
                        style: textTheme.labelLarge?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// PHONE INPUT FORMATTER
// ============================================================

class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final String newText = _toEnglish(newValue.text);
    if (newText == newValue.text) return newValue;

    int newOffset = newValue.selection.baseOffset;
    if (newOffset > newText.length) {
      newOffset = newText.length;
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }

  String _toEnglish(String input) {
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    String result = input;
    for (int i = 0; i < persian.length; i++) {
      result = result.replaceAll(persian[i], english[i]);
    }
    return result;
  }
}