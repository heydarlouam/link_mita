// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/di/injection.dart';
// import 'package:responsive_framework/responsive_framework.dart';
//
// import 'config/router/router.dart';
// import 'config/theme/theme.dart';
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   LicenseRegistry.addLicense(() async* {
//
//     yield LicenseEntryWithLineBreaks(['dummy'], '');
//   });
//
//
//   configureDependencies();
//
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   MyApp({super.key});
//
//   final _appRouter = AppRouter();
//
//   @override
//   Widget build(BuildContext context) {
//     return AdaptiveTheme(
//       light: buildThemeData(context: context),
//       dark: buildThemeData(context: context, isDarkTheme: true),
//       initial: AdaptiveThemeMode.dark,
//       builder: (theme, darkTheme) => MaterialApp.router(
//         debugShowCheckedModeBanner: false,
//         title: 'tmlink',
//         theme: theme,
//         darkTheme: darkTheme,
//         routerConfig: _appRouter.config(),
//         builder: (context, child) => ResponsiveBreakpoints.builder(
//           breakpoints: [
//             const Breakpoint(start: 0, end: 360, name: 'SMALL_MOBILE'),
//             const Breakpoint(start: 361, end: 450, name: MOBILE),
//             const Breakpoint(start: 451, end: 800, name: TABLET),
//             const Breakpoint(start: 801, end: 1920, name: DESKTOP),
//             const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
//           ],
//           child: child!,
//         ),
//       ),
//     );
//   }
// }import 'package:flutter/material.dart';
//
// class ImageLoader extends StatefulWidget {
//   final String url;
//   final bool useLoading;
//   final double? width;
//   final double? height;
//   final BoxFit? fit;
//   final Color? color;
//
//   const ImageLoader(
//       this.url, {
//         super.key,
//         this.useLoading = true,
//         this.width,
//         this.height,
//         this.fit,
//         this.color,
//       });
//
//   @override
//   State<ImageLoader> createState() => _ImageLoaderState();
// }
//
// class _ImageLoaderState extends State<ImageLoader> {
//   late var image = Image.network(
//     widget.url,
//     width: widget.width,
//     height: widget.height,
//     fit: widget.fit,
//     color: widget.color,
//     colorBlendMode: widget.color == null ? null : BlendMode.srcATop,
//     loadingBuilder: !widget.useLoading
//         ? null
//         : (context, child, loadingProgress) {
//       if (loadingProgress == null) return child;
//
//       return Center(
//         child: CircularProgressIndicator.adaptive(
//           value: loadingProgress.expectedTotalBytes != null
//               ? loadingProgress.cumulativeBytesLoaded /
//               loadingProgress.expectedTotalBytes!
//               : null,
//         ),
//       );
//     },
//   );
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     precacheImage(image.image, context);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return image;
//   }
// }import 'package:url_launcher/url_launcher.dart';
//
// class LaunchUtil {
//   static Future<void> launchWeb(String? url) async {
//     if (url == null) return;
//
//     final uri = Uri.parse(url);
//
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, webOnlyWindowName: '_blank');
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
// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:auto_route/auto_route.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:link_mita/core/presentation/home/bloc/home_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/home_state.dart';
// import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
// import '../../../../core/presentation/constant/gap_constant.dart';
// import '../../../../core/presentation/constant/size_constant.dart';
// import '../../../../core/presentation/extensions/build_context_extension.dart';
// import '../../../../core/presentation/extensions/responsive_extension.dart';
// import '../../../../core/di/injection.dart';
// import '../../../data/models/home_response_model.dart';
// import '../bloc/home_bloc.dart';
// import '../layout/about_me_layout.dart';
// import '../layout/article_layout.dart';
// import '../layout/bottom_layout.dart';
// import '../layout/contact_layout.dart';
// import '../layout/header_layout.dart';
// import '../layout/projects_layout.dart';
// import '../layout/services_layout.dart';
// import '../layout/skills_layout.dart';
// import '../widget/dark_mode_widget.dart';
// import '../widget/toolbar_text_widget.dart';
//
// @RoutePage()
// class HomePage extends StatefulWidget implements AutoRouteWrapper {
//   const HomePage({super.key});
//
//   @override
//   State<HomePage> createState() => _HomePageState();
//
//   @override
//   Widget wrappedRoute(BuildContext context) {
//     return BlocProvider(
//       create: (context) => getIt<HomeBloc>()..add(GetHomeDataEvent()),
//       child: this,
//     );
//   }
// }
//
// class _HomePageState extends State<HomePage> {
//   final ItemScrollController _itemScrollController = ItemScrollController();
//
//   @override
//   Widget build(BuildContext context) {
//     return ValueListenableBuilder(
//       valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
//       builder: (context, __, ___) {
//         return Scaffold(
//           appBar: _appBar(context),
//           body: _body(),
//           endDrawer: _drawer(context),
//         );
//       },
//     );
//   }
//
//   AppBar _appBar(BuildContext context) {
//     return AppBar(
//       centerTitle: false,
//       titleSpacing: 32,
//       titleTextStyle: Theme.of(context).textTheme.titleSmall,
//       scrolledUnderElevation: 4,
//       shadowColor: Colors.grey.shade50.withOpacity(0.2),
//       title: _appBarContent(context),
//     );
//   }
//
//   Widget _appBarContent(BuildContext context) {
//     return Center(
//       child: ConstrainedBox(
//         constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               '@TmLink',
//               style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                 fontWeight: FontWeight.w900,
//               ),
//             ),
//             if (context.isDisplayLargeThanTablet) _toolbarItems(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _toolbarItems() {
//     return Row(
//       children: [
//         ..._generateToolbarItem()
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
//     return _HomeDrawer(
//       items: _generateToolbarItem(),
//     );
//   }
//
//   Widget _body() {
//     return BlocBuilder<HomeBloc, HomeState>(
//       builder: (context, state) {
//         if (state is GetHomeLoading) {
//           return const Center(child: CircularProgressIndicator.adaptive());
//         }
//
//         if (state is GetHomeError) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text('Error: ${state.message}'),
//                 const SizedBox(height: 16),
//                 ElevatedButton(
//                   onPressed: () {
//                     context.read<HomeBloc>().add(GetHomeDataEvent());
//                   },
//                   child: const Text('Retry'),
//                 ),
//               ],
//             ),
//           );
//         }
//
//         if (state is GetHomeLoaded) {
//           return ScrollablePositionedList.builder(
//             itemCount: _bodyItems(state.data).length,
//             itemBuilder: (context, index) => _bodyItems(state.data)[index],
//             itemScrollController: _itemScrollController,
//           );
//         }
//
//         return const SizedBox.shrink();
//       },
//     );
//   }
//
//   List<Widget> _bodyItems(HomeResponseModel data) => [
//     HomeHeaderLayout(header: data.header),
//     AboutMeLayout(aboutMe: data.aboutMe),
//     ServicesLayout(services: data.services),
//     SkillsLayout(skills: data.skills),
//     ProjectsLayout(projects: data.projects),
//     ArticleLayout(article: data.article),
//     ContactLayout(contact: data.contact),
//     BottomLayout(bottom: data.bottom),
//   ];
//
//   List<_ToolbarItem> _generateToolbarItem() {
//     return [
//       _ToolbarItem(text: 'About', onTap: () => _changeToIndex(1)),
//       _ToolbarItem(text: 'Services', onTap: () => _changeToIndex(2)),
//       _ToolbarItem(text: 'Skills', onTap: () => _changeToIndex(3)),
//       _ToolbarItem(text: 'Projects', onTap: () => _changeToIndex(4)),
//       _ToolbarItem(text: 'Blog', onTap: () => _changeToIndex(5)),
//       _ToolbarItem(text: 'Contact', onTap: () => _changeToIndex(6)),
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
// class _HomeDrawer extends StatelessWidget {
//   final List<_ToolbarItem> items;
//
//   const _HomeDrawer({
//     required this.items,
//   });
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
//           const Divider(
//             thickness: 0.4,
//           ),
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
//           Text(
//             'Switch theme',
//             style: context.bodyLarge,
//           ),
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
//   _ToolbarItem({
//     required this.text,
//     this.onTap,
//   });
// }import 'package:flutter/material.dart';
// import 'package:link_mita/core/data/models/home_skills_item_response_model.dart';
// import 'package:link_mita/core/data/models/home_skills_response_model.dart';
// import 'package:link_mita/core/presentation/constant/gap_constant.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
// import 'package:link_mita/core/presentation/home/widget/chip_widget.dart';
// import 'package:link_mita/core/presentation/home/widget/home_background.dart';
//
//
// import '../../../../core/presentation/widget/image_loader.dart';
//
// class SkillsLayout extends StatelessWidget {
//   final HomeSkillsResponseModel skills;
//
//   const SkillsLayout({
//     super.key,
//     required this.skills,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       isGrey: true,
//       child: Column(
//         children: [
//           const ChipWidget(
//             text: 'Skills',
//           ),
//           GapConstant.h24,
//           Text(
//             skills.text,
//             style: context.bodyLarge,
//             textAlign: TextAlign.center,
//           ),
//           GapConstant.h32,
//           _listSkills(context),
//         ],
//       ),
//     );
//   }
//
//   Widget _listSkills(BuildContext context) {
//     var items = skills.items;
//
//     return Wrap(
//       alignment: WrapAlignment.center,
//       runSpacing: 32,
//       spacing: context.isDisplayLargeThanTablet ? 64 : 32,
//       children: items
//           .map(
//             (e) => _SkillsItem(
//           item: e,
//         ),
//       )
//           .toList(),
//     );
//   }
// }
//
// class _SkillsItem extends StatelessWidget {
//   final HomeSkillsItemResponseModel item;
//
//   const _SkillsItem({
//     required this.item,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     const double tabletSize = 84;
//     const double phoneSize = 64;
//
//     return Column(
//       children: [
//         ImageLoader(
//           item.image,
//           width: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
//           height: context.isDisplayLargeThanTablet ? tabletSize : phoneSize,
//         ),
//         GapConstant.h16,
//         Text(
//           item.text,
//           style: context.bodyMedium,
//           textAlign: TextAlign.center,
//           textScaleFactor: context.titleScaleFactor,
//         ),
//       ],
//     );
//   }
// }
// import 'package:collection/collection.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:link_mita/core/data/models/home_services_item_response_model.dart';
// import 'package:link_mita/core/data/models/home_services_response_model.dart';
// import 'package:link_mita/core/presentation/constant/gap_constant.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
//
// import '../widget/chip_widget.dart';
// import '../widget/home_background.dart';
//
// class ServicesLayout extends StatelessWidget {
//   final HomeServicesResponseModel services;
//
//   const ServicesLayout({
//     super.key,
//     required this.services,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       child: Column(
//         children: [
//           const ChipWidget(
//             text: 'Services',
//           ),
//           GapConstant.h24,
//           Text(
//             services.text,
//             style: context.bodyLarge,
//           ),
//           GapConstant.h32,
//           _listServies(),
//         ],
//       ),
//     );
//   }
//
//   Widget _listServies() {
//     var items = services.items;
//
//     return Wrap(
//       alignment: WrapAlignment.center,
//       runSpacing: 24,
//       spacing: 24,
//       children: items.mapIndexed((i, e) {
//         return _ServicesItem(
//           item: e,
//         );
//       }).toList(),
//     );
//   }
// }
//
// class _ServicesItem extends StatelessWidget {
//   final HomeServicesItemResponseModel item;
//
//   const _ServicesItem({
//     required this.item,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return ConstrainedBox(
//       constraints: const BoxConstraints(maxWidth: 290),
//       child: Container(
//         decoration: context.radiusBorderDecoration.copyWith(
//           color: Theme.of(context).colorScheme.onInverseSurface,
//         ),
//         padding: const EdgeInsets.all(32),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             SvgPicture.network(
//               item.icon,
//               width: 32,
//               height: 32,
//               colorFilter: ColorFilter.mode(
//                 context.colorScheme.onSurface,
//                 BlendMode.srcIn,
//               ),
//             ),
//             GapConstant.h96,
//             Text(
//               item.title,
//               style: context.titleLarge,
//               textScaleFactor: context.titleScaleFactor,
//             ),
//             GapConstant.h16,
//             Container(
//               color: Colors.grey.shade600,
//               width: 64,
//               height: 2,
//             ),
//             GapConstant.h16,
//             Text(
//               item.description,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// import 'package:collection/collection.dart';
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/data/models/home_projects_item_response_model.dart';
// import 'package:link_mita/core/data/models/home_projects_response_model.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
// import 'package:link_mita/core/presentation/util/launch_util.dart';
//
// import 'package:responsive_framework/responsive_framework.dart';
//
// import '../../../../core/presentation/constant/gap_constant.dart';
// import '../../../../core/presentation/widget/image_loader.dart';
// import '../widget/chip_widget.dart';
// import '../widget/home_background.dart';
//
// class ProjectsLayout extends StatelessWidget {
//   final HomeProjectsResponseModel projects;
//
//   const ProjectsLayout({
//     super.key,
//     required this.projects,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       child: Column(
//         children: [
//           const ChipWidget(
//             text: 'Projects',
//           ),
//           GapConstant.h24,
//           Text(
//             projects.text,
//             style: context.bodyLarge,
//             textAlign: TextAlign.center,
//           ),
//           GapConstant.h16,
//           _listProjects(),
//         ],
//       ),
//     );
//   }
//
//   Widget _listProjects() {
//     return Column(
//       children: projects.items
//           .mapIndexed(
//             (i, e) => _ProjectItem(
//           item: e,
//           isEven: i % 2 == 0,
//         ),
//       )
//           .toList(),
//     );
//   }
// }
//
// class _ProjectItem extends StatelessWidget {
//   final HomeProjectsItemResponseModel item;
//   final bool isEven;
//
//   const _ProjectItem({
//     required this.item,
//     required this.isEven,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     var isRow = context.isDisplayLargeThanTablet;
//
//     return Container(
//       margin: const EdgeInsets.only(top: 32),
//       decoration: context.radiusBorderDecoration,
//       child: ResponsiveRowColumn(
//         rowCrossAxisAlignment: CrossAxisAlignment.start,
//         layout: isRow
//             ? ResponsiveRowColumnType.ROW
//             : ResponsiveRowColumnType.COLUMN,
//         children: [
//           ResponsiveRowColumnItem(
//             rowFlex: 1,
//             rowOrder: isEven ? 1 : 2,
//             child: _image(context, !isRow),
//           ),
//           ResponsiveRowColumnItem(
//             rowFlex: 1,
//             rowOrder: !isEven ? 1 : 2,
//             child: _text(context),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _image(BuildContext context, bool isColumn) {
//     const radius = Radius.circular(12);
//     const radiusZero = Radius.zero;
//
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.only(
//           topLeft: isColumn
//               ? radius
//               : isEven
//               ? radius
//               : radiusZero,
//           bottomLeft: isColumn
//               ? radiusZero
//               : isEven
//               ? radius
//               : radiusZero,
//           topRight: isColumn
//               ? radius
//               : !isEven
//               ? radius
//               : radiusZero,
//           bottomRight: isColumn
//               ? radiusZero
//               : !isEven
//               ? radius
//               : radiusZero,
//         ),
//         color: context.colorScheme.onInverseSurface,
//       ),
//       padding: const EdgeInsets.all(32),
//       child: ConstrainedBox(
//         constraints: BoxConstraints(
//           maxHeight: !isColumn ? 400 : 340,
//           minWidth: context.screenWidth,
//         ),
//         child: ImageLoader(
//           item.image,
//           height: context.isDisplayLargeThanTablet ? null : 200,
//         ),
//       ),
//     );
//   }
//
//   Widget _text(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(48),
//       child: Column(
//         mainAxisSize: MainAxisSize.max,
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             item.name,
//             style: context.titleLarge?.copyWith(
//               fontWeight: FontWeight.bold,
//             ),
//             textScaleFactor: context.titleScaleFactor,
//           ),
//           GapConstant.h24,
//           Text(
//             item.description,
//             style: context.bodyMedium,
//           ),
//           GapConstant.h32,
//           _technologies(),
//           GapConstant.h56,
//           _openIcon(),
//         ],
//       ),
//     );
//   }
//
//   Widget _technologies() {
//     return Wrap(
//       spacing: 8,
//       runSpacing: 8,
//       children: item.technologies
//           .map(
//             (e) => ChipWidget(text: e),
//       )
//           .toList(),
//     );
//   }
//
//   Widget _openIcon() {
//     return IconButton(
//       onPressed: () {
//         LaunchUtil.launchWeb(item.link);
//       },
//       icon: const Icon(Icons.open_in_new),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:link_mita/core/data/models/home_header_response_model.dart';
// import 'package:lottie/lottie.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
//
// import 'package:responsive_framework/responsive_framework.dart';
//
// import '../../../../core/presentation/constant/gap_constant.dart';
// import '../../../../core/presentation/util/launch_util.dart';
// import '../../../../core/presentation/widget/image_loader.dart';
// import '../widget/home_background.dart';
//
// class HomeHeaderLayout extends StatelessWidget {
//   final HomeHeaderResponseModel header;
//
//   const HomeHeaderLayout({
//     super.key,
//     required this.header,
//   });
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
//
//         ],
//       ),
//     );
//   }
//
//   Widget _rightLayout(BuildContext context) {
//     return ConstrainedBox(
//       constraints: BoxConstraints(
//           maxHeight: context.isDisplayLargeThanTablet ? 380 : 300),
//       child: ImageLoader(
//         header.image,
//         height: context.isDisplayLargeThanTablet ? 340 : 280,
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
//             Lottie.asset(
//               'assets/lottie/lo_hello.json',
//               width: 72,
//             ),
//             GapConstant.w8,
//             Text(
//               header.title,
//               style: context.displayMedium?.copyWith(
//                 fontWeight: FontWeight.w900,
//               ),
//               textScaleFactor: context.titleScaleFactor,
//             ),
//
//
//           ],
//         ),
//         GapConstant.h16,
//         Text(
//           textAlign: TextAlign.end,
//           header.description,
//           style: context.bodyMedium,
//         ),
//         // GapConstant.h32,
//         // _headerItem(
//         //   context: context,
//         //   icon: Icons.location_on_outlined,
//         //   text: header.location,
//         // ),
//         // GapConstant.h8,
//         // _headerItem(
//         //   context: context,
//         //   icon: Icons.radio_button_on,
//         //   text: header.isAvailableForProject
//         //       ? 'Available for new projects'
//         //       : 'Currently, not available',
//         //   iconColor:
//         //       header.isAvailableForProject ? Colors.green.shade600 : Colors.red,
//         // ),
//         GapConstant.h32,
//         _buttonConnect(context),
//       ],
//     );
//   }
//
//   Widget _buttonConnect(BuildContext context) {
//     return SizedBox(
//       height: 56,
//       width: 190,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(elevation: 10),
//         onPressed: _onConnectClicked,
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             SvgPicture.asset(
//               'assets/icons/ic_linkedin.svg',
//               height: 32,
//               width: 32,
//               colorFilter: ColorFilter.mode(
//                 context.textColor,
//                 BlendMode.srcIn,
//               ),
//             ),
//             GapConstant.w4,
//             Text(
//               header.linkedin.text!,
//               style: context.bodyMedium,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Row _headerItem({
//   //   required BuildContext context,
//   //   required IconData icon,
//   //   required String text,
//   //   Color? iconColor,
//   // }) {
//   //   return Row(
//   //     mainAxisAlignment: MainAxisAlignment.start,
//   //     children: [
//   //       Icon(
//   //         icon,
//   //         size: 24,
//   //         color: iconColor,
//   //       ),
//   //       GapConstant.w12,
//   //       Text(
//   //         text,
//   //         style: context.bodyMedium,
//   //       )
//   //     ],
//   //   );
//   // }
//
//   void _onConnectClicked() async {
//     await LaunchUtil.launchWeb(header.linkedin.link);
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/data/models/home_experiences_item_response_model.dart';
// import 'package:link_mita/core/data/models/home_experiences_response_model.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/date_extension.dart';
//
// import '../../../../core/presentation/constant/gap_constant.dart';
// import '../../../../core/presentation/widget/image_loader.dart';
// import '../widget/chip_widget.dart';
// import '../widget/home_background.dart';
//
// class ExperiencesLayout extends StatelessWidget {
//   final HomeExperiencesResponseModel experiences;
//
//   const ExperiencesLayout({
//     super.key,
//     required this.experiences,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       isGrey: true,
//       child: Column(
//         children: [
//           const ChipWidget(
//             text: 'Experience',
//           ),
//           GapConstant.h24,
//           Text(
//             experiences.text,
//             style: context.bodyLarge,
//           ),
//           GapConstant.h24,
//           _listExperience(),
//         ],
//       ),
//     );
//   }
//
//   Widget _listExperience() {
//     return Column(
//       children: experiences.items
//           .map(
//             (e) => _ExperienceItem(
//           item: e,
//         ),
//       )
//           .toList(),
//     );
//   }
// }
//
// class _ExperienceItem extends StatelessWidget {
//   final HomeExperiencesItemResponseModel item;
//
//   const _ExperienceItem({
//     required this.item,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(40),
//       margin: const EdgeInsets.only(
//         top: 24,
//         right: 100,
//         left: 100,
//       ),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Theme.of(context).colorScheme.background,
//         boxShadow: [
//           BoxShadow(
//             blurRadius: 16,
//             color: context.isDarkMode
//                 ? Colors.grey.shade800
//                 : Colors.grey.shade200,
//           ),
//         ],
//         shape: BoxShape.rectangle,
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _logoLayout(),
//           _titleDescriptionLayout(context),
//           _dateLayout(),
//         ],
//       ),
//     );
//   }
//
//   Widget _logoLayout() {
//     return Expanded(
//       flex: 2,
//       child: Align(
//         alignment: Alignment.topLeft,
//         child: ImageLoader(
//           item.logo,
//           height: 68,
//         ),
//       ),
//     );
//   }
//
//   Widget _titleDescriptionLayout(BuildContext context) {
//     return Expanded(
//       flex: 5,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             item.title,
//             style: context.bodyLarge?.copyWith(
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           GapConstant.h16,
//           Text(
//             item.description,
//             style: context.bodyMedium,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _dateLayout() {
//     var outputFormat = 'MMM yyyy';
//
//     return Expanded(
//       flex: 3,
//       child: Align(
//         alignment: Alignment.centerRight,
//         child: Text(
//           '${item.startDate.formatDate(outputFormat: outputFormat)} - ${item.endDate?.formatDate(outputFormat: outputFormat) ?? 'Present'}',
//         ),
//       ),
//     );
//   }
// }
// import 'package:collection/collection.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:link_mita/core/data/models/home_contact_response_model.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
//
// import '../../../../core/presentation/constant/gap_constant.dart';
// import '../../../../core/presentation/util/launch_util.dart';
// import '../widget/chip_widget.dart';
// import '../widget/home_background.dart';
//
// class ContactLayout extends StatelessWidget {
//   final HomeContactResponseModel contact;
//
//   const ContactLayout({
//     super.key,
//     required this.contact,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       child: Column(
//         children: [
//           const ChipWidget(
//             text: 'Contact',
//           ),
//           GapConstant.h24,
//           SizedBox(
//             width: 700,
//             child: Text(
//               contact.text,
//               textAlign: TextAlign.center,
//               style: context.bodyLarge,
//             ),
//           ),
//           GapConstant.h32,
//           _emailLayout(context),
//           GapConstant.h32,
//           Text(
//             contact.others.text,
//             style: context.bodyMedium,
//           ),
//           GapConstant.h8,
//           _otherPlatforms(context),
//         ],
//       ),
//     );
//   }
//
//   Widget _emailLayout(BuildContext context) {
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
//           contact.email,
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
//             _launchUrl('mailto:${contact.email}');
//           },
//           icon: const Icon(Icons.open_in_new),
//         ),
//       ],
//     );
//   }
//
//   Widget _otherPlatforms(BuildContext context) {
//     var items = contact.others.items;
//
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: items
//           .mapIndexed(
//             (i, e) => Padding(
//           padding: EdgeInsets.only(right: i == items.length - 1 ? 0 : 2),
//           child: IconButton(
//             icon: SvgPicture.network(
//               e.icon ?? '',
//               height: 24,
//               width: 24,
//               colorFilter: ColorFilter.mode(
//                 context.textColor,
//                 BlendMode.srcIn,
//               ),
//             ),
//             onPressed: () {
//               _launchUrl(e.link);
//             },
//           ),
//         ),
//       )
//           .toList(),
//     );
//   }
//
//   void _launchUrl(String url) {
//     LaunchUtil.launchWeb(url);
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter_markdown/flutter_markdown.dart';
// import 'package:link_mita/core/data/models/home_bottom_response_model.dart';
// import 'package:link_mita/core/presentation/util/launch_util.dart';
//
// class BottomLayout extends StatelessWidget {
//   final HomeBottomResponseModel bottom;
//
//   const BottomLayout({
//     super.key,
//     required this.bottom,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return BottomAppBar(
//       child: Center(
//         child: MarkdownBody(
//           data: bottom.text,
//           onTapLink: (text, href, title) => _onTapLink(href),
//           styleSheet: MarkdownStyleSheet(
//             textAlign: WrapAlignment.center,
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _onTapLink(String? href) {
//     LaunchUtil.launchWeb(href);
//   }
// }
// import 'package:collection/collection.dart';
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/data/models/home_article_item_response_model.dart';
// import 'package:link_mita/core/data/models/home_article_response_model.dart';
// import 'package:link_mita/core/presentation/constant/gap_constant.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/home/widget/chip_widget.dart';
// import 'package:link_mita/core/presentation/home/widget/home_background.dart';
// import 'package:link_mita/core/presentation/util/launch_util.dart';
// import 'package:link_mita/core/presentation/widget/image_loader.dart';
//
//
// class ArticleLayout extends StatelessWidget {
//   final HomeArticleResponseModel article;
//
//   const ArticleLayout({
//     super.key,
//     required this.article,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       isGrey: true,
//       child: Column(
//         children: [
//           const ChipWidget(
//             text: 'Featured Post',
//           ),
//           GapConstant.h24,
//           Text(
//             article.text,
//             style: context.bodyLarge,
//             textAlign: TextAlign.center,
//           ),
//           GapConstant.h16,
//           _listArticle(),
//         ],
//       ),
//     );
//   }
//
//   Widget _listArticle() {
//     var items = article.items;
//
//     return Wrap(
//       alignment: WrapAlignment.center,
//       runSpacing: 24,
//       spacing: 24,
//       children: [
//         ...items.mapIndexed((i, e) {
//           return _ArticleItem(
//             item: e,
//           );
//         }).toList(),
//         _ArticleItemMore(
//           other: article.other,
//         ),
//       ],
//     );
//   }
// }
//
// const double _itemWidth = 280;
// const double _itemHeight = 450;
//
// abstract class _BaseArticleItem extends StatelessWidget {
//   const _BaseArticleItem();
//
//   @override
//   Widget build(BuildContext context) {
//     return ConstrainedBox(
//       constraints: const BoxConstraints(
//         maxWidth: _itemWidth,
//         minHeight: _itemHeight,
//         maxHeight: _itemHeight,
//       ),
//       child: Container(
//         decoration: context.radiusBorderDecoration,
//         child: child(context),
//       ),
//     );
//   }
//
//   Widget child(BuildContext context);
// }
//
// class _ArticleItem extends _BaseArticleItem {
//   final HomeArticleItemResponseModel item;
//
//   const _ArticleItem({
//     required this.item,
//   });
//
//   @override
//   Widget child(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ClipRRect(
//           borderRadius: const BorderRadius.only(
//             topLeft: Radius.circular(12),
//             topRight: Radius.circular(12),
//           ),
//           child: ImageLoader(
//             item.image,
//             fit: BoxFit.cover,
//             height: 200,
//             width: MediaQuery.of(context).size.width,
//           ),
//         ),
//         Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 item.title,
//                 style: context.titleMedium?.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               GapConstant.h16,
//               Container(
//                 color: Colors.grey.shade600,
//                 width: 64,
//                 height: 2,
//               ),
//               GapConstant.h16,
//               Text(
//                 item.description ?? '',
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               GapConstant.h24,
//               _iconButton(),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _iconButton() {
//     return IconButton(
//       onPressed: () {
//         LaunchUtil.launchWeb(item.link);
//       },
//       icon: const Icon(Icons.open_in_new),
//     );
//   }
// }
//
// class _ArticleItemMore extends _BaseArticleItem {
//   final HomeArticleItemResponseModel other;
//
//   const _ArticleItemMore({
//     required this.other,
//   });
//
//   @override
//   Widget child(BuildContext context) {
//     return Stack(
//       children: [
//         ClipRRect(
//           borderRadius: BorderRadius.circular(12),
//           child: ImageLoader(
//             other.image,
//             width: _itemWidth,
//             height: _itemHeight,
//             fit: BoxFit.cover,
//             color: Colors.white.withOpacity(.3),
//           ),
//         ),
//         Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisSize: MainAxisSize.max,
//             children: [
//               Text(
//                 other.description ?? '',
//                 style: context.bodyLarge?.copyWith(
//                   fontWeight: FontWeight.bold,
//                   color: Colors.grey.shade900,
//                   shadows: const [
//                     Shadow(
//                       blurRadius: 2,
//                       color: Colors.white,
//                       offset: Offset(1, 1),
//                     ),
//                   ],
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               GapConstant.h16,
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   fixedSize: const Size(130, 56),
//                 ),
//                 onPressed: _onButtonClicked,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.max,
//                   children: [
//                     Text(other.title),
//                     GapConstant.w4,
//                     const Icon(
//                       Icons.arrow_right,
//                       size: 24,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   void _onButtonClicked() {
//     LaunchUtil.launchWeb(other.link);
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/data/models/home_about_me_response_model.dart';
// import 'package:link_mita/core/presentation/constant/gap_constant.dart';
// import 'package:link_mita/core/presentation/extensions/build_context_extension.dart';
// import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
// import 'package:link_mita/core/presentation/home/widget/home_background.dart';
//
// import 'package:responsive_framework/responsive_framework.dart';
//
// import '../../../../core/presentation/widget/image_loader.dart';
// import '../widget/chip_widget.dart';
//
// class AboutMeLayout extends StatelessWidget {
//   final HomeAboutMeResponseModel aboutMe;
//
//   const AboutMeLayout({
//     super.key,
//     required this.aboutMe,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       isGrey: true,
//       child: Column(
//         children: [
//           const ChipWidget(text: 'About Me'),
//           GapConstant.h48,
//           ResponsiveRowColumn(
//             columnMainAxisAlignment: MainAxisAlignment.center,
//             columnSpacing: 32,
//             rowSpacing: 32,
//             rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
//             rowCrossAxisAlignment: CrossAxisAlignment.start,
//             layout: context.isDisplayLargeThanTablet
//                 ? ResponsiveRowColumnType.ROW
//                 : ResponsiveRowColumnType.COLUMN,
//             children: [
//               ResponsiveRowColumnItem(
//                 rowFlex: 1,
//                 child: _pictureLayout(context),
//               ),
//               ResponsiveRowColumnItem(
//                 rowFlex: 1,
//                 child: _descriptionLayout(context),
//               ),
//             ],
//           )
//         ],
//       ),
//     );
//   }
//
//   Widget _descriptionLayout(BuildContext context) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.start,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           aboutMe.title,
//           style: context.headlineSmall?.copyWith(
//             fontWeight: FontWeight.bold,
//           ),
//           textScaleFactor: context.titleScaleFactor,
//         ),
//         GapConstant.h16,
//         Text(
//           aboutMe.description,
//           style: context.bodyMedium,
//         )
//       ],
//     );
//   }
//
//   Widget _pictureLayout(BuildContext context) {
//     return ConstrainedBox(
//       constraints: BoxConstraints(
//         maxHeight: context.isDisplayLargeThanTablet ? 500 : 300,
//       ),
//       child: ImageLoader(
//         aboutMe.image,
//         height: 400,
//       ),
//     );
//   }
// }
//
//
//
// import 'package:equatable/equatable.dart';
// import 'package:link_mita/core/data/models/home_response_model.dart';
//
// abstract class HomeState extends Equatable {
//   const HomeState();
//
//   @override
//   List<Object> get props => [];
// }
//
// class HomeInitial extends HomeState {}
//
// class GetHomeLoading extends HomeState {}
//
// class GetHomeError extends HomeState {
//   final String message;
//   const GetHomeError(this.message);
//
//   @override
//   List<Object> get props => [message];
// }
//
// class GetHomeLoaded extends HomeState {
//   final HomeResponseModel data;
//   const GetHomeLoaded(this.data);
//
//   @override
//   List<Object> get props => [data];
// }
//
// import 'package:equatable/equatable.dart';
//
// abstract class HomeEvent extends Equatable {
//   const HomeEvent();
//
//   @override
//   List<Object> get props => [];
// }
//
// class GetHomeDataEvent extends HomeEvent {}
//
// import 'package:bloc/bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/repositories/home_repository.dart';
// import 'package:link_mita/core/presentation/home/bloc/home_event.dart';
// import 'package:link_mita/core/presentation/home/bloc/home_state.dart';
//
// @injectable
// class HomeBloc extends Bloc<HomeEvent, HomeState> {
//   final HomeRepository _repository;
//
//   HomeBloc(this._repository) : super(HomeInitial()) {
//     on<GetHomeDataEvent>((event, emit) async {
//       emit(GetHomeLoading());
//
//       final result = await _repository.getData();
//       result.fold(
//             (failure) => emit(GetHomeError(failure.message)),
//             (data) => emit(GetHomeLoaded(data)),
//       );
//     });
//   }
// }
//
// import 'package:flutter/material.dart';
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
// }
// import 'package:intl/intl.dart';
//
// extension XDateFormat on String {
//   String formatDate({
//     required String outputFormat,
//     String inputFormat = 'yyyy-MM-dd',
//   }) {
//     final dateTime = DateFormat(inputFormat).parse(this);
//     final formater = DateFormat(outputFormat);
//     return formater.format(dateTime);
//   }
// }
// import 'package:adaptive_theme/adaptive_theme.dart';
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
// }
//
// class SizeConstant {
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
// }
// import 'package:flutter/material.dart';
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
// }
// import 'package:get_it/get_it.dart';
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
// void configureDependencies() => getIt.init();
// // GENERATED CODE - DO NOT MODIFY BY HAND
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
// import '../data/datasource/home_remote_datasource.dart' as _i724;
// import '../data/network/api_client.dart' as _i1013;
// import '../data/repositories/home_repository.dart' as _i116;
// import '../presentation/home/bloc/home_bloc.dart' as _i355;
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
//     gh.lazySingleton<_i724.HomeRemoteDataSource>(
//             () => _i724.HomeRemoteDataSourceImpl(gh<_i1013.ApiClient>()));
//     gh.lazySingleton<_i116.HomeRepository>(
//             () => _i116.HomeRepositoryImpl(gh<_i724.HomeRemoteDataSource>()));
//     gh.factory<_i355.HomeBloc>(
//             () => _i355.HomeBloc(gh<_i116.HomeRepository>()));
//     return this;
//   }
// }
//
// class _$CoreInjectionModule extends _i331.CoreInjectionModule {}
// import 'package:injectable/injectable.dart';
// import '../data/network/api_client.dart';
//
//
// @module
// abstract class CoreInjectionModule {
//   @lazySingleton
//   ApiClient get apiClient => ApiClient();
// }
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
// }
// import 'package:flutter/foundation.dart';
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
// }
// import 'package:dio/dio.dart';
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
// }
// import 'package:dartz/dartz.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import 'package:link_mita/core/data/util/repository_util.dart';
//
// import '../datasource/home_remote_datasource.dart';
// import '../models/home_response_model.dart';
//
// abstract class HomeRepository {
//   Future<Either<Failure, HomeResponseModel>> getData();
// }
//
// @LazySingleton(as: HomeRepository)
// class HomeRepositoryImpl implements HomeRepository {
//   final HomeRemoteDataSource remoteDataSource;
//
//   const HomeRepositoryImpl(this.remoteDataSource);
//
//   @override
//   Future<Either<Failure, HomeResponseModel>> getData() async {
//     return RepositoryUtil.catchOrThrow(body: () async {
//       return await remoteDataSource.getData();
//     });
//   }
// }
// // lib/core/data/network/api_constant.dart
// class ApiConstant {
//   static const String data = 'data.json';
// }
//
// import 'package:dio/dio.dart';
// import 'package:dio_http_formatter/dio_http_formatter.dart';
// import 'package:flutter/foundation.dart';
// import 'package:link_mita/core/data/util/data_source_util.dart';
// import 'package:link_mita/core/data/util/isolate_parser.dart';
//
//
// typedef ResponseConverter<T> = T Function(dynamic response);
//
// class ApiClient {
//   late Dio _dio;
//
//   ApiClient() {
//     _dio = _createDefaultDio();
//   }
//
//   Dio _createDefaultDio({
//     String baseUrl = 'https://api.laam.my.id/',
//     List<Interceptor> interceptors = const [],
//     Map<String, dynamic>? headers = const {
//       'Sec-Fetch-Mode': 'cors',
//       'Sec-Fetch-Site': 'cors-site',
//     },
//   }) {
//     final dio = Dio()
//       ..options = BaseOptions(
//         // فقط برای Web نباشه
//         sendTimeout: kIsWeb ? null : const Duration(seconds: 3),
//         connectTimeout: const Duration(seconds: 5),
//         receiveTimeout: const Duration(seconds: 10),
//         baseUrl: baseUrl,
//         headers: headers,
//       )
//       ..interceptors.addAll([
//         if (kDebugMode) HttpFormatter(),
//         ...interceptors,
//       ]);
//
//     return dio;
//   }
//
//   Future<T> get<T>(
//       String url, {
//         required ResponseConverter<T> converter,
//         Map<String, dynamic>? queryParameters,
//         bool newIsolate = true,
//       }) async {
//     return DataSourceUtil.dioCatchOrThrow(() async {
//       Response response = await _dio.get(
//         url,
//         queryParameters: queryParameters,
//       );
//
//       // در Web ایزولیت کار نمی‌کنه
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
//   Future<T> post<T>(
//       String url, {
//         required Map<String, dynamic>? data,
//         required ResponseConverter<T> converter,
//         bool newIsolate = true,
//       }) async {
//     return DataSourceUtil.dioCatchOrThrow(() async {
//       Response response = await _dio.post(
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
// }
// import 'package:equatable/equatable.dart';
//
// class Failure extends Equatable {
//   final String message;
//
//   const Failure({required this.message});
//
//   @override
//   List<Object?> get props => [message];
// }
//
// abstract class BaseException implements Exception {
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
// }
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/network/api_client.dart';
// import 'package:link_mita/core/data/network/api_constant.dart';
//
// import '../models/home_response_model.dart';
//
// abstract class HomeRemoteDataSource {
//   Future<HomeResponseModel> getData();
// }
//
// @LazySingleton(as: HomeRemoteDataSource)
// class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
//   final ApiClient apiClient;
//
//   const HomeRemoteDataSourceImpl(this.apiClient);
//
//   @override
//   Future<HomeResponseModel> getData() {
//     return apiClient.get(
//       ApiConstant.data,
//       converter: (e) => HomeResponseModel.fromJson(e),
//     );
//   }
// }
// import 'package:auto_route/auto_route.dart';
// import 'package:link_mita/core/presentation/home/page/home_page.dart';
//
//
// part 'router.gr.dart';
//
// @AutoRouterConfig()
// class AppRouter extends _$AppRouter {
//   @override
//   List<AutoRoute> get routes => [
//     AutoRoute(
//       page: HomeRoute.page,
//       initial: true,
//       path: '/',
//     ),
//   ];
// }
//
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// // **************************************************************************
// // AutoRouterGenerator
// // **************************************************************************
//
// // ignore_for_file: type=lint
// // coverage:ignore-file
//
// part of 'router.dart';
//
// abstract class _$AppRouter extends RootStackRouter {
//   // ignore: unused_element
//   _$AppRouter({super.navigatorKey});
//
//   @override
//   final Map<String, PageFactory> pagesMap = {
//     HomeRoute.name: (routeData) {
//       return AutoRoutePage<dynamic>(
//         routeData: routeData,
//         child: WrappedRoute(child: const HomePage()),
//       );
//     }
//   };
// }
//
// /// generated route for
// /// [HomePage]
// class HomeRoute extends PageRouteInfo<void> {
//   const HomeRoute({List<PageRouteInfo>? children})
//       : super(
//     HomeRoute.name,
//     initialChildren: children,
//   );
//
//   static const String name = 'HomeRoute';
//
//   static const PageInfo<void> page = PageInfo<void>(name);
// }
//
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// ThemeData buildThemeData({
//   required BuildContext context,
//   bool isDarkTheme = false,
// }) {
//   return ThemeData(
//     useMaterial3: true,
//     fontFamily: 'vz',
//     brightness: isDarkTheme ? Brightness.dark : Brightness.light,
//     colorScheme: isDarkTheme ? flexSchemeDark : flexSchemeLight,
//     textTheme: GoogleFonts.interTextTheme(
//       isDarkTheme ? _darkTextTheme : _lightextTheme,
//     ),
//   );
// }
//
// TextTheme _darkTextTheme = ThemeData.dark(useMaterial3: true).textTheme;
// TextTheme _lightextTheme = ThemeData.light(useMaterial3: true).textTheme;
//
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
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_about_me_response_model.g.dart';
//
// @JsonSerializable()
// class HomeAboutMeResponseModel {
//   HomeAboutMeResponseModel({
//     required this.title,
//     required this.description,
//     required this.image,
//   });
//
//   final String title, description, image;
//
//   factory HomeAboutMeResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeAboutMeResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeAboutMeResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_about_me_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeAboutMeResponseModel _$HomeAboutMeResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeAboutMeResponseModel(
//       title: json['title'] as String,
//       description: json['description'] as String,
//       image: json['image'] as String,
//     );
//
// Map<String, dynamic> _$HomeAboutMeResponseModelToJson(
//     HomeAboutMeResponseModel instance) =>
//     <String, dynamic>{
//       'title': instance.title,
//       'description': instance.description,
//       'image': instance.image,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_article_item_response_model.g.dart';
//
// @JsonSerializable()
// class HomeArticleItemResponseModel {
//   HomeArticleItemResponseModel({
//     required this.title,
//     required this.description,
//     required this.image,
//     required this.link,
//   });
//
//   final String title, image, link;
//   final String? description;
//
//   factory HomeArticleItemResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeArticleItemResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeArticleItemResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_article_item_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeArticleItemResponseModel _$HomeArticleItemResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeArticleItemResponseModel(
//       title: json['title'] as String,
//       description: json['description'] as String?,
//       image: json['image'] as String,
//       link: json['link'] as String,
//     );
//
// Map<String, dynamic> _$HomeArticleItemResponseModelToJson(
//     HomeArticleItemResponseModel instance) =>
//     <String, dynamic>{
//       'title': instance.title,
//       'image': instance.image,
//       'link': instance.link,
//       'description': instance.description,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_article_item_response_model.dart';
//
// part 'home_article_response_model.g.dart';
//
// @JsonSerializable()
// class HomeArticleResponseModel {
//   HomeArticleResponseModel({
//     required this.text,
//     required this.other,
//     required this.items,
//   });
//
//   final String text;
//   final List<HomeArticleItemResponseModel> items;
//   final HomeArticleItemResponseModel other;
//
//   factory HomeArticleResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeArticleResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeArticleResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_article_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeArticleResponseModel _$HomeArticleResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeArticleResponseModel(
//       text: json['text'] as String,
//       other: HomeArticleItemResponseModel.fromJson(
//           json['other'] as Map<String, dynamic>),
//       items: (json['items'] as List<dynamic>)
//           .map((e) =>
//           HomeArticleItemResponseModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeArticleResponseModelToJson(
//     HomeArticleResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'items': instance.items,
//       'other': instance.other,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_bottom_response_model.g.dart';
//
// @JsonSerializable()
// class HomeBottomResponseModel {
//   HomeBottomResponseModel({
//     required this.text,
//   });
//
//   final String text;
//
//   factory HomeBottomResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeBottomResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeBottomResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_bottom_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeBottomResponseModel _$HomeBottomResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeBottomResponseModel(
//       text: json['text'] as String,
//     );
//
// Map<String, dynamic> _$HomeBottomResponseModelToJson(
//     HomeBottomResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_social_media_response_model.dart';
//
// part 'home_contact_others_response_model.g.dart';
//
// @JsonSerializable()
// class HomeContactOthersResponseModel {
//   HomeContactOthersResponseModel({
//     required this.text,
//     required this.items,
//   });
//
//   final String text;
//   final List<HomeSocialMediaResponseModel> items;
//
//   factory HomeContactOthersResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeContactOthersResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeContactOthersResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_contact_others_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeContactOthersResponseModel _$HomeContactOthersResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeContactOthersResponseModel(
//       text: json['text'] as String,
//       items: (json['items'] as List<dynamic>)
//           .map((e) =>
//           HomeSocialMediaResponseModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeContactOthersResponseModelToJson(
//     HomeContactOthersResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'items': instance.items,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_contact_others_response_model.dart';
//
// part 'home_contact_response_model.g.dart';
//
// @JsonSerializable()
// class HomeContactResponseModel {
//   HomeContactResponseModel({
//     required this.text,
//     required this.email,
//     required this.others,
//   });
//
//   final String text, email;
//   final HomeContactOthersResponseModel others;
//
//   factory HomeContactResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeContactResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeContactResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_contact_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeContactResponseModel _$HomeContactResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeContactResponseModel(
//       text: json['text'] as String,
//       email: json['email'] as String,
//       others: HomeContactOthersResponseModel.fromJson(
//           json['others'] as Map<String, dynamic>),
//     );
//
// Map<String, dynamic> _$HomeContactResponseModelToJson(
//     HomeContactResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'email': instance.email,
//       'others': instance.others,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_experiences_item_response_model.g.dart';
//
// @JsonSerializable()
// class HomeExperiencesItemResponseModel {
//   HomeExperiencesItemResponseModel({
//     required this.title,
//     required this.logo,
//     required this.description,
//     required this.startDate,
//     required this.endDate,
//   });
//
//   final String title, logo, description, startDate;
//   final String? endDate;
//
//   factory HomeExperiencesItemResponseModel.fromJson(
//       Map<String, dynamic> json) =>
//       _$HomeExperiencesItemResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() =>
//       _$HomeExperiencesItemResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_experiences_item_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeExperiencesItemResponseModel _$HomeExperiencesItemResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeExperiencesItemResponseModel(
//       title: json['title'] as String,
//       logo: json['logo'] as String,
//       description: json['description'] as String,
//       startDate: json['startDate'] as String,
//       endDate: json['endDate'] as String?,
//     );
//
// Map<String, dynamic> _$HomeExperiencesItemResponseModelToJson(
//     HomeExperiencesItemResponseModel instance) =>
//     <String, dynamic>{
//       'title': instance.title,
//       'logo': instance.logo,
//       'description': instance.description,
//       'startDate': instance.startDate,
//       'endDate': instance.endDate,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_experiences_item_response_model.dart';
//
// part 'home_experiences_response_model.g.dart';
//
// @JsonSerializable()
// class HomeExperiencesResponseModel {
//   HomeExperiencesResponseModel({
//     required this.text,
//     required this.items,
//   });
//
//   final String text;
//   final List<HomeExperiencesItemResponseModel> items;
//
//   factory HomeExperiencesResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeExperiencesResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeExperiencesResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_experiences_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeExperiencesResponseModel _$HomeExperiencesResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeExperiencesResponseModel(
//       text: json['text'] as String,
//       items: (json['items'] as List<dynamic>)
//           .map((e) => HomeExperiencesItemResponseModel.fromJson(
//           e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeExperiencesResponseModelToJson(
//     HomeExperiencesResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'items': instance.items,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_social_media_response_model.dart';
//
// part 'home_header_response_model.g.dart';
//
// @JsonSerializable()
// class HomeHeaderResponseModel {
//   HomeHeaderResponseModel({
//     required this.title,
//     required this.description,
//     required this.location,
//     required this.image,
//     required this.isAvailableForProject,
//     required this.linkedin,
//     required this.contacts,
//   });
//
//   final String title, description, location, image;
//   final bool isAvailableForProject;
//   final HomeSocialMediaResponseModel linkedin;
//   final List<HomeSocialMediaResponseModel> contacts;
//
//   factory HomeHeaderResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeHeaderResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeHeaderResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_header_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeHeaderResponseModel _$HomeHeaderResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeHeaderResponseModel(
//       title: json['title'] as String,
//       description: json['description'] as String,
//       location: json['location'] as String,
//       image: json['image'] as String,
//       isAvailableForProject: json['isAvailableForProject'] as bool,
//       linkedin: HomeSocialMediaResponseModel.fromJson(
//           json['linkedin'] as Map<String, dynamic>),
//       contacts: (json['contacts'] as List<dynamic>)
//           .map((e) =>
//           HomeSocialMediaResponseModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeHeaderResponseModelToJson(
//     HomeHeaderResponseModel instance) =>
//     <String, dynamic>{
//       'title': instance.title,
//       'description': instance.description,
//       'location': instance.location,
//       'image': instance.image,
//       'isAvailableForProject': instance.isAvailableForProject,
//       'linkedin': instance.linkedin,
//       'contacts': instance.contacts,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_projects_item_response_model.g.dart';
//
// @JsonSerializable()
// class HomeProjectsItemResponseModel {
//   HomeProjectsItemResponseModel({
//     required this.name,
//     required this.image,
//     required this.description,
//     required this.link,
//     required this.technologies,
//   });
//
//   final String name, image, description, link;
//   final List<String> technologies;
//
//   factory HomeProjectsItemResponseModel.fromJson(
//       Map<String, dynamic> json) =>
//       _$HomeProjectsItemResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() =>
//       _$HomeProjectsItemResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_projects_item_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeProjectsItemResponseModel _$HomeProjectsItemResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeProjectsItemResponseModel(
//       name: json['name'] as String,
//       image: json['image'] as String,
//       description: json['description'] as String,
//       link: json['link'] as String,
//       technologies: (json['technologies'] as List<dynamic>)
//           .map((e) => e as String)
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeProjectsItemResponseModelToJson(
//     HomeProjectsItemResponseModel instance) =>
//     <String, dynamic>{
//       'name': instance.name,
//       'image': instance.image,
//       'description': instance.description,
//       'link': instance.link,
//       'technologies': instance.technologies,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_projects_item_response_model.dart';
//
// part 'home_projects_response_model.g.dart';
//
// @JsonSerializable()
// class HomeProjectsResponseModel {
//   HomeProjectsResponseModel({
//     required this.text,
//     required this.items,
//   });
//
//   final String text;
//   final List<HomeProjectsItemResponseModel> items;
//
//   factory HomeProjectsResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeProjectsResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeProjectsResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_projects_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeProjectsResponseModel _$HomeProjectsResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeProjectsResponseModel(
//       text: json['text'] as String,
//       items: (json['items'] as List<dynamic>)
//           .map((e) =>
//           HomeProjectsItemResponseModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeProjectsResponseModelToJson(
//     HomeProjectsResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'items': instance.items,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_about_me_response_model.dart';
// import 'home_article_response_model.dart';
// import 'home_bottom_response_model.dart';
// import 'home_contact_response_model.dart';
// import 'home_experiences_response_model.dart';
// import 'home_header_response_model.dart';
// import 'home_projects_response_model.dart';
// import 'home_services_response_model.dart';
// import 'home_skills_response_model.dart';
//
// part 'home_response_model.g.dart';
//
// @JsonSerializable()
// class HomeResponseModel {
//   HomeResponseModel({
//     required this.header,
//     required this.aboutMe,
//     required this.skills,
//     required this.experiences,
//     required this.projects,
//     required this.contact,
//     required this.services,
//     required this.article,
//     required this.bottom,
//   });
//
//   final HomeHeaderResponseModel header;
//   final HomeAboutMeResponseModel aboutMe;
//   final HomeSkillsResponseModel skills;
//   final HomeExperiencesResponseModel experiences;
//   final HomeProjectsResponseModel projects;
//   final HomeContactResponseModel contact;
//   final HomeServicesResponseModel services;
//   final HomeArticleResponseModel article;
//   final HomeBottomResponseModel bottom;
//
//   factory HomeResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeResponseModelToJson(this);
// }
//
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeResponseModel _$HomeResponseModelFromJson(Map<String, dynamic> json) =>
//     HomeResponseModel(
//       header: HomeHeaderResponseModel.fromJson(
//           json['header'] as Map<String, dynamic>),
//       aboutMe: HomeAboutMeResponseModel.fromJson(
//           json['aboutMe'] as Map<String, dynamic>),
//       skills: HomeSkillsResponseModel.fromJson(
//           json['skills'] as Map<String, dynamic>),
//       experiences: HomeExperiencesResponseModel.fromJson(
//           json['experiences'] as Map<String, dynamic>),
//       projects: HomeProjectsResponseModel.fromJson(
//           json['projects'] as Map<String, dynamic>),
//       contact: HomeContactResponseModel.fromJson(
//           json['contact'] as Map<String, dynamic>),
//       services: HomeServicesResponseModel.fromJson(
//           json['services'] as Map<String, dynamic>),
//       article: HomeArticleResponseModel.fromJson(
//           json['article'] as Map<String, dynamic>),
//       bottom: HomeBottomResponseModel.fromJson(
//           json['bottom'] as Map<String, dynamic>),
//     );
//
// Map<String, dynamic> _$HomeResponseModelToJson(HomeResponseModel instance) =>
//     <String, dynamic>{
//       'header': instance.header,
//       'aboutMe': instance.aboutMe,
//       'skills': instance.skills,
//       'experiences': instance.experiences,
//       'projects': instance.projects,
//       'contact': instance.contact,
//       'services': instance.services,
//       'article': instance.article,
//       'bottom': instance.bottom,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_services_item_response_model.g.dart';
//
// @JsonSerializable()
// class HomeServicesItemResponseModel {
//   HomeServicesItemResponseModel({
//     required this.title,
//     required this.icon,
//     required this.description,
//   });
//
//   final String title, icon, description;
//
//   factory HomeServicesItemResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeServicesItemResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeServicesItemResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_services_item_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeServicesItemResponseModel _$HomeServicesItemResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeServicesItemResponseModel(
//       title: json['title'] as String,
//       icon: json['icon'] as String,
//       description: json['description'] as String,
//     );
//
// Map<String, dynamic> _$HomeServicesItemResponseModelToJson(
//     HomeServicesItemResponseModel instance) =>
//     <String, dynamic>{
//       'title': instance.title,
//       'icon': instance.icon,
//       'description': instance.description,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_services_item_response_model.dart';
//
// part 'home_services_response_model.g.dart';
//
// @JsonSerializable()
// class HomeServicesResponseModel {
//   HomeServicesResponseModel({
//     required this.text,
//     required this.items,
//   });
//
//   final String text;
//   final List<HomeServicesItemResponseModel> items;
//
//   factory HomeServicesResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeServicesResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeServicesResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_services_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeServicesResponseModel _$HomeServicesResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeServicesResponseModel(
//       text: json['text'] as String,
//       items: (json['items'] as List<dynamic>)
//           .map((e) =>
//           HomeServicesItemResponseModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeServicesResponseModelToJson(
//     HomeServicesResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'items': instance.items,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_skills_item_response_model.g.dart';
//
// @JsonSerializable()
// class HomeSkillsItemResponseModel {
//   HomeSkillsItemResponseModel({
//     required this.text,
//     required this.image,
//   });
//
//   final String text, image;
//
//   factory HomeSkillsItemResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeSkillsItemResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeSkillsItemResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_skills_item_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeSkillsItemResponseModel _$HomeSkillsItemResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeSkillsItemResponseModel(
//       text: json['text'] as String,
//       image: json['image'] as String,
//     );
//
// Map<String, dynamic> _$HomeSkillsItemResponseModelToJson(
//     HomeSkillsItemResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'image': instance.image,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// import 'home_skills_item_response_model.dart';
//
// part 'home_skills_response_model.g.dart';
//
// @JsonSerializable()
// class HomeSkillsResponseModel {
//   HomeSkillsResponseModel({
//     required this.text,
//     required this.items,
//   });
//
//   final String text;
//   final List<HomeSkillsItemResponseModel> items;
//
//   factory HomeSkillsResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeSkillsResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeSkillsResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_skills_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeSkillsResponseModel _$HomeSkillsResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeSkillsResponseModel(
//       text: json['text'] as String,
//       items: (json['items'] as List<dynamic>)
//           .map((e) =>
//           HomeSkillsItemResponseModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$HomeSkillsResponseModelToJson(
//     HomeSkillsResponseModel instance) =>
//     <String, dynamic>{
//       'text': instance.text,
//       'items': instance.items,
//     };
// import 'package:json_annotation/json_annotation.dart';
//
// part 'home_social_media_response_model.g.dart';
//
// @JsonSerializable()
// class HomeSocialMediaResponseModel {
//   HomeSocialMediaResponseModel({
//     required this.type,
//     required this.text,
//     required this.link,
//     required this.icon,
//   });
//
//   final String link;
//   final String? text, type, icon;
//
//   factory HomeSocialMediaResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$HomeSocialMediaResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$HomeSocialMediaResponseModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'home_social_media_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// HomeSocialMediaResponseModel _$HomeSocialMediaResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     HomeSocialMediaResponseModel(
//       type: json['type'] as String?,
//       text: json['text'] as String?,
//       link: json['link'] as String,
//       icon: json['icon'] as String?,
//     );
//
// Map<String, dynamic> _$HomeSocialMediaResponseModelToJson(
//     HomeSocialMediaResponseModel instance) =>
//     <String, dynamic>{
//       'link': instance.link,
//       'text': instance.text,
//       'type': instance.type,
//       'icon': instance.icon,
//     };
