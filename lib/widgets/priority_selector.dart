import 'package:flutter/material.dart';

/// 1 to 5 priority picker. 1 and 2 use hazard red/deep orange so a
/// paramedic scans and hits the right one under stress without reading.
class PrioritySelector extends StatelessWidget {
  final int? selected;
  final ValueChanged<int> onSelect;

  const PrioritySelector({super.key, required this.selected, required this.onSelect});

  // Color per level. 1 = most critical.
  static const Map<int, Color> _colors = {
    1: Color(0xFFB71C1C), // deep red - life threatening
    2: Color(0xFFE64A19), // deep orange - critical
    3: Color(0xFFF9A825), // amber - urgent
    4: Color(0xFF558B2F), // green - stable
    5: Color(0xFF546E7A), // slate - minor
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (i) {
        final level = i + 1;
        final isSelected = selected == level;
        final color = _colors[level]!;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => onSelect(level),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: isSelected ? color : color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: color,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$level',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : color,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
