
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/di/injection.dart';
import 'package:link_mita/core/presentation/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/bloc/profile_bloc.dart';
import 'package:link_mita/core/presentation/home/bloc/profile_event.dart';
import 'package:link_mita/core/presentation/home/bloc/profile_state.dart';
import 'package:link_mita/core/presentation/home/widget/chip_widget.dart';
import 'package:link_mita/core/presentation/home/widget/dark_mode_widget.dart';
import 'package:link_mita/core/presentation/home/widget/home_background.dart';
import 'package:link_mita/core/presentation/home/widget/toolbar_text_widget.dart';
import 'package:link_mita/core/presentation/util/launch_util.dart';
import 'package:link_mita/core/presentation/widget/image_loader.dart';
import 'package:lottie/lottie.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:link_mita/core/presentation/constant/size_constant.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:flutter_markdown/flutter_markdown.dart';

class ProfilePage extends StatefulWidget {
  final String domain;
  final String? path;

  const ProfilePage({
    super.key,
    required this.domain,
    this.path,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileBloc _profileBloc;
  final ItemScrollController _itemScrollController = ItemScrollController();


  @override
  void initState() {
    super.initState();

    debugPrint('================================');
    debugPrint('PROFILE PAGE');
    debugPrint('DOMAIN=${widget.domain}');
    debugPrint('PATH=${widget.path}');
    debugPrint('================================');

    _profileBloc = getIt<ProfileBloc>()
      ..add(
        GetProfileEvent(
          domain: widget.domain,
          path: widget.path,
        ),
      );
  }
  @override
  void dispose() {
    _profileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _profileBloc,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    return ValueListenableBuilder(
      valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
      builder: (context, _, __) {
        return Scaffold(
          appBar: _appBar(context),
          body: _body(context),
          endDrawer: _drawer(context),
        );
      },
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 32,
      titleTextStyle: Theme.of(context).textTheme.titleSmall,
      scrolledUnderElevation: 4,
      shadowColor: Colors.grey.shade50.withOpacity(0.2),
      title: _appBarContent(context),
    );
  }

  Widget _appBarContent(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String brandName = '@TmLink';
        ProfileModel? profile;

        if (state is GetProfileLoaded) {
          final profileData = state.data.data;
          if (profileData.containsKey('profile')) {
            profile = ProfileModel.fromJson(profileData['profile']);
            final name = profile?.brand_name ?? '';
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
            return _ProfileDrawer(items: _generateToolbarItem(profile));
          }
        }
        return const SizedBox.shrink();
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
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('خطا: ${state.message}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<ProfileBloc>().add(
                      GetProfileEvent(
                        domain: widget.domain,
                        path: widget.path,
                      ),
                    );
                  },
                  child: const Text('تلاش دوباره'),
                ),
              ],
            ),
          );
        }

        if (state is GetProfileLoaded) {
          final profileData = state.data.data;
          if (profileData.containsKey('profile')) {
            final profile = ProfileModel.fromJson(profileData['profile']);
            final items = _buildBodyItems(profile);

            return ScrollablePositionedList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) => items[index],
              itemScrollController: _itemScrollController,
            );
          }
          return const SizedBox.shrink();
        }

        return const SizedBox.shrink();
      },
    );
  }

  List<Widget> _buildBodyItems(ProfileModel profile) {
    List<Widget> items = [];

    // هدر پروفایل
    final hasHeaderInfo = (profile.fullname != null && profile.fullname!.isNotEmpty) ||
        (profile.bio != null && profile.bio!.isNotEmpty) ||
        (profile.phone != null && profile.phone!.isNotEmpty) ||
        (profile.logo_url != null && profile.logo_url!.isNotEmpty);

    if (hasHeaderInfo) {
      items.add(_ProfileHeader(profile: profile));
    }

    // شماره کارت
    if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
      items.add(_BankCardsSection(cards: profile.bank_cards!));
    }

    // لینک‌ها
