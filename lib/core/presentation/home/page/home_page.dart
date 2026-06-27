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
//    BottomLayout(bottom: data.bottom),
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
// }