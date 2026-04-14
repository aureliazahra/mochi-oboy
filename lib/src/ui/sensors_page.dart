import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mochioboy/src/ui/widgets/soft_card';
import '../state/dashboard_controller.dart';


class SensorsPage extends ConsumerWidget {
  final VoidCallback onBackToHome;
  const SensorsPage({super.key, required this.onBackToHome});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dashboardControllerProvider);
    final ctrl = ref.read(dashboardControllerProvider.notifier);
    final s = data.state;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBackToHome,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
              Expanded(
                child: Text('Sensor Insights',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              IconButton(
                onPressed: () => ctrl.refresh(),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text('REAL-TIME TEMPERATURE',
              style: TextStyle(
                letterSpacing: 4,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(s?.temperatureC ?? 0).toStringAsFixed(1)}°C',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F8EF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '↗ ${(s?.temperatureDeltaPctLastHour ?? 0).toStringAsFixed(1)} %',
                  style: const TextStyle(
                    color: Color(0xFF2DBE60),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Text('Last hour', style: TextStyle(color: Colors.grey.shade500)),
            ],
          ),

          const SizedBox(height: 14),

          SoftCard(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 190,
              child: _TempLineChart(points: data.history),
            ),
          ),

          const SizedBox(height: 18),
          Text('Active Sensors', style: Theme.of(context).textTheme.titleLarge),

          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _SensorTile(
                icon: Icons.touch_app_rounded,
                iconColor: const Color(0xFF2F9BFF),
                title: 'Touch Sensor',
                value: (s?.touchActive ?? false) ? 'Active' : 'Inactive',
                activeDot: s?.touchActive ?? false,
              ),
              _SensorTile(
                icon: Icons.open_with_rounded,
                iconColor: const Color(0xFF8B5CF6),
                title: 'Motion (Tilt)',
                value: 'Level: ${s?.motionTiltDeg ?? 0}°',
              ),
              _SensorTile(
                icon: Icons.thermostat_rounded,
                iconColor: const Color(0xFFFF8A3D),
                title: 'Temperature',
                value: '${(s?.temperatureC ?? 0).toStringAsFixed(1)}°C',
              ),
              SoftCard(
                child: Center(
                  child: Text(
                    data.loading ? 'Loading...' : 'OK',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              ),
            ],
          ),

          if (data.error != null) ...[
            const SizedBox(height: 14),
            Text('Error: ${data.error}', style: const TextStyle(color: Colors.red)),
          ]
        ],
      ),
    );
  }
}

class _SensorTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final bool activeDot;

  const _SensorTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    this.activeDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor),
              ),
              const Spacer(),
              if (activeDot)
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF46D17D),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}

class _TempLineChart extends StatelessWidget {
  final List points; // List<TempPoint>
  const _TempLineChart({required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Center(
        child: Text('No data', style: TextStyle(color: Colors.grey.shade500)),
      );
    }

    final spots = <FlSpot>[];
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final v = (p.v as double);
      spots.add(FlSpot(i.toDouble(), v));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF2F9BFF),
            barWidth: 5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          )
        ],
      ),
    );
  }
}