// به این (ساده‌تر و امن‌تر)
    final hasLinks = profile.links != null &&
        ((profile.links!.social ?? []).isNotEmpty ||
            (profile.links!.audio ?? []).isNotEmpty ||
            (profile.links!.video ?? []).isNotEmpty ||
            (profile.links!.messenger ?? []).isNotEmpty);

    if (hasLinks) {
      items.add(_AllLinksSection(
        social: profile.links!.social ?? [],
        audio: profile.links!.audio ?? [],
        video: profile.links!.video ?? [],
        messenger: profile.links!.messenger ?? [],
      ));
    }

    // آدرس
    if (profile.address != null && profile.address!.isNotEmpty) {
      items.add(_LinksSection(
        title: 'آدرس',
        items: profile.address!,
        isGrey: true,
      ));
    }

    // لینک‌های سفارشی
    if (profile.custom != null && profile.custom!.isNotEmpty) {
      items.add(_CustomLinksSection(items: profile.custom!));
    }

    // اگر هیچ آیتمی وجود نداشت، پیام خالی نشون بده
    if (items.isEmpty) {
      items.add(const _EmptyState());
    }

    // فوتر همیشه در انتها
    items.add(const BottomLayout());

    return items;
  }

  List<_ToolbarItem> _generateToolbarItem(ProfileModel profile) {
    List<_ToolbarItem> items = [];
    int index = 0;

    // اطلاعات من - همیشه
    items.add(_ToolbarItem(text: 'اطلاعات من', onTap: () => _changeToIndex(index)));
    index++;

    // شماره کارت
    if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
      items.add(_ToolbarItem(text: 'شماره کارت', onTap: () => _changeToIndex(index)));
      index++;
    }

    // ارتباط با من
    final hasLinks = profile.links != null &&
        ((profile.links!.social != null && profile.links!.social!.isNotEmpty) ||
            (profile.links!.audio != null && profile.links!.audio!.isNotEmpty) ||
            (profile.links!.video != null && profile.links!.video!.isNotEmpty) ||
            (profile.links!.messenger != null && profile.links!.messenger!.isNotEmpty));

    if (hasLinks) {
      items.add(_ToolbarItem(text: 'ارتباط با من', onTap: () => _changeToIndex(index)));
      index++;
    }

    // آدرس
    if (profile.address != null && profile.address!.isNotEmpty) {
      items.add(_ToolbarItem(text: 'آدرس', onTap: () => _changeToIndex(index)));
      index++;
    }

    // لینک‌های سفارشی
    if (profile.custom != null && profile.custom!.isNotEmpty) {
      items.add(_ToolbarItem(text: 'لینک‌های سفارشی', onTap: () => _changeToIndex(index)));
      index++;
    }

    return items;
  }

  void _changeToIndex(int i) {
    _itemScrollController.scrollTo(
      index: i,
      duration: const Duration(milliseconds: 300),
    );
  }
}

