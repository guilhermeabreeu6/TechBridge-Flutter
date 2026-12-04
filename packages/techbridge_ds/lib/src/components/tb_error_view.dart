import 'package:flutter/material.dart';

import 'tb_button.dart';
import 'tb_empty_state.dart';

/// Erro com botão de tentar novamente.
class TBErrorView extends StatelessWidget {
  const TBErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return TBEmptyState(
      icon: Icons.cloud_off_outlined,
      title: 'Algo deu errado',
      message: message,
      action: onRetry == null
          ? null
          : TBButton(label: 'Tentar novamente', onPressed: onRetry, expanded: false),
    );
  }
}
