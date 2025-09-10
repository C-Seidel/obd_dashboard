import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/obd_data.dart';
import '../widgets/tile_with_spark.dart';
import '../widgets/sparkline_painter.dart';

class GraphsPage extends StatelessWidget {
  final ValueListenable<ObdData> latestListenable;
  final List<double> speedHistory;
  final List<double> rpmHistory;

  const GraphsPage({
    super.key,
    required this.latestListenable,
    required this.speedHistory,
    required this.rpmHistory,
  });

  @override
  Widget build(BuildContext context) {
    // Responsive grid: fewer columns so tiles are larger and taller
    final screenW = MediaQuery.of(context).size.width;
    final crossCount = screenW > 1000 ? 3 : (screenW > 700 ? 2 : 1);
    // childAspectRatio: width / height (lower -> taller tiles)
    final childAspectRatio =
        screenW > 1000 ? 1.6 : (screenW > 700 ? 1.4 : 1.05);

    return ValueListenableBuilder<ObdData>(
      valueListenable: latestListenable,
      builder: (context, latest, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          child: GridView.count(
            crossAxisCount: crossCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: childAspectRatio,
            children: [
              // Engine Load - bigger sparkline
              TileWithSpark(
                label: 'Engine Load',
                value: '${latest.engineLoad.toInt()} %',
                sparkValues: rpmHistory,
                sparkHeight: 86,
              ),

              // MAF - bigger sparkline
              TileWithSpark(
                label: 'MAF',
                value: '${latest.maf.toStringAsFixed(1)} g/s',
                sparkValues: latest.mafHistory,
                sparkHeight: 86,
              ),

              // Fuel Level - SHOW linear fuel bar ONLY (no sparkline)
              FuelTile(
                latest: latest,
                sparkValues: speedHistory,
                sparkHeight: 0, // 0 hides the sparkline
              ),

              // Fuel Rail
              TileWithSpark(
                label: 'Fuel Rail',
                value: '${latest.fuelRail.toStringAsFixed(1)} kPa',
                sparkValues: latest.fuelRailHistory,
                sparkHeight: 86,
              ),

              // Ctrl Module V (info)
              InfoTile(
                label: 'Ctrl Module V',
                value: '${latest.contModV.toStringAsFixed(1)} V',
              ),

              // Run Time
              InfoTile(
                label: 'Run Time',
                value: _formatRunTime(latest.runTimeSeconds),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatRunTime(int seconds) {
    final d = Duration(seconds: seconds);
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

/// Custom FuelTile: big percent + wide linear bar (no big sparkline beneath)
class FuelTile extends StatelessWidget {
  final ObdData latest;
  final List<double> sparkValues;
  final double sparkHeight;

  const FuelTile({
    super.key,
    required this.latest,
    required this.sparkValues,
    this.sparkHeight = 0,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (latest.fuelLevel.clamp(0.0, 100.0)) / 100.0;
    final barColor =
        pct > 0.6 ? Colors.green : (pct > 0.3 ? Colors.orange : Colors.red);

    return Card(
      color: const Color(0xFF101318),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fuel Level', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '${latest.fuelLevel.toInt()} %',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // big linear bar (full-width)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 18,
                backgroundColor: Colors.grey.shade900,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            // Optional small sparkline (hidden by default)
            if (sparkHeight > 0) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: sparkHeight,
                child: CustomPaint(
                  painter: SparklinePainter2(sparkValues),
                  size: Size.infinite,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
