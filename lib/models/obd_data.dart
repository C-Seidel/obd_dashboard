class ObdData {
  final double speed;
  final double rpm;
  final double coolantTemp;
  final double intakeTemp;
  final double intakeMap;
  final int throttle;
  final double engineLoad;
  final double maf;
  final double fuelLevel;
  final double fuelRail;
  final double contModV;
  final int runTimeSeconds;

  // small histories for sparklines (optional/mocked)
  final List<double> mafHistory;
  final List<double> fuelRailHistory;

  const ObdData({
    required this.speed,
    required this.rpm,
    required this.coolantTemp,
    required this.intakeTemp,
    required this.intakeMap,
    required this.throttle,
    required this.engineLoad,
    required this.maf,
    required this.fuelLevel,
    required this.fuelRail,
    required this.contModV,
    required this.runTimeSeconds,
    this.mafHistory = const [],
    this.fuelRailHistory = const [],
  });

  factory ObdData.zero() => const ObdData(
    speed: 0.0,
    rpm: 0.0,
    coolantTemp: 0.0,
    intakeTemp: 0.0,
    intakeMap: 0.0,
    throttle: 0,
    engineLoad: 0.0,
    maf: 0.0,
    fuelLevel: 0.0,
    fuelRail: 0.0,
    contModV: 0.0,
    runTimeSeconds: 0,
    mafHistory: <double>[],
    fuelRailHistory: <double>[],
  );

  // optional: helper to build from Firestore map later
  factory ObdData.fromMap(Map<String, dynamic> m) {
    double toD(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    List<double> listFrom(dynamic v) {
      if (v == null) return <double>[];
      if (v is List) return v.map((e) => toD(e)).toList();
      return <double>[];
    }

    return ObdData(
      speed: toD(m['speed']),
      rpm: toD(m['rpm']),
      coolantTemp: toD(m['coolantTemp']),
      intakeTemp: toD(m['intakeTemp']),
      intakeMap: toD(m['intakeMap']),
      throttle:
          (m['throttle'] ?? 0) is int
              ? (m['throttle'] as int)
              : toD(m['throttle']).toInt(),
      engineLoad: toD(m['engineLoad']),
      maf: toD(m['maf']),
      fuelLevel: toD(m['fuelLevel']),
      fuelRail: toD(m['fuelRail']),
      contModV: toD(m['contModV']),
      runTimeSeconds:
          (m['runTimeSeconds'] ?? 0) is int
              ? (m['runTimeSeconds'] as int)
              : toD(m['runTimeSeconds']).toInt(),
      mafHistory: listFrom(m['mafHistory']),
      fuelRailHistory: listFrom(m['fuelRailHistory']),
    );
  }
}
