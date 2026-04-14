import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mochioboy/src/ui/widgets/soft_card';
import 'package:timeago/timeago.dart' as timeago;
import '../state/dashboard_controller.dart';


class HomePage extends ConsumerWidget {
  final VoidCallback onGoSensors;
  const HomePage({super.key, required this.onGoSensors});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dashboardControllerProvider);
    final ctrl = ref.read(dashboardControllerProvider.notifier);
    final s = data.state;

    String lastInteractionText() {
      if (s?.lastInteraction == null) return 'Last interaction: -';
      return 'Last interaction: ${timeago.format(s!.lastInteraction!.toLocal())}';
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: ctrl.refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.blue.withOpacity(0.12),
                  child: const Icon(Icons.smart_toy_outlined, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s?.deviceName ?? 'MOCHI',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: (s?.online ?? false)
                                ? const Color(0xFF46D17D)
                                : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          (s?.online ?? false) ? 'ONLINE' : 'OFFLINE',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      ],
                    )
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => ctrl.refresh(),
                  icon: const Icon(Icons.refresh_rounded),
                )
              ],
            ),
            const SizedBox(height: 18),

            SoftCard(
              child: Column(
                children: [
                  Text(
                    'ROBOT EMOTION',
                    style: TextStyle(
                      letterSpacing: 3,
                      fontWeight: FontWeight.w700,
                      color: Colors.blue.shade500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(s?.emotion.emoji ?? '🙂', style: const TextStyle(fontSize: 64)),
                  const SizedBox(height: 10),
                  Text(
                    s?.emotion.title ?? 'Loading...',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s?.emotion.subtitle ?? '',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F3F6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 18, color: Colors.grey.shade600),
                        const SizedBox(width: 8),
                        Text(lastInteractionText(),
                            style: TextStyle(color: Colors.grey.shade700)),
                      ],
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 18),

            SoftCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TEMPERATURE',
                            style: TextStyle(
                              letterSpacing: 3,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade600,
                            )),
                        const SizedBox(height: 10),
                        Text(
                          '${(s?.temperatureC ?? 0).toStringAsFixed(0)}° C',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                size: 18, color: Color(0xFF2DBE60)),
                            const SizedBox(width: 8),
                            Text(
                              _tempStatus(s?.temperatureC),
                              style: const TextStyle(
                                color: Color(0xFF2DBE60),
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 92,
                    height: 92,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _tempToProgress(s?.temperatureC ?? 0),
                          strokeWidth: 10,
                          strokeCap: StrokeCap.round,
                          color: const Color(0xFF2DBE60),
                          backgroundColor: const Color(0xFFE9EDF2),
                        ),
                        const Icon(Icons.thermostat_rounded,
                            color: Color(0xFF2DBE60), size: 30)
                      ],
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 18),

            Text('DAILY STATS',
                style: TextStyle(
                  letterSpacing: 4,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _StatBubble(
                    color: const Color(0xFF2F9BFF),
                    bg: const Color(0xFFEAF5FF),
                    icon: Icons.touch_app_rounded,
                    label: 'Touched',
                    value: (s?.dailyStats.touched ?? 0).toString(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBubble(
                    color: const Color(0xFF8B5CF6),
                    bg: const Color(0xFFF2ECFF),
                    icon: Icons.open_with_rounded,
                    label: 'Moved',
                    value: (s?.dailyStats.moved ?? 0).toString(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBubble(
                    color: const Color(0xFFFF8A3D),
                    bg: const Color(0xFFFFF1E8),
                    icon: Icons.flip_rounded,
                    label: 'Flipped',
                    value: (s?.dailyStats.flipped ?? 0).toString(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            if (data.error != null)
              Text('Error: ${data.error}', style: const TextStyle(color: Colors.red)),

            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onGoSensors,
              icon: const Icon(Icons.monitor_heart_outlined),
              label: const Text('Open Sensor Insights'),
            ),
          ],
        ),
      ),
    );
  }

  static String _tempStatus(double? t) {
    final v = t ?? 0;
    if (v < 18) return 'Feeling cold';
    if (v <= 28) return 'Feeling comfy';
    return 'Feeling hot';
  }

  static double _tempToProgress(double t) {
    final clamped = t.clamp(0, 40);
    return clamped / 40.0;
  }
}

class _StatBubble extends StatelessWidget {
  final Color color;
  final Color bg;
  final IconData icon;
  final String label;
  final String value;

  const _StatBubble({
    required this.color,
    required this.bg,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(60),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}