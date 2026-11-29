import 'package:flutter/material.dart';

class Pal {
  const Pal({
    required this.bg,
    required this.panel,
    required this.ink,
    required this.onInk,
    required this.mute,
    required this.line,
    required this.grid,
    required this.acc,
    required this.ok,
    required this.blue,
    required this.warn,
  });
  final Color bg, panel, ink, onInk, mute, line, grid, acc, ok, blue, warn;
}

const lightPal = Pal(
  bg: Color(0xFFF3F4F2),
  panel: Colors.white,
  ink: Color(0xFF1B2430),
  onInk: Colors.white,
  mute: Color(0xFF6B7683),
  line: Color(0xFFDFE3E7),
  grid: Color(0xFFE3E6EA),
  acc: Color(0xFFE4572E),
  ok: Color(0xFF2F7D57),
  blue: Color(0xFF3B6EA5),
  warn: Color(0xFFB7791F),
);

const darkPal = Pal(
  bg: Color(0xFF0F1318),
  panel: Color(0xFF181D24),
  ink: Color(0xFFE6EAEE),
  onInk: Color(0xFF0F1318),
  mute: Color(0xFF8E99A6),
  line: Color(0xFF2B323B),
  grid: Color(0xFF262C34),
  acc: Color(0xFFFF7A52),
  ok: Color(0xFF4CB586),
  blue: Color(0xFF6FA3DB),
  warn: Color(0xFFD9A441),
);

/// Текущая палитра: переключается флагом [dark] (выставляется в MaterialApp.builder).
class C {
  static bool dark = false;
  static Pal get _p => dark ? darkPal : lightPal;
  static Color get bg => _p.bg;
  static Color get panel => _p.panel;
  static Color get ink => _p.ink;
  static Color get onInk => _p.onInk;
  static Color get mute => _p.mute;
  static Color get line => _p.line;
  static Color get grid => _p.grid;
  static Color get acc => _p.acc;
  static Color get ok => _p.ok;
  static Color get blue => _p.blue;
  static Color get warn => _p.warn;
}

double? numOf(dynamic v) => v is num ? v.toDouble() : null;

String fmtNum(dynamic v) {
  if (v is num) {
    if (v.isFinite && v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }
  return '${v ?? ''}';
}

enum Phase { off, idle, rec, land, search }

const Map<Phase, List<String>> phaseText = {
  Phase.idle: ['Ожидание', 'Готов к записи'],
  Phase.rec: ['Запись', 'Идёт запись траектории'],
  Phase.land: ['Приземлился', 'Траектория готова'],
  Phase.search: ['Поиск', 'Режим поиска устройства'],
  Phase.off: ['Ожидание', 'Нет подключения к устройству'],
};

Color phaseColor(Phase p) {
  switch (p) {
    case Phase.rec:
      return C.acc;
    case Phase.land:
      return C.ok;
    case Phase.search:
      return C.blue;
    default:
      return C.mute;
  }
}

class MetricDef {
  final String key, label, unit;
  final int digits;
  const MetricDef(this.key, this.label, this.unit, this.digits);
}

const metricDefs = [
  MetricDef('alt', 'Высота', 'м', 1),
  MetricDef('vel', 'Скорость снижения', 'м/с', 1),
  MetricDef('ws', 'Ветер', 'м/с', 1),
  MetricDef('wd', 'Направление ветра', '°', 0),
  MetricDef('t', 'Температура', '°C', 1),
  MetricDef('h', 'Влажность', '%', 0),
  MetricDef('p', 'Давление', 'гПа', 1),
  MetricDef('mf', 'Магнитное поле', 'мкТ', 1),
  MetricDef('sat', 'Спутники', '', 0),
];

const dirNames = [
  'север',
  'северо-восток',
  'восток',
  'юго-восток',
  'юг',
  'юго-запад',
  'запад',
  'северо-запад'
];

/// Одна точка траектории.
class TPoint {
  final double timestamp;
  final double altitude, velocity, windSpeed, windDirection, windX, windY;
  final double? temperature, humidity, pressure, magneticField;
  final double ax, ay, az, roll, pitch, yaw;
  final int status;
  double t = 0, dx = 0, dy = 0;

  TPoint({
    required this.timestamp,
    required this.altitude,
    required this.velocity,
    required this.windSpeed,
    required this.windDirection,
    required this.windX,
    required this.windY,
    required this.temperature,
    required this.humidity,
    required this.pressure,
    required this.magneticField,
    required this.ax,
    required this.ay,
    required this.az,
    required this.roll,
    required this.pitch,
    required this.yaw,
    required this.status,
  });

  factory TPoint.fromMap(Map m) {
    double g(String k) => numOf(m[k]) ?? 0;
    return TPoint(
      timestamp: numOf(m['timestamp']) ??
          DateTime.now().millisecondsSinceEpoch.toDouble(),
      altitude: g('altitude'),
      velocity: g('velocity'),
      windSpeed: g('wind_speed'),
      windDirection: g('wind_direction'),
      windX: g('wind_speed_x'),
      windY: g('wind_speed_y'),
      temperature: numOf(m['temperature']),
      humidity: numOf(m['humidity']),
      pressure: numOf(m['pressure']),
      magneticField: numOf(m['magnetic_field']),
      ax: g('ax'),
      ay: g('ay'),
      az: g('az'),
      roll: g('roll'),
      pitch: g('pitch'),
      yaw: g('yaw'),
      status: (numOf(m['status']) ?? 0).toInt(),
    );
  }
}

class WindRow {
  final String start, end, samples;
  final double speed, dir;
  WindRow(this.start, this.end, this.speed, this.dir, this.samples);

  factory WindRow.fromMap(Map m) => WindRow(
        fmtNum(m['altitude_start']),
        fmtNum(m['altitude_end']),
        numOf(m['speed_avg']) ?? 0,
        numOf(m['direction_avg']) ?? 0,
        fmtNum(m['samples']),
      );

  Map<String, dynamic> toJson() => {
        'altitude_start': start,
        'altitude_end': end,
        'speed_avg': speed,
        'direction_avg': dir,
        'samples': samples,
      };
}

class LogEntry {
  final DateTime time;
  final String msg, type;
  LogEntry(this.time, this.msg, this.type);
}