// ===== وضعیت خالی =====
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'هیچ اطلاعاتی برای نمایش وجود ندارد',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== هدر پروفایل =====
class _ProfileHeader extends StatelessWidget {
  final ProfileModel profile;

  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    return HomeBackground(
      child: ResponsiveRowColumn(
        columnMainAxisAlignment: MainAxisAlignment.center,
        columnSpacing: 32,
        rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
        layout: context.isDisplayLargeThanTablet
            ? ResponsiveRowColumnType.ROW
            : ResponsiveRowColumnType.COLUMN,
        children: [
          ResponsiveRowColumnItem(
            rowFlex: 4,
            columnOrder: 1,
            child: _rightLayout(context),
          ),
          ResponsiveRowColumnItem(
            rowFlex: 5,
            columnOrder: 2,
            child: _leftLayout(context),
          ),
        ],
      ),
    );
  }

  Widget _rightLayout(BuildContext context) {
    final logoUrl = profile.logo_url ?? '';
    if (logoUrl.isEmpty) return const SizedBox.shrink();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
      ),
      child: ImageLoader(
        logoUrl,
        height: context.isDisplayLargeThanTablet ? 340 : 280,
        color: context.isDarkMode ? Colors.white : Colors.black,
        fit: BoxFit.cover,
        useLoading: true,
      ),
    );
  }

  Widget _leftLayout(BuildContext context) {
    final fullname = profile.fullname ?? '';
    final bio = profile.bio ?? '';
    final phone = profile.phone ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (fullname.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Lottie.asset('assets/lottie/lo_hello.json', width: 70),
              Text(
                fullname,
                style: context.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
                textScaleFactor: context.titleScaleFactor,
              ),
            ],
          ),
        if (fullname.isNotEmpty) GapConstant.h16,
        if (bio.isNotEmpty)
          Text(
            textAlign: TextAlign.end,
            bio,
            style: context.bodyMedium,
          ),
        if (bio.isNotEmpty) GapConstant.h16,
        if (phone.isNotEmpty)
          Text(
            textAlign: TextAlign.end,
            phone,
            style: context.bodyMedium,
          ),
        if (phone.isNotEmpty) GapConstant.h16,
        if (phone.isNotEmpty)
          _buttonConnect(context),
      ],
    );
  }

  Widget _buttonConnect(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = context.isDarkMode;

    final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;

    return SizedBox(
      height: 56,
      width: 190,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: buttonColor,
          foregroundColor: isDark ? Colors.white : Colors.black87,
          overlayColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: borderColor,
              width: 0.5,
            ),
          ),
        ),
        onPressed: () {
          // action
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_add_alt_1,
              size: 20,
              color: isDark ? Colors.white : Colors.black87,
            ),
            GapConstant.w8,
            Text(
              'ذخیره در مخاطبین',
              style: context.bodyMedium?.copyWith(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== بخش لینک‌ها =====
class _AllLinksSection extends StatelessWidget {
  final List<ProfileLinkModel> social;
  final List<ProfileLinkModel> audio;
  final List<ProfileLinkModel> video;
  final List<ProfileLinkModel> messenger;

  const _AllLinksSection({
    required this.social,
    required this.audio,
    required this.video,
    required this.messenger,
  });

  @override
  Widget build(BuildContext context) {
    final allLinks = [
      ...social,
      ...audio,
      ...video,
      ...messenger,
    ];

    if (allLinks.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: false,
      child: Column(
        children: [
          const ChipWidget(text: 'ارتباط با من'),
          GapConstant.h56,
          Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 32,
            spacing: context.isDisplayLargeThanTablet ? 64 : 32,
            children: allLinks.map((link) => _LinkItem(link: link)).toList(),
          ),
        ],
      ),
    );
  }
}

// ===== دراور =====
class _ProfileDrawer extends StatelessWidget {
  final List<_ToolbarItem> items;

  const _ProfileDrawer({required this.items});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          GapConstant.h16,
          ...items
              .map(
                (e) => ListTile(
              title: Text(e.text),
              onTap: () => _onItemClicked(e, context),
            ),
          )
              .toList(),
          GapConstant.h8,
          const Divider(thickness: 0.4),
          GapConstant.h8,
          _switchTheme(context),
        ],
      ),
    );
  }

  void _onItemClicked(_ToolbarItem e, BuildContext context) {
    Scaffold.of(context).closeEndDrawer();
    e.onTap?.call();
  }

  Widget _switchTheme(BuildContext context) {
    return ListTile(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('تغییر تم', style: context.bodyLarge),
          const DarkModeWidget(),
        ],
      ),
      onTap: () {
        context.setDarkOrLight();
      },
    );
  }
}

class _ToolbarItem {
  final String text;
  final GestureTapCallback? onTap;

  _ToolbarItem({required this.text, this.onTap});
}

// ===== سکشن بانک‌ها =====
class _BankCardsSection extends StatelessWidget {
  final List<BankCardModel> cards;

  const _BankCardsSection({required this.cards});

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: true,
      child: Column(
        children: [
          const ChipWidget(text: 'شماره کارت'),
          GapConstant.h56,
          _listCards(context),
        ],
      ),
    );
  }

  Widget _listCards(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 24,
      spacing: 24,
      children: cards.map((card) => _BankCardItem(card: card)).toList(),
    );
  }
}

class _BankCardItem extends StatelessWidget {
  final BankCardModel card;

  const _BankCardItem({required this.card});

