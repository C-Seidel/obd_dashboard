import 'dart:async';
import 'dart:math';
import '../models/obd_data.dart';

class MockObdData {
  static final _rnd = Random();

  static Stream<ObdData> get stream {
    return Stream<ObdData>.periodic(const Duration(milliseconds: 360), (tick) {
      final t = tick / 8.0;
      final speed = (50 + 40 * sin(t) + 20 * sin(t / 3) + _rnd.nextDouble() * 6)
          .abs()
          .clamp(0, 240);
      final rpm = (1500 + 1400 * sin(t * 1.3) + _rnd.nextDouble() * 300)
          .abs()
          .clamp(0, 8000);
      final coolant = (80 + 6 * sin(t / 5) + _rnd.nextDouble() * 2).abs().clamp(
        -40,
        120,
      );
      final intake = (35 + 4 * sin(t / 4) + _rnd.nextDouble() * 2).abs().clamp(
        -40,
        150,
      );
      final map = (40 + 20 * sin(t / 6) + _rnd.nextDouble() * 10).abs().clamp(
        0,
        250,
      );
      final throttle = (10 + 30 * sin(t / 2) + _rnd.nextDouble() * 6)
          .abs()
          .toInt()
          .clamp(0, 100);
      final load = (30 + 20 * sin(t / 2.4) + _rnd.nextDouble() * 10)
          .abs()
          .clamp(0, 100);
      final maf = (((200 + 80 * sin(t / 3)) + _rnd.nextDouble() * 10) / 1)
          .abs()
          .clamp(0, 400);
      final fuel = (40 + 30 * sin(t / 7) + _rnd.nextDouble() * 10).abs().clamp(
        0,
        100,
      );
      final fuelRail = (200 + 20 * sin(t / 9) + _rnd.nextDouble() * 10)
          .abs()
          .clamp(0, 600);
      final contV = (12 + 0.3 * sin(t / 4) + _rnd.nextDouble() * 0.2)
          .abs()
          .clamp(9, 16);
      final runTime = (tick * 0.36).toInt();

      final mafHist = List.generate(
        20,
        (i) => (maf * (0.6 + 0.4 * (i / 20))).clamp(0, 400).toDouble(),
      );
      final frHist = List.generate(
        20,
        (i) => (fuelRail * (0.6 + 0.4 * (i / 20))).clamp(0, 600).toDouble(),
      );

      return ObdData(
        speed: speed.toDouble(),
        rpm: rpm.toDouble(),
        coolantTemp: coolant.toDouble(),
        intakeTemp: intake.toDouble(),
        intakeMap: map.toDouble(),
        throttle: throttle,
        engineLoad: load.toDouble(),
        maf: maf.toDouble(),
        fuelLevel: fuel.toDouble(),
        fuelRail: fuelRail.toDouble(),
        contModV: contV.toDouble(),
        runTimeSeconds: runTime,
        mafHistory: mafHist,
        fuelRailHistory: frHist,
      );
    }).asBroadcastStream();
  }
}
