import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/shared/widgets/app_card.dart';

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title, body;
  final CardTone tone;
  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.tone = CardTone.surface,
  });
  @override
  Widget build(BuildContext context) => AppCard(
    tone: tone,
    padding: const EdgeInsets.all(AppSpace.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(icon: icon, size: 40),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpace.xxs),
              Text(
                body,
                style: TextStyle(
                  fontSize: 12,
                  color: tone.foregroundMuted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
