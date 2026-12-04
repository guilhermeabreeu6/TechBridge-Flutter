import 'package:flutter/material.dart';

import '../tokens/tb_colors.dart';

class TBLoading extends StatelessWidget {
  const TBLoading({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(color: TBColors.slate));
}
