import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import '../models/obd_data.dart';

class GaugesPage extends StatelessWidget {
  final ValueListenable<ObdData> latestListenable;
  final double speed;
  final double rpm;

  const GaugesPage({
    super.key,
    required this.latestListenable,
    required this.speed,
    required this.rpm,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ObdData>(
      valueListenable: latestListenable,
      builder: (context, latest, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            // Narrow phones: stack speed (big) above a row with RPM + Fuel/Volt
            if (width < 700) {
              final speedHeight = max(220.0, height * 0.55);
              final smallHeight = max(140.0, height * 0.36);

              return Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    // Big speed gauge (full width)
                    SizedBox(
                      height: speedHeight,
                      child: _buildSpeedCard(speed, speedHeight),
                    ),
                    const SizedBox(height: 12),
                    // Row with RPM and Fuel/Volt
                    SizedBox(
                      height: smallHeight,
                      child: Row(
                        children: [
                          Expanded(child: _buildRpmCard(rpm, smallHeight)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildFuelVoltCard(
                              context,
                              latest,
                              smallHeight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            // Wide screens: original 3-column layout
            final gaugeHeight = max(300.0, height * 0.86);
            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: SizedBox(
                height: gaugeHeight,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: gaugeHeight,
                        child: _buildRpmCard(rpm, gaugeHeight),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: SizedBox(
                        height: gaugeHeight,
                        child: _buildSpeedCard(speed, gaugeHeight),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: gaugeHeight,
                        child: _buildFuelVoltCard(context, latest, gaugeHeight),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRpmCard(double rpm, double availableHeight) {
    final gaugeSize = max(140.0, availableHeight * 0.9);
    return Card(
      color: const Color(0xFF0E1216),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: SizedBox(
          height: gaugeSize,
          child: SfRadialGauge(
            axes: [
              RadialAxis(
                minimum: 0,
                maximum: 8000,
                interval: 1000,
                showLabels: true,
                radiusFactor: 0.95,
                pointers: [
                  NeedlePointer(
                    value: rpm,
                    enableAnimation: true,
                    needleLength: 0.72,
                  ),
                ],
                annotations: [
                  GaugeAnnotation(
                    widget: Text(
                      '${rpm.toInt()} rpm',
                      style: const TextStyle(fontSize: 16),
                    ),
                    angle: 90,
                    positionFactor: 0.62,
                  ),
                ],
                ranges: [
                  GaugeRange(
                    startValue: 0,
                    endValue: 4000,
                    startWidth: 8,
                    endWidth: 8,
                    color: Colors.green,
                  ),
                  GaugeRange(
                    startValue: 4000,
                    endValue: 6000,
                    startWidth: 8,
                    endWidth: 8,
                    color: Colors.orange,
                  ),
                  GaugeRange(
                    startValue: 6000,
                    endValue: 8000,
                    startWidth: 8,
                    endWidth: 8,
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedCard(double speed, double availableHeight) {
    final gaugeSize = max(240.0, availableHeight * 0.96);
    return Card(
      color: const Color(0xFF0E1216),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: SizedBox(
          height: gaugeSize,
          child: SfRadialGauge(
            axes: [
              RadialAxis(
                minimum: 0,
                maximum: 240,
                interval: 20,
                showTicks: true,
                showLabels: true,
                radiusFactor: 0.96,
                pointers: [
                  NeedlePointer(
                    value: speed,
                    enableAnimation: true,
                    needleLength: 0.74,
                  ),
                ],
                annotations: [
                  GaugeAnnotation(
                    widget: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${speed.toInt()} km/h',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('Speed'),
                      ],
                    ),
                    angle: 90,
                    positionFactor: 0.68,
                  ),
                ],
                ranges: [
                  GaugeRange(
                    startValue: 0,
                    endValue: 80,
                    startWidth: 12,
                    endWidth: 12,
                    color: Colors.green,
                  ),
                  GaugeRange(
                    startValue: 80,
                    endValue: 160,
                    startWidth: 12,
                    endWidth: 12,
                    color: Colors.orange,
                  ),
                  GaugeRange(
                    startValue: 160,
                    endValue: 240,
                    startWidth: 12,
                    endWidth: 12,
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFuelVoltCard(
    BuildContext context,
    ObdData latest,
    double availableHeight,
  ) {
    // compute a square size so the gauge is large and readable
    final size = min(
      availableHeight * 0.9,
      MediaQuery.of(context).size.width * 0.28,
    ).clamp(120.0, double.infinity);
    final accent = Theme.of(context).colorScheme.secondary;

    return Card(
      color: const Color(0xFF0E1216),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: SfRadialGauge(
                axes: [
                  RadialAxis(
                    minimum: 0,
                    maximum: 100,
                    showLabels: false,
                    showTicks: true,
                    interval: 25,
                    minorTicksPerInterval: 0,
                    radiusFactor: 0.9,
                    pointers: [
                      RangePointer(
                        value: latest.fuelLevel.clamp(0.0, 100.0),
                        enableAnimation: true,
                        width: 0.24, // thicker arc
                        color: accent,
                      ),
                      MarkerPointer(
                        value: latest.fuelLevel.clamp(0.0, 100.0),
                        markerType: MarkerType.circle,
                        markerHeight: size * 0.12,
                        markerWidth: size * 0.12,
                        color: Colors.white,
                      ),
                    ],
                    annotations: [
                      GaugeAnnotation(
                        widget: Text(
                          '${latest.fuelLevel.toInt()} %',
                          style: const TextStyle(fontSize: 18),
                        ),
                        angle: 90,
                        positionFactor: 0.6,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bolt, size: 18, color: Colors.amber),
                const SizedBox(width: 6),
                Text('${latest.contModV.toStringAsFixed(1)} V'),
              ],
            ),
            const SizedBox(height: 6),
            Text('Fuel', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
