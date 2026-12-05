import 'package:flutter/material.dart';
import 'package:puppet/features/module/presentation/view/module_list_screen.dart';

class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.child});

  final Widget child;

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 840;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isExpanded(context)) ...[
          const SizedBox(
            width: 360,
            child: Material(
              child: SafeArea(right: false, child: ModuleListScreen()),
            ),
          ),
          const VerticalDivider(width: 1),
        ],
        Expanded(key: const ValueKey('route-pane'), child: child),
      ],
    );
  }
}
