import 'package:flutter/material.dart';

import '../buttons/app_buttons.dart';
import 'empty_view.dart';

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) => EmptyView(
        icon: Icons.error_outline_rounded,
        title: 'Something went wrong',
        message: message,
        action: onRetry == null ? null : SizedBox(width: 180, child: AppButton.outline(label: 'Try again', onPressed: onRetry)),
      );
}
