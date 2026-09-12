import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/config/util/font_utils.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/di/injection.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/banners/banners_section.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/bloc_profile/profile_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/bloc_profile/profile_event.dart';
import 'package:link_mita/core/presentation/home/profile/bloc_profile/profile_state.dart';
import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/all_links/all_links.dart';
import 'package:link_mita/core/presentation/home/profile/bank_cards/Bank_cards_section.dart';
import 'package:link_mita/core/presentation/home/profile/category/page_type.dart';
import 'package:link_mita/core/presentation/home/profile/certificates/certificates_section.dart';
import 'package:link_mita/core/presentation/home/profile/custom_link/custom_link_Item.dart';
import 'package:link_mita/core/presentation/home/profile/emty_page/empty_state.dart';
import 'package:link_mita/core/presentation/home/profile/footer/bottom_layout.dart';
import 'package:link_mita/core/presentation/home/profile/footer/contact_layout.dart';
import 'package:link_mita/core/presentation/home/profile/header/drawer/profile_drawer.dart';
import 'package:link_mita/core/presentation/home/profile/header/drawer/toolbar.dart';
import 'package:link_mita/core/presentation/home/profile/header/profile_header.dart';
import 'package:link_mita/core/presentation/home/profile/links_address/links_address.dart';
import 'package:link_mita/core/presentation/home/profile/header/widget/dark_mode_widget.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/toolbar_text_widget.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:link_mita/core/presentation/home/constant/size_constant.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:flutter/foundation.dart';
import 'category/bottom_sheet_appointment/bloc/appointment_bloc.dart';

class ProfilePage extends StatefulWidget {
  final String domain;
  final String? path;

  const ProfilePage({super.key, required this.domain, this.path});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileBloc _profileBloc;
  final ItemScrollController _itemScrollController = ItemScrollController();


  final Map<String, int> _sectionIndices = {};
  @override
  void initState() {
    super.initState();

    debugPrint('================================');
    debugPrint('PROFILE PAGE');
    debugPrint('DOMAIN=${widget.domain}');
    debugPrint('PATH=${widget.path}');
    debugPrint('================================');

    _profileBloc = getIt<ProfileBloc>()
      ..add(GetProfileEvent(domain: widget.domain, path: widget.path));
  }

  @override
  void dispose() {
    _profileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(value: _profileBloc, child: _buildContent());
  }

  Widget _appBarContent(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String brandName = '@TmLink';
        ProfileModel? profile;

        if (state is GetProfileLoaded) {
          final data = state.data.data;
          final profileRaw = data['profile'];

          if (profileRaw is Map<String, dynamic>) {
            profile = ProfileModel.fromJson(profileRaw);
            final name = profile.brand_name ?? '';
            brandName = name.isNotEmpty ? '@$name' : '@TmLink';
          }
        }

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  brandName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (context.isDisplayLargeThanTablet && profile != null)
                  _toolbarItems(context, profile!),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _body(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is GetProfileLoading) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }

        if (state is GetProfileError) {
          return _errorWidget(context, state.message);
        }

