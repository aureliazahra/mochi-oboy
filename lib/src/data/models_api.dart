class MochiState {
  final String deviceName;
  final bool online;
  final DateTime? lastInteraction;
  final Emotion emotion;
  final double temperatureC;
  final double temperatureDeltaPctLastHour;
  final bool touchActive;
  final int motionTiltDeg;
  final Gps gps;
  final DailyStats dailyStats;

  MochiState({
    required this.deviceName,
    required this.online,
    required this.lastInteraction,
    required this.emotion,
    required this.temperatureC,
    required this.temperatureDeltaPctLastHour,
    required this.touchActive,
    required this.motionTiltDeg,
    required this.gps,
    required this.dailyStats,
  });

  factory MochiState.fromJson(Map<String, dynamic> j) {
    DateTime? parseDt(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString())?.toUtc();
    }

    return MochiState(
      deviceName: (j['deviceName'] ?? 'MOCHI').toString(),
      online: (j['online'] ?? false) == true,
      lastInteraction: parseDt(j['lastInteractionIso']),
      emotion: Emotion.fromJson((j['emotion'] ?? {}) as Map<String, dynamic>),
      temperatureC: (j['temperatureC'] ?? 0).toDouble(),
      temperatureDeltaPctLastHour:
          (j['temperatureDeltaPctLastHour'] ?? 0).toDouble(),
      touchActive: (j['touchActive'] ?? false) == true,
      motionTiltDeg: (j['motionTiltDeg'] ?? 0) as int,
      gps: Gps.fromJson((j['gps'] ?? {}) as Map<String, dynamic>),
      dailyStats:
          DailyStats.fromJson((j['dailyStats'] ?? {}) as Map<String, dynamic>),
    );
  }
}

class Emotion {
  final String key;
  final String title;
  final String subtitle;
  final String emoji;

  Emotion({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.emoji,
  });

  factory Emotion.fromJson(Map<String, dynamic> j) => Emotion(
        key: (j['key'] ?? 'neutral').toString(),
        title: (j['title'] ?? 'Neutral').toString(),
        subtitle: (j['subtitle'] ?? '').toString(),
        emoji: (j['emoji'] ?? '🙂').toString(),
      );
}

class Gps {
  final double lat;
  final double lng;

  Gps({required this.lat, required this.lng});

  factory Gps.fromJson(Map<String, dynamic> j) => Gps(
        lat: (j['lat'] ?? 0).toDouble(),
        lng: (j['lng'] ?? 0).toDouble(),
      );
}

class DailyStats {
  final int touched;
  final int moved;
  final int flipped;

  DailyStats({required this.touched, required this.moved, required this.flipped});

  factory DailyStats.fromJson(Map<String, dynamic> j) => DailyStats(
        touched: (j['touched'] ?? 0) as int,
        moved: (j['moved'] ?? 0) as int,
        flipped: (j['flipped'] ?? 0) as int,
      );
}

class TempPoint {
  final DateTime t;
  final double v;

  TempPoint({required this.t, required this.v});

  factory TempPoint.fromJson(Map<String, dynamic> j) => TempPoint(
        t: DateTime.parse(j['t'].toString()).toUtc(),
        v: (j['v'] ?? 0).toDouble(),
      );
}