  void _copyToClipboard(BuildContext context, String text, String label) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label کپی شد!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final cardNumber = card.card_number ?? '';
    final shabaNumber = card.shaba_number ?? '';
    final nameFa = card.name_fa ?? '';
    final fullname = card.fullname ?? '';

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 390),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onInverseSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
            width: 0.4,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 4),
              spreadRadius: 2,
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (card.icon_url != null && card.icon_url!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  card.icon_url!,
                  width: 42,
                  height: 42,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 32,
                      height: 32,
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Icons.credit_card,
                        size: 20,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            if (card.icon_url != null && card.icon_url!.isNotEmpty)
              GapConstant.h28,
            if (cardNumber.isNotEmpty)
              Row(
                children: [
                  IconButton(
                    onPressed: () =>
                        _copyToClipboard(context, cardNumber, 'شماره کارت'),
                    icon: const Icon(Icons.copy, size: 20),
                    tooltip: 'کپی شماره کارت',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                  GapConstant.w8,
                  Expanded(
                    child: Text(
                      cardNumber,
                      style: context.titleLarge,
                      textScaleFactor: context.titleScaleFactor,
                    ),
                  ),
                ],
              ),
            if (cardNumber.isNotEmpty) GapConstant.h16,
            if (cardNumber.isNotEmpty)
              Container(color: Colors.grey.shade600, width: 120, height: 2),
            if (cardNumber.isNotEmpty) GapConstant.h16,
            if (shabaNumber.isNotEmpty)
              Row(
                children: [
                  IconButton(
                    onPressed: () =>
                        _copyToClipboard(context, shabaNumber, 'شماره شبا'),
                    icon: const Icon(Icons.copy, size: 20),
                    tooltip: 'کپی شماره شبا',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                  GapConstant.w8,
                  Expanded(child: Text(shabaNumber)),
                ],
              ),
            if (shabaNumber.isNotEmpty) GapConstant.h8,
            if (nameFa.isNotEmpty || fullname.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (nameFa.isNotEmpty)
                    Text(
                      nameFa,
                      style: context.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (fullname.isNotEmpty)
                    Text(
                      fullname,
                      style: context.bodySmall,
                      textAlign: TextAlign.end,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ===== سکشن لینک‌ها =====
class _LinksSection extends StatelessWidget {
  final String title;
  final List<ProfileLinkModel> items;
  final bool isGrey;

  const _LinksSection({
    required this.title,
    required this.items,
    required this.isGrey,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          ChipWidget(text: title),
          GapConstant.h56,
          Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 32,
            spacing: context.isDisplayLargeThanTablet ? 64 : 32,
            children: items.map((link) => _LinkItem(link: link)).toList(),
          ),
        ],
      ),
    );
  }
}

class _LinkItem extends StatelessWidget {
  final ProfileLinkModel link;

  const _LinkItem({required this.link});

  @override
  Widget build(BuildContext context) {
    const double tabletSize = 84;
    const double phoneSize = 64;
    const double borderRadius = 16;
    final isDark = context.isDarkMode;

    final iconUrl = link.icon_url ?? '';
    final nameFa = link.name_fa ?? '';
    final linkUrl = link.link_url ?? '';

    return GestureDetector(
      onTap: () {
        if (linkUrl.isNotEmpty) {
          LaunchUtil.launchWeb(linkUrl);
        }
      },
      child: Column(
        children: [
          if (iconUrl.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius),
                child: ImageLoader(
                  iconUrl,
                  width: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
                  height: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
                ),
              ),
            ),
          if (iconUrl.isNotEmpty) GapConstant.h16,
          if (nameFa.isNotEmpty)
            Text(
              nameFa,
              style: context.bodyMedium,
              textAlign: TextAlign.center,
              textScaleFactor: context.titleScaleFactor,
            ),
        ],
      ),
    );
  }
}

// ===== سکشن لینک‌های سفارشی =====
class _CustomLinksSection extends StatelessWidget {
  final List<ProfileLinkModel> items;

  const _CustomLinksSection({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: false,
      child: Column(
        children: [
          const ChipWidget(text: 'لینک‌های سفارشی'),
          GapConstant.h56,
          _listCustomLinks(context),
        ],
      ),
    );
  }

  Widget _listCustomLinks(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 24,
      spacing: 24,
      children: items.map((link) => _CustomLinkItem(link: link)).toList(),
    );
  }
}