        if (state is GetProfileLoaded) {
          final data = state.data.data;
          final profileRaw = data['profile'];

          if (profileRaw is! Map<String, dynamic>) {
            final msg = data['message'] ?? 'پروفایل یافت نشد';
            return _errorWidget(context, msg);
          }

          final profile = ProfileModel.fromJson(profileRaw);
          final items = _buildBodyItems(profile);

          return ScrollablePositionedList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => items[index],
            itemScrollController: _itemScrollController,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
  Widget _buildContent() {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _profileBloc),
        BlocProvider(create: (context) => getIt<VisitBloc>()),
        BlocProvider(create: (context) => getIt<CategoryBloc>()),
        BlocProvider(create: (context) => getIt<AppointmentBloc>()),
      ],
      child: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is GetProfileLoaded) {
            final raw = state.data.data['profile'];
            if (raw is Map<String, dynamic>) {
              final profile = ProfileModel.fromJson(raw);
              FontUtils.apply(context, profile.fonts);
            }
          }
        },
        child: ValueListenableBuilder(
          valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
          builder: (context, _, __) {
            return Scaffold(
              key: _scaffoldKey,
              appBar: _appBar(context),
              body: _body(context),
              endDrawer: _drawer(context),
            );
          },
        ),
      ),
    );
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  AppBar _appBar(BuildContext context) {
    return AppBar(
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 32,
      titleTextStyle: Theme.of(context).textTheme.titleSmall,
      scrolledUnderElevation: 4,
      shadowColor: Colors.grey.shade50.withOpacity(0.2),
      title: _appBarContent(context),
      actions: [
        if (!context.isDisplayLargeThanTablet)
          IconButton(
            icon: Icon(Typicons.menu, size: 28),
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
            tooltip: 'منو',
            color: Theme.of(context).iconTheme.color, // ✅ رنگ از Theme
          ),
      ],
    );
  }

  // Widget _appBarContent(BuildContext context) {
  //   return BlocBuilder<ProfileBloc, ProfileState>(
  //     builder: (context, state) {
  //       String brandName = '@TmLink';
  //       ProfileModel? profile;
  //
  //       if (state is GetProfileLoaded) {
  //         final profileData = state.data.data;
  //         if (profileData.containsKey('profile')) {
  //           profile = ProfileModel.fromJson(profileData['profile']);
  //           final name = profile?.brand_name ?? '';
  //           brandName = name.isNotEmpty ? '@$name' : '@TmLink';
  //         }
  //       }

  Widget _toolbarItems(BuildContext context, ProfileModel profile) {
    final items = _generateToolbarItem(profile).reversed.toList();

    return Row(
      children: [
        ...items
            .map(
              (e) => Padding(
                padding: const EdgeInsets.only(left: 24),
                child: ToolbarTextWidget(text: e.text, onTap: e.onTap),
              ),
            )
            .toList(),
        GapConstant.w24,
        const DarkModeWidget(),
      ],
    );
  }

  Widget? _drawer(BuildContext context) {
    if (context.isDisplayLargeThanTablet) return null;

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is GetProfileLoaded) {
          final profileData = state.data.data;
          if (profileData.containsKey('profile')) {
            final profile = ProfileModel.fromJson(profileData['profile']);
            return ProfileDrawer(items: _generateToolbarItem(profile));
          }
        }
        return const SizedBox.shrink();
      },
    );
  }

  // Widget _body(BuildContext context) {
  //   return BlocBuilder<ProfileBloc, ProfileState>(
  //     builder: (context, state) {
  //       if (state is GetProfileLoading) {
  //         return const Center(child: CircularProgressIndicator.adaptive());
  //       }
  //
  //       if (state is GetProfileError) {
  //         return _errorWidget(context, state.message);  // جدا کن
  //       }
  //
  //       if (state is GetProfileLoaded) {
  //         final data = state.data.data;
  //         // 🆕 چک کن success باشه
  //         final success = data['success'] == true;
  //         final profileRaw = data['profile'];
  //
  //         if (!success || profileRaw is! Map<String, dynamic>) {
  //           // یعنی سرور گفت پیدا نشد
  //           final msg = data['message'] ?? 'پروفایل یافت نشد';
  //           return _errorWidget(context, msg);
  //         }
  //
  //         final profile = ProfileModel.fromJson(profileRaw);
  //         final items = _buildBodyItems(profile);
  //
  //         return ScrollablePositionedList.builder(
  //           itemCount: items.length,
  //           itemBuilder: (context, index) => items[index],
  //           itemScrollController: _itemScrollController,
  //         );
  //       }
  //
  //       return const SizedBox.shrink();
  //     },
  //   );
  // }

  // Widget _body(BuildContext context) {
  //   return BlocBuilder<ProfileBloc, ProfileState>(
  //     builder: (context, state) {
  //       if (state is GetProfileLoading) {
  //         return const Center(child: CircularProgressIndicator.adaptive());
  //       }
  //
  //       if (state is GetProfileError) {
  //         return Center(
  //           child: Column(
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               const Text(
  //                 '⚠️ خطا در اتصال',
  //                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  //               ),
  //               const SizedBox(height: 8),
  //               Text(
  //                 'خطا: ${state.message}',
  //                 style: const TextStyle(fontSize: 14, color: Colors.grey),
  //                 textAlign: TextAlign.center,
  //               ),
  //               const SizedBox(height: 16),
  //               const Text(
  //                 '🔒🍬 لطفاً قند شکن خود را خاموش کنید و دوباره تلاش کنید',
  //                 style: TextStyle(fontSize: 14, color: Colors.orange),
  //                 textAlign: TextAlign.center,
  //               ),
  //               const SizedBox(height: 24),
  //               ElevatedButton(
  //                 onPressed: () {
  //                   context.read<ProfileBloc>().add(
  //                     GetProfileEvent(domain: widget.domain, path: widget.path),
  //                   );
  //                 },
  //                 child: const Text('تلاش دوباره'),
  //               ),
  //             ],
  //           ),
  //         );
  //       }
  //       if (state is GetProfileLoaded) {
  //         final profileData = state.data.data;
  //         if (profileData.containsKey('profile')) {
  //           final profile = ProfileModel.fromJson(profileData['profile']);
  //           final items = _buildBodyItems(profile);
  //
  //           return ScrollablePositionedList.builder(
  //             itemCount: items.length,
  //             itemBuilder: (context, index) => items[index],
  //             itemScrollController: _itemScrollController,
  //           );
  //         }
  //         return const SizedBox.shrink();
  //       }
  //
  //       return const SizedBox.shrink();
  //     },
  //   );
  // }

  Widget _errorWidget(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '⚠️ خطا در اتصال',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'خطا: $message',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            '🔒🍬 لطفاً قند شکن خود را خاموش کنید و دوباره تلاش کنید',
            style: TextStyle(fontSize: 14, color: Colors.orange),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<ProfileBloc>().add(
                GetProfileEvent(domain: widget.domain, path: widget.path),
              );
            },
            child: const Text('تلاش دوباره'),
          ),
        ],
      ),
    );
  }
  void _scrollToSection(String name) {
    final index = _sectionIndices[name];
    debugPrint('🎯 _scrollToSection: $name | index: $index | attached: ${_itemScrollController.isAttached}');

    if (index == null) {
      debugPrint('❌ section not found');
      return;
    }
    if (!_itemScrollController.isAttached) {
      debugPrint('❌ controller not attached');
      return;
    }

    _itemScrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      alignment: 0.0,
    );
    debugPrint('✅ scrollTo executed');
  }

  List<Widget> _buildBodyItems(ProfileModel profile) {
    _sectionIndices.clear();
    List<Widget> items = [];
    int greyIndex = 0;

    void addSection(String name, Widget child) {
      _sectionIndices[name] = items.length;
      items.add(child);
    }

    // ===== 1. هدر پروفایل =====
    final hasHeaderInfo =
        (profile.fullname != null && profile.fullname!.isNotEmpty) ||
            (profile.bio != null && profile.bio!.isNotEmpty) ||
            (profile.phone != null && profile.phone!.isNotEmpty) ||
            (profile.logo_url != null && profile.logo_url!.isNotEmpty);

    if (hasHeaderInfo) {
      addSection('header', ProfileHeader(profile: profile));
    }

    // ===== 1.5 بنرها =====
    if (profile.banners != null && profile.banners!.isNotEmpty) {
      addSection('banners', BannersSection(
        banners: profile.banners!,
        isGrey: greyIndex % 2 == 0,
      ));
      greyIndex++;
    }

    // ===== 2. page_type =====
    if (profile.page_type != null && profile.page_type!.isNotEmpty) {
      final filteredTypes = profile.page_type!
          .where((type) => type != PageType.empty).toList();
      if (filteredTypes.isNotEmpty) {
        addSection('page_type', PageTypeSection(
          pageTypes: filteredTypes,
          isGrey: greyIndex % 2 == 0,
          profileId: profile.id ?? '',
        ));
        greyIndex++;
      }
    }

    // ===== 3. شماره کارت =====
    if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
      addSection('bank_cards', BankCardsSection(
        cards: profile.bank_cards!,
        isGrey: greyIndex % 2 == 0,
      ));
      greyIndex++;
    }

    // ===== 4. لینک‌ها =====
    final hasLinks = profile.links != null &&
        ((profile.links!.social ?? []).isNotEmpty ||
            (profile.links!.audio ?? []).isNotEmpty ||
            (profile.links!.video ?? []).isNotEmpty ||
            (profile.links!.messenger ?? []).isNotEmpty);

    if (hasLinks) {
      addSection('links', AllLinksSection(
        social: profile.links!.social ?? [],
        audio: profile.links!.audio ?? [],
        video: profile.links!.video ?? [],
        messenger: profile.links!.messenger ?? [],
        isGrey: greyIndex % 2 == 0,
      ));
      greyIndex++;
    }

    // ===== 5. آدرس =====
    if (profile.address != null && profile.address!.isNotEmpty) {
      addSection('address', LinksAddressSection(
        title: 'آدرس',
        items: profile.address!,
        isGrey: greyIndex % 2 == 0,
      ));
      greyIndex++;
    }

    // ===== 6. لینک‌های سفارشی =====
    if (profile.custom != null && profile.custom!.isNotEmpty) {
      addSection('custom', CustomLinksSection(
        items: profile.custom!,
        isGrey: greyIndex % 2 == 0,
      ));
      greyIndex++;
    }

    // ===== 6.5 مجوزها =====
    if (profile.certificates != null && profile.certificates!.isNotEmpty) {
      addSection('certificates', CertificatesSection(
        certificates: profile.certificates!,
        isGrey: greyIndex % 2 == 0,
      ));
      greyIndex++;
    }

    // ===== بررسی خالی بودن =====
    final hasAnyContent = items.isNotEmpty;

    if (!hasAnyContent) {
      items.add(const EmptyState());
    } else {
      // ===== 7. Contact =====
      addSection('contact', ContactLayout(isGrey: greyIndex % 2 == 0));
      greyIndex++;
    }

    // ===== فوتر =====
    items.add(const BottomLayout());

    return items;
  }
  List<ToolbarItem> _generateToolbarItem(ProfileModel profile) {
    List<ToolbarItem> items = [];

    // 1. اطلاعات من
    items.add(ToolbarItem(
      text: 'اطلاعات من',
      onTap: () => _scrollToSection('header'),
    ));

    // بنرها
    if (profile.banners != null && profile.banners!.isNotEmpty) {
      items.add(ToolbarItem(
        text: 'بنرها',
        onTap: () => _scrollToSection('banners'),
      ));
    }

    // page_type
    if (profile.page_type != null && profile.page_type!.isNotEmpty) {
      final filteredTypes = profile.page_type!
          .where((type) => type != PageType.empty).toList();
      if (filteredTypes.isNotEmpty) {
        String toolbarText = 'دسته‌بندی';
        if (filteredTypes.length == 1) {
          final type = filteredTypes.first;
          if (type == PageType.menu) toolbarText = 'منو';
          else if (type == PageType.portfolio) toolbarText = 'نمونه کارها';
          else if (type == PageType.reserve) toolbarText = 'رزرو';
        }
        items.add(ToolbarItem(
          text: toolbarText,
          onTap: () => _scrollToSection('page_type'),
        ));
      }
    }

    // شماره کارت
    if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
      items.add(ToolbarItem(
        text: 'شماره کارت',
        onTap: () => _scrollToSection('bank_cards'),
      ));
    }

    // ارتباط با من
    final hasLinks = profile.links != null &&
        ((profile.links!.social ?? []).isNotEmpty ||
            (profile.links!.audio ?? []).isNotEmpty ||
            (profile.links!.video ?? []).isNotEmpty ||
            (profile.links!.messenger ?? []).isNotEmpty);

    if (hasLinks) {
      items.add(ToolbarItem(
        text: 'ارتباط با من',
        onTap: () => _scrollToSection('links'),
      ));
    }

    // آدرس
    if (profile.address != null && profile.address!.isNotEmpty) {
      items.add(ToolbarItem(
        text: 'آدرس',
        onTap: () => _scrollToSection('address'),
      ));
    }

    // لینک‌های سفارشی
    if (profile.custom != null && profile.custom!.isNotEmpty) {
      items.add(ToolbarItem(
        text: 'لینک‌های سفارشی',
        onTap: () => _scrollToSection('custom'),
      ));
    }

    // مجوزها
    if (profile.certificates != null && profile.certificates!.isNotEmpty) {
      items.add(ToolbarItem(
        text: 'مجوزها',
        onTap: () => _scrollToSection('certificates'),
      ));
    }

    return items;
  }

}
