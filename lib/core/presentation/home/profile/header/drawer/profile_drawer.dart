


// ===== دراور =====
import 'package:flutter/material.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/profile/header/drawer/toolbar.dart';
import 'package:link_mita/core/presentation/home/profile/header/widget/dark_mode_widget.dart';

class ProfileDrawer extends StatelessWidget {
  final List<ToolbarItem> items;

  const ProfileDrawer({required this.items});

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

  void _onItemClicked(ToolbarItem e, BuildContext context) {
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