import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/obd_data.dart';
import '../widgets/small_gauge_tile.dart';

class MetersPage extends StatelessWidget {
  final ValueListenable<ObdData> latestListenable;

  const MetersPage({super.key, required this.latestListenable});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ObdData>(
      valueListenable: latestListenable,
      builder: (context, latest, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;

            // Two rows: split available height fairly between the two rows
            // subtract padding and spacing before dividing
            const verticalPadding = 24.0; // top + bottom padding approx
            const rowSpacing = 12.0;
            final usableHeight = max(0.0, h - verticalPadding - rowSpacing);
            final tileHeight = max(160.0, usableHeight / 2);

            // inner gauge height: fraction of the card height
            final gaugeHeight = tileHeight * 0.72;

            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // Row 1: Coolant, Intake Temp
                  SizedBox(
                    height: tileHeight,
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: tileHeight,
                            child: SmallGaugeTile(
                              label: 'Coolant',
                              value: latest.coolantTemp,
                              unit: '°C',
                              min: -40,
                              max: 120,
                              warningStart: 95,
                              gaugeHeight: gaugeHeight,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: tileHeight,
                            child: SmallGaugeTile(
                              label: 'Intake Temp',
                              value: latest.intakeTemp,
                              unit: '°C',
                              min: -40,
                              max: 150,
                              gaugeHeight: gaugeHeight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: rowSpacing),

                  // Row 2: MAP, Throttle
                  SizedBox(
                    height: tileHeight,
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: tileHeight,
                            child: SmallGaugeTile(
                              label: 'MAP',
                              value: latest.intakeMap,
                              unit: 'kPa',
                              min: 0,
                              max: 250,
                              gaugeHeight: gaugeHeight,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: tileHeight,
                            child: SmallGaugeTile(
                              label: 'Throttle',
                              value: latest.throttle.toDouble(),
                              unit: '%',
                              min: 0,
                              max: 100,
                              gaugeHeight: gaugeHeight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
