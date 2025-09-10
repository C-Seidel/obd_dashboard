import 'dart:async';
import 'dart:collection';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/obd_data.dart';
import '../services/mock_obd.dart';
import 'gauges.dart';
import 'meters.dart';
import 'graphs.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _selectedIndex = 0;

  // Primary source of truth for the latest sample:
  // pages can be migrated to listen to this ValueNotifier for fine-grained updates.
  final ValueNotifier<ObdData> latestNotifier = ValueNotifier(ObdData.zero());

  // Histories use ListQueue for O(1) removals from the front.
  final ListQueue<double> _speedHistory = ListQueue<double>();
  final ListQueue<double> _rpmHistory = ListQueue<double>();
  late Stream<ObdData> _stream;
  StreamSubscription<ObdData>? _sub;
  final int historyMax = 120;
  bool useMock = true; // toggle if you wire real Firestore later

  // rate-limit UI updates (ms) for full-screen rebuilds (keeps things smooth)
  final Duration _uiThrottle = const Duration(milliseconds: 100);
  DateTime _lastSetState = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _stream = MockObdData.stream;
    _sub = _stream.listen(_onData);
  }

  @override
  void dispose() {
    _sub?.cancel();
    latestNotifier.dispose();
    super.dispose();
  }

  void _onData(ObdData d) {
    // update notifier (lightweight) so widgets listening to it can react immediately
    latestNotifier.value = d;

    // maintain efficient histories
    _speedHistory.addLast(d.speed);
    _rpmHistory.addLast(d.rpm);
    if (_speedHistory.length > historyMax) _speedHistory.removeFirst();
    if (_rpmHistory.length > historyMax) _rpmHistory.removeFirst();

    // throttle full rebuilds of this Scaffold (navigation bar, other heavy widgets)
    final now = DateTime.now();
    if (now.difference(_lastSetState) >= _uiThrottle) {
      _lastSetState = now;
      if (!mounted) return;
      setState(() {
        // intentionally empty: we mutate state above and only need to trigger rebuild
        // occasionally for things that aren't listening to latestNotifier yet.
      });
    }
  }

  // call this to switch between mock / firestore streams
  Future<void> _switchStream(bool useMockValue) async {
    // cancel previous subscription cleanly and await it
    await _sub?.cancel();

    // reset state and attach the new stream
    setState(() {
      useMock = useMockValue;
      latestNotifier.value = ObdData.zero();
      _speedHistory.clear();
      _rpmHistory.clear();
      _stream = useMock ? MockObdData.stream : firestoreStream();
      _sub = _stream.listen(_onData);
    });
  }

  // placeholder for future Firestore mapping
  Stream<ObdData> firestoreStream() {
    // Example:
    // return FirebaseFirestore.instance
    //   .collection('devices')
    //   .doc('device-123')
    //   .snapshots()
    //   .map((snap) => ObdData.fromMap(snap.data()!));
    return const Stream<ObdData>.empty();
  }

  // small smoothing helper (works with ListQueue)
  double smooth(Iterable<double> iter, [int window = 4]) {
    final list = iter.toList();
    if (list.isEmpty) return 0.0;
    final n = min(window, list.length);
    final sub = list.sublist(list.length - n);
    return sub.reduce((a, b) => a + b) / sub.length;
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      GaugesPage(
        latestListenable: latestNotifier,
        speed: smooth(_speedHistory, 3),
        rpm: smooth(_rpmHistory, 3),
      ),
      MetersPage(latestListenable: latestNotifier),
      GraphsPage(
        latestListenable: latestNotifier,
        speedHistory: List<double>.from(_speedHistory),
        rpmHistory: List<double>.from(_rpmHistory),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF048434), // <-- new green
        title: Row(
          children: [
            const Icon(Icons.directions_car),
            const SizedBox(width: 8),
            const Text('OBD Dashboard'),
            const Spacer(),
            // clickable mock toggle
            Row(
              children: [
                const Text('Mock'),
                Switch(value: useMock, onChanged: (v) => _switchStream(v)),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(
          0xFF048434,
        ), // <-- selected item uses same green
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.speed), label: 'Gauges'),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Meters'),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'Graphs',
          ),
        ],
      ),
    );
  }
}
