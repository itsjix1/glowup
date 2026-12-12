import 'package:material_ui/material_ui.dart';

import 'package:glow_up/shared/widgets/section_title.dart';

class TopLine extends StatelessWidget {
  final String label, trailing;
  const TopLine({super.key, required this.label, required this.trailing});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: SectionTitle(label)),
      ExcludeSemantics(
        child: Text(trailing, style: const TextStyle(fontSize: 16)),
      ),
    ],
  );
}