class _CustomLinkItem extends StatelessWidget {
  final ProfileLinkModel link;

  const _CustomLinkItem({required this.link});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final nameFa = link.name_fa ?? '';
    final iconUrl = link.icon_url ?? '';
    final linkUrl = link.link_url ?? '';

    String displayText = nameFa;
    if (displayText.length > 100) {
      displayText = displayText.substring(0, 100);
    }

    return InkWell(
      onTap: () {
        if (linkUrl.isNotEmpty) {
          LaunchUtil.launchWeb(linkUrl);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390, minHeight: 100),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onInverseSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
              width: 0.4,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 4),
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (displayText.isNotEmpty)
                Flexible(
                  child: Text(
                    displayText,
                    style: context.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textScaleFactor: context.titleScaleFactor,
                    maxLines: 10,
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.end,
                  ),
                ),
              if (displayText.isNotEmpty) GapConstant.w16,
              if (iconUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    iconUrl,
                    width: 42,
                    height: 42,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 42,
                        height: 42,
                        color: Colors.grey.shade300,
                        child: const Icon(
                          Icons.link,
                          size: 24,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== فوتر =====
class BottomLayout extends StatelessWidget {
  const BottomLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      color: Theme.of(context).colorScheme.background,
      child: Center(
        child: MarkdownBody(
          data:
          'Created with ❤️ by [heydarlouam](https://heydarlouam.ir/) ©TmGroup 2026',
          onTapLink: (text, href, title) {
            LaunchUtil.launchWeb(href);
          },
          styleSheet: MarkdownStyleSheet(
            textAlign: WrapAlignment.center,
            p: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontSize: 14,
            ),
            a: TextStyle(
              color: isDark ? Colors.lightBlueAccent : Theme.of(context).primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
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
//   @override
//   void initState() {
//     super.initState();
//     debugPrint('INIT URI profile = ${Uri.base}');
//
//     _profileBloc = getIt<ProfileBloc>()..add(
//         GetProfileEvent(
//           domain: widget.domain,
//           path: widget.path,
//         )
//     );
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
//
//         if (state is GetProfileLoaded) {
//
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             final profile = ProfileModel.fromJson(profileData['profile']);
//             final name = profile.brand_name;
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
//                 if (context.isDisplayLargeThanTablet) _toolbarItems(context),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _toolbarItems(BuildContext context) {
//     final items = _generateToolbarItem().reversed.toList();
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
//     return _ProfileDrawer(items: _generateToolbarItem());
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
//                 Text('خطا: ${state.message}'),
//                 const SizedBox(height: 16),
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
//
//         if (state is GetProfileLoaded) {
//           // استخراج profile از data
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             final profile = ProfileModel.fromJson(profileData['profile']);
//             return ScrollablePositionedList.builder(
//               itemCount: _bodyItems(profile).length,
//               itemBuilder: (context, index) =>
//               _bodyItems(profile)[index],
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
//   List<Widget> _bodyItems(ProfileModel profile) => [
//     _ProfileHeader(profile: profile),
//
//     // ۱. شماره کارت
//     _BankCardsSection(cards: profile.bank_cards),
//
//     // ۲. همه لینک‌ها با هم (social, audio, video, messenger)
//     _AllLinksSection(
//       social: profile.links.social,
//       audio: profile.links.audio,
//       video: profile.links.video,
//       messenger: profile.links.messenger,
//     ),
//
//     // ۳. آدرس
//     _LinksSection(
//       title: 'آدرس',
//       items: profile.address,
//       isGrey: true,
//     ),
//
//     // ۴. لینک‌های سفارشی
//     _CustomLinksSection(items: profile.custom),
//
//     BottomLayout(),
//   ];
//
//   List<_ToolbarItem> _generateToolbarItem() {
//     return [
//       _ToolbarItem(text: 'اطلاعات من', onTap: () => _changeToIndex(0)),
//       _ToolbarItem(text: 'شماره کارت', onTap: () => _changeToIndex(1)),
//       _ToolbarItem(text: 'ارتباط با من', onTap: () => _changeToIndex(2)),
//       _ToolbarItem(text: 'آدرس', onTap: () => _changeToIndex(3)),
//       _ToolbarItem(text: 'لینک‌های سفارشی', onTap: () => _changeToIndex(4)),
//     ];
//   }
//
//   void _changeToIndex(int i) {
//     _itemScrollController.scrollTo(
//       index: i,
//       duration: const Duration(milliseconds: 300),
//     );
//   }
// }
//
//
//
// // ===== هدر پروفایل با HomeBackground =====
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
//     return ConstrainedBox(
//       constraints: BoxConstraints(
//         maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
//       ),
//       child: ImageLoader(
//         profile.logo_url,
//         height: context.isDisplayLargeThanTablet ? 340 : 280,
//         color: context.isDarkMode ? Colors.white : Colors.black,
//         fit: BoxFit.cover,
//         useLoading: true, // فعال بودن لودینگ
//       ),
//     );
//   }
//
//   Widget _leftLayout(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.end,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             Lottie.asset('assets/lottie/lo_hello.json', width: 70),
//
//             Text(
//               profile.fullname,
//               style: context.displaySmall?.copyWith(
//                 fontWeight: FontWeight.w900,
//               ),
//               textScaleFactor: context.titleScaleFactor,
//             ),
//           ],
//         ),
//         GapConstant.h16,
//         Text(
//           textAlign: TextAlign.end,
//           profile.bio ?? 'No bio',
//           style: context.bodyMedium,
//         ),
//         GapConstant.h16,
//         Text(
//           textAlign: TextAlign.end,
//           profile.phone,
//           style: context.bodyMedium,
//         ),
//
//         GapConstant.h16,
//         _buttonConnect(context),
//       ],
//     );
//   }
//
//   Widget _buttonConnect(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//     final isDark = context.isDarkMode;
//
//     // مثل isGrey: true در HomeBackground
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
//           overlayColor: Colors.transparent, // ← حذف اثر hover
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//             side: BorderSide(
//               color: borderColor,
//               width: 0.5,
//             ),
//           ),
//         ),
//         onPressed: () {
//           // action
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
// }
//
//
// // ===== بخش لینک‌ها (همه با هم) =====
// class _AllLinksSection extends StatelessWidget {
//   final List<ProfileLinkModel> social;
//   final List<ProfileLinkModel> audio;
//   final List<ProfileLinkModel> video;
//   final List<ProfileLinkModel> messenger;
//
//   const _AllLinksSection({
//     required this.social,
//     required this.audio,
//     required this.video,
//     required this.messenger,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     // جمع کردن همه لینک‌ها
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
//       isGrey: false,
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
//                   title: Text(e.text),
//                   onTap: () => _onItemClicked(e, context),
//                 ),
//               )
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
// // ===== سکشن بانک‌ها با HomeBackground =====
// class _BankCardsSection extends StatelessWidget {
//   final List<BankCardModel> cards;
//
//   const _BankCardsSection({required this.cards});
//
//   @override
//   Widget build(BuildContext context) {
//     if (cards.isEmpty) return const SizedBox.shrink();
//
//     return HomeBackground(
//       isGrey: true,
//       child: Column(
//         children: [
//           const ChipWidget(text: 'شماره کارت'),
//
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
//             ClipRRect(
//               borderRadius: BorderRadius.circular(12),
//               child: Image.network(
//                 card.icon_url,
//                 width: 42,
//                 height: 42,
//                 errorBuilder: (context, error, stackTrace) {
//                   return Container(
//                     width: 32,
//                     height: 32,
//                     color: Colors.grey.shade300,
//                     child: const Icon(
//                       Icons.credit_card,
//                       size: 20,
//                       color: Colors.grey,
//                     ),
//                   );
//                 },
//               ),
//             ),
//             GapConstant.h28,
//             // شماره کارت با دکمه کپی
//             Row(
//               children: [
//                 IconButton(
//                   onPressed: () =>
//                       _copyToClipboard(context, card.card_number, 'شماره کارت'),
//                   icon: const Icon(Icons.copy, size: 20),
//                   tooltip: 'کپی شماره کارت',
//                   constraints: const BoxConstraints(),
//                   padding: const EdgeInsets.all(4),
//                 ),
//                 GapConstant.w8,
//                 Expanded(
//                   child: Text(
//                     card.card_number,
//                     style: context.titleLarge,
//                     textScaleFactor: context.titleScaleFactor,
//                   ),
//                 ),
//               ],
//             ),
//             GapConstant.h16,
//             Container(color: Colors.grey.shade600, width: 120, height: 2),
//             GapConstant.h16,
//             // شماره شبا با دکمه کپی
//             Row(
//               children: [
//                 IconButton(
//                   onPressed: () =>
//                       _copyToClipboard(context, card.shaba_number, 'شماره شبا'),
//                   icon: const Icon(Icons.copy, size: 20),
//                   tooltip: 'کپی شماره شبا',
//                   constraints: const BoxConstraints(),
//                   padding: const EdgeInsets.all(4),
//                 ),
//                 GapConstant.w8,
//                 Expanded(child: Text(card.shaba_number)),
//               ],
//             ),
//             GapConstant.h8,
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   card.name_fa,
//                   style: context.bodyMedium?.copyWith(
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 Text(
//                   card.fullname,
//                   style: context.bodySmall,
//                   textAlign: TextAlign.end,
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// class _LinksSection extends StatelessWidget {
//   final String title;
//   final List<ProfileLinkModel> items;
//   final bool isGrey;
//
//   const _LinksSection({
//     required this.title,
//     required this.items,
//     required this.isGrey,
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
//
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
//     return GestureDetector(
//       onTap: () => LaunchUtil.launchWeb(link.link_url),
//
//
//       child: Column(
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(borderRadius),
//               boxShadow: [
//                 BoxShadow(
//                   color: isDark
//                       ? Colors.black.withOpacity(0.3)
//                       : Colors.grey.withOpacity(0.2),
//                   blurRadius: 8,
//                   offset: const Offset(0, 4),
//                   spreadRadius: 2,
//                 ),
//               ],
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(borderRadius),
//               child: ImageLoader(
//                 link.icon_url,
//                 width: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
//                 height: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
//               ),
//             ),
//           ),
//           GapConstant.h16,
//           Text(
//             link.name_fa,
//             style: context.bodyMedium,
//             textAlign: TextAlign.center,
//             textScaleFactor: context.titleScaleFactor,
//           ),
//         ],
//       ),
//     );
//   }
// }
// // ===== سکشن لینک‌های سفارشی =====
// class _CustomLinksSection extends StatelessWidget {
//   final List<ProfileLinkModel> items;
//
//   const _CustomLinksSection({required this.items});
//
//   @override
//   Widget build(BuildContext context) {
//     if (items.isEmpty) return const SizedBox.shrink();
//
//     return HomeBackground(
//       isGrey: false,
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
//     String displayText = link.name_fa;
//     if (displayText.length > 100) {
//       displayText = displayText.substring(0, 100);
//     }
//
//     return InkWell(
//       onTap: () => LaunchUtil.launchWeb(link.link_url),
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
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Flexible(
//                 child: Text(
//                   displayText,
//                   style: context.titleMedium?.copyWith(
//                     fontWeight: FontWeight.w600,
//                   ),
//                   textScaleFactor: context.titleScaleFactor,
//                   maxLines: 10,
//                   overflow: TextOverflow.visible,
//                   textAlign: TextAlign.end,
//                 ),
//               ),
//               GapConstant.w16,
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: Image.network(
//                   link.icon_url,
//                   width: 42,
//                   height: 42,
//                   errorBuilder: (context, error, stackTrace) {
//                     return Container(
//                       width: 42,
//                       height: 42,
//                       color: Colors.grey.shade300,
//                       child: const Icon(
//                         Icons.link,
//                         size: 24,
//                         color: Colors.grey,
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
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