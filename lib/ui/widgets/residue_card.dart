import 'package:flutter/material.dart';
import 'package:techbridge_ds/techbridge_ds.dart';

import '../../core/formatters.dart';
import '../../core/impact_calculator.dart';
import '../../core/labels.dart';
import '../../data/models/residue.dart';

/// Card de resíduo usado no marketplace e em "Meus resíduos".
class ResidueCard extends StatelessWidget {
  const ResidueCard({super.key, required this.residue, this.onTap, this.trailing, this.showCompany = true});

  final Residue residue;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showCompany;

  @override
  Widget build(BuildContext context) {
    final co2 = ImpactCalculator.co2SavedKg(residue.materialType, residue.quantity, residue.unit);
    return TBCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(residue.title, style: TBTypography.subtitle)),
              const SizedBox(width: TBSpacing.xs),
              TBStatusChip(
                  label: Labels.residueStatus(residue.status), tone: Labels.residueTone(residue.status)),
              ?trailing,
            ],
          ),
          const SizedBox(height: TBSpacing.xxs),
          Text(
            '${Labels.material(residue.materialType)} · ${Fmt.quantity(residue.quantity, residue.unit)} · ${residue.location}',
            style: TBTypography.caption.copyWith(color: TBColors.textSecondary),
          ),
          if (showCompany && residue.company != null)
            Text(residue.company!.companyName, style: TBTypography.caption),
          const SizedBox(height: TBSpacing.xs),
          Row(children: [
            const Icon(Icons.eco_outlined, size: 16, color: TBColors.eco),
            const SizedBox(width: TBSpacing.xxs),
            Text('até ${Fmt.kg(co2)} de CO₂ evitado',
                style: TBTypography.caption.copyWith(color: TBColors.eco, fontWeight: FontWeight.w600)),
          ]),
        ],
      ),
    );
  }
}
