import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class SmallGaugeTile extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final double min;
  final double max;
  final double? warningStart;

  /// how tall to render the embedded gauge area
  final double gaugeHeight;

  const SmallGaugeTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    this.warningStart,
    this.gaugeHeight = 70,
  });

  @override
  Widget build(BuildContext context) {
    final danger = warningStart != null && value >= warningStart!;
    final theme = Theme.of(context);
    // pick an accent color that contrasts well on dark background
    final accent = theme.colorScheme.secondary;
    // Compute a reasonable tick interval (4 major ticks)
    final interval = ((max - min) / 4).clamp(1.0, double.infinity);

    return Card(
      color: const Color(0xFF101318),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // label closer to the gauge
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            // gauge area: square so the circle scales predictably
            SizedBox(
              height: gaugeHeight,
              width: gaugeHeight,
              child: Center(
                child: SfRadialGauge(
                  axes: [
                    RadialAxis(
                      minimum: min,
                      maximum: max,
                      showLabels: false,
                      showTicks: true,
                      interval: interval,
                      minorTicksPerInterval: 0,
                      radiusFactor: 0.9,
                      // thicker arc for the filled portion
                      pointers: [
                        RangePointer(
                          value: value.clamp(min, max),
                          width: 0.22, // thicker visual arc
                          color: accent,
                          enableAnimation: true,
                        ),
                        // visible marker so you can always spot the current value
                        MarkerPointer(
                          value: value.clamp(min, max),
                          markerType: MarkerType.circle,
                          markerHeight: gaugeHeight * 0.12,
                          markerWidth: gaugeHeight * 0.12,
                          color: Colors.white,
                        ),
                      ],
                      annotations: [
                        GaugeAnnotation(
                          widget: Text(
                            '${value.toInt()} $unit',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          angle: 90,
                          positionFactor: 0.6,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (danger) const SizedBox(height: 6),
            if (danger)
              Text('High', style: TextStyle(color: Colors.orangeAccent)),
          ],
        ),
      ),
    );
  }
}
