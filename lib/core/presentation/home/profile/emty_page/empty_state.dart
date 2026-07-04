



// ===== وضعیت خالی =====
import 'package:flutter/material.dart';
import 'package:fluttericon/typicons_icons.dart';

class EmptyState extends StatelessWidget {
  const EmptyState();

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
              Icon(Typicons.info_outline, size: 64, color: Colors.grey),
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
