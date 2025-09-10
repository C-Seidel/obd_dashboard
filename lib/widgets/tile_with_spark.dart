import 'package:flutter/material.dart';
import 'sparkline_painter.dart';

/// A tile that shows a label, a bold value, and a sparkline.
/// You can adjust [sparkHeight] to make the mini-graph taller.
class TileWithSpark extends StatelessWidget {
  final String label;
  final String value;
  final List<double> sparkValues;
  final double sparkHeight;

  const TileWithSpark({
    super.key,
    required this.label,
    required this.value,
    required this.sparkValues,
    this.sparkHeight = 64, // increased default height for better visibility
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF101318),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Center(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: sparkHeight,
              width: double.infinity,
              child: CustomPaint(
                painter: SparklinePainter2(sparkValues),
                size: Size.infinite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple informational tile (same look and feel)
class InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const InfoTile({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF101318),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
