import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const LissajousApp());
}

class LissajousApp extends StatelessWidget {
  const LissajousApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lissajous Oscilloscope',
      theme: ThemeData.dark(useMaterial3: true),
      home: const LissajousScreen(),
    );
  }
}

class LissajousScreen extends StatefulWidget {
  const LissajousScreen({super.key});

  @override
  State<LissajousScreen> createState() => _LissajousScreenState();
}

class _LissajousScreenState extends State<LissajousScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _freqX = 3.0;
  double _freqY = 4.0;
  double _phaseDeg = 45.0;
  bool _autoSweep = true;
  int _colorTheme = 0;

  final List<(String, Color)> _phosphorColors = const [
    ('P31 Green', Color(0xFF00E676)),
    ('Cyber Cyan', Color(0xFF00E5FF)),
    ('Amber CRT', Color(0xFFFFAB00)),
    ('Plasma Pink', Color(0xFFFF4081)),
  ];

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..addListener(() {
            if (_autoSweep) {
              setState(() {
                _phaseDeg = (_phaseDeg + 0.8) % 360.0;
              });
            }
          });
    _controller.repeat();
  }

  void _applyPreset(double fx, double fy, double phase) {
    setState(() {
      _freqX = fx;
      _freqY = fy;
      _phaseDeg = phase;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activePhosphor = _phosphorColors[_colorTheme];

    return Scaffold(
      backgroundColor: const Color(0xFF060910),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Lissajous Oscilloscope',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => setState(() => _autoSweep = !_autoSweep),
            icon: Icon(_autoSweep ? Icons.sync : Icons.sync_disabled),
            tooltip: 'Toggle Auto Phase Sweep',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _presetChip('3:2', () => _applyPreset(3, 2, 90)),
                    _presetChip('3:4', () => _applyPreset(3, 4, 45)),
                    _presetChip('5:4', () => _applyPreset(5, 4, 30)),
                    _presetChip('7:6', () => _applyPreset(7, 6, 60)),
                  ],
                ),
                Row(
                  children: List.generate(_phosphorColors.length, (i) {
                    final color = _phosphorColors[i].$2;
                    return GestureDetector(
                      onTap: () => setState(() => _colorTheme = i),
                      child: Container(
                        margin: const EdgeInsets.only(left: 6),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: _colorTheme == i
                              ? Border.all(color: Colors.white, width: 2.2)
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF090E18),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: activePhosphor.$2.withValues(alpha: 0.35),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: CustomPaint(
                    painter: _LissajousPainter(
                      freqX: _freqX,
                      freqY: _freqY,
                      phaseRad: _phaseDeg * pi / 180.0,
                      beamColor: activePhosphor.$2,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _sliderControl(
              'Freq X (a)',
              _freqX.round().toString(),
              _freqX,
              1,
              9,
              8,
              (v) => setState(() => _freqX = v.roundToDouble()),
              activePhosphor.$2,
            ),
            _sliderControl(
              'Freq Y (b)',
              _freqY.round().toString(),
              _freqY,
              1,
              9,
              8,
              (v) => setState(() => _freqY = v.roundToDouble()),
              activePhosphor.$2,
            ),
            _sliderControl(
              'Phase (δ)',
              '${_phaseDeg.round()}°',
              _phaseDeg,
              0,
              360,
              null,
              (v) => setState(() {
                _autoSweep = false;
                _phaseDeg = v;
              }),
              activePhosphor.$2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _presetChip(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: ActionChip(
        label: Text(
          label,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
        onPressed: onTap,
      ),
    );
  }

  Widget _sliderControl(
    String label,
    String valText,
    double value,
    double min,
    double max,
    int? divisions,
    ValueChanged<double> onChanged,
    Color accent,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: accent,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            valText,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _LissajousPainter extends CustomPainter {
  final double freqX;
  final double freqY;
  final double phaseRad;
  final Color beamColor;

  _LissajousPainter({
    required this.freqX,
    required this.freqY,
    required this.phaseRad,
    required this.beamColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Oscilloscope reticle grid
    final gridPaint = Paint()
      ..color = beamColor.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;

    const divisions = 8;
    for (int i = 1; i < divisions; i++) {
      final gx = size.width * (i / divisions);
      final gy = size.height * (i / divisions);
      canvas.drawLine(Offset(gx, 0), Offset(gx, size.height), gridPaint);
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), gridPaint);
    }

    // Center crosshair axes
    final axisPaint = Paint()
      ..color = beamColor.withValues(alpha: 0.22)
      ..strokeWidth = 1.3;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      axisPaint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axisPaint,
    );

    // Lissajous curve x = A sin(a*t + δ), y = B sin(b*t)
    final center = Offset(size.width / 2, size.height / 2);
    final ampX = size.width * 0.41;
    final ampY = size.height * 0.41;

    final curve = Path();
    const int samples = 720;
    for (int i = 0; i <= samples; i++) {
      final t = (i / samples) * 2 * pi;
      final px = center.dx + ampX * sin(freqX * t + phaseRad);
      final py = center.dy + ampY * sin(freqY * t);
      if (i == 0) {
        curve.moveTo(px, py);
      } else {
        curve.lineTo(px, py);
      }
    }

    // Outer phosphor glow
    canvas.drawPath(
      curve,
      Paint()
        ..color = beamColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );

    // Sharp core beam
    canvas.drawPath(
      curve,
      Paint()
        ..color = beamColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LissajousPainter oldDelegate) => true;
}
