import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Improved geometric stroke recognizer used on Web (where ML Kit is unavailable)
/// and as a fallback if offline OCR returns empty text.
/// Properly distinguishes crossed '7' from '+' and uses horizontal-overlap clustering.
class StrokeRecognizer {
  static String recognize(List<List<Offset>> rawStrokes) {
    final infos = <_StrokeInfo>[];
    for (final stroke in rawStrokes) {
      if (stroke.isEmpty) continue;
      double minX = stroke.first.dx;
      double maxX = stroke.first.dx;
      double minY = stroke.first.dy;
      double maxY = stroke.first.dy;
      for (final p in stroke) {
        if (p.dx < minX) minX = p.dx;
        if (p.dx > maxX) maxX = p.dx;
        if (p.dy < minY) minY = p.dy;
        if (p.dy > maxY) maxY = p.dy;
      }
      infos.add(_StrokeInfo(
        points: stroke,
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
      ));
    }

    if (infos.isEmpty) return "";

    // Sort left-to-right by left bound (more stable than centerX for wide bars)
    infos.sort((a, b) => a.minX.compareTo(b.minX));

    // Cluster strokes into characters using true horizontal overlap (NOT blind fixed pixel distance)
    final groups = <List<_StrokeInfo>>[];
    for (final s in infos) {
      bool merged = false;
      for (int gi = groups.length - 1; gi >= 0; gi--) {
        final g = groups[gi];
        final double gMinX = g.map((e) => e.minX).reduce(math.min);
        final double gMaxX = g.map((e) => e.maxX).reduce(math.max);
        final double gMinY = g.map((e) => e.minY).reduce(math.min);
        final double gMaxY = g.map((e) => e.maxY).reduce(math.max);

        // Account for stroke thickness (~4px radius) so perfectly vertical/horizontal bars still overlap
        final double overlapX = math.min(s.maxX + 4, gMaxX + 4) - math.max(s.minX - 4, gMinX - 4);
        final double sPaddedW = math.max(s.width + 8, 8);
        final double gPaddedW = math.max((gMaxX - gMinX) + 8, 8);
        final double minWidth = math.min(sPaddedW, gPaddedW);
        final bool verticalProximity = s.minY <= gMaxY + 25 && s.maxY >= gMinY - 25;

        // Tiny dot aligned horizontally with a bar/group belongs to '÷'
        final bool isDot = s.width < 18 && s.height < 18;
        final bool dotAligned = isDot && s.centerX >= gMinX - 4 && s.centerX <= gMaxX + 4 && verticalProximity;

        if ((overlapX > minWidth * 0.30 && verticalProximity) || dotAligned) {
          g.add(s);
          merged = true;
          break;
        }
      }
      if (!merged) {
        groups.add([s]);
      }
    }

    // Re-sort groups left-to-right by horizontal center
    groups.sort((a, b) {
      final double ax = (a.map((e) => e.minX).reduce(math.min) + a.map((e) => e.maxX).reduce(math.max)) / 2;
      final double bx = (b.map((e) => e.minX).reduce(math.min) + b.map((e) => e.maxX).reduce(math.max)) / 2;
      return ax.compareTo(bx);
    });

    final out = StringBuffer();
    for (final g in groups) {
      out.write(_classifyGroup(g));
    }
    return out.toString();
  }

  static String _classifyGroup(List<_StrokeInfo> group) {
    final double minX = group.map((s) => s.minX).reduce(math.min);
    final double maxX = group.map((s) => s.maxX).reduce(math.max);
    final double minY = group.map((s) => s.minY).reduce(math.min);
    final double maxY = group.map((s) => s.maxY).reduce(math.max);
    final double width = math.max(maxX - minX, 1.0);
    final double height = math.max(maxY - minY, 1.0);
    final double centerX = minX + width / 2;
    final double centerY = minY + height / 2;
    final double aspect = width / height;

    // 3-stroke '÷' (horizontal bar + two dots above & below)
    if (group.length == 3) {
      final sorted = [...group]..sort((a, b) => b.width.compareTo(a.width));
      final bar = sorted.first;
      final d1 = sorted[1];
      final d2 = sorted[2];
      if (bar.isHorizontal && d1.width < bar.width * 0.45 && d2.width < bar.width * 0.45) {
        return "÷";
      }
    }

    // 2-stroke symbols: crossed '7', '+', '×', '=', '4', '5'
    if (group.length == 2) {
      final a = group[0];
      final b = group[1];

      // Check crossed '7': one stroke has a top horizontal bar + descending leg,
      // and the other stroke is a shorter horizontal crossbar around mid-height.
      if (_looksLikeCrossedSeven(a, b) || _looksLikeCrossedSeven(b, a)) {
        return "7";
      }

      // Check '=': two parallel non-overlapping horizontal bars
      if (a.isHorizontal && b.isHorizontal && !a.overlapsY(b)) {
        return "=";
      }

      // Check '+' vs '×': two straight overlapping strokes
      if (a.overlaps(b)) {
        final bool aStraight = a.linearity > 0.78;
        final bool bStraight = b.linearity > 0.78;
        if (aStraight && bStraight) {
          if ((a.isVertical && b.isHorizontal) || (a.isHorizontal && b.isVertical)) {
            return "+";
          }
          if (a.isDiagonal && b.isDiagonal) {
            return "×";
          }
        }
        // '4': L-shape + vertical stroke
        if (a.isVertical || b.isVertical) {
          return "4";
        }
      }

      return "5";
    }

    // Single-stroke classification
    final s = group.first;

    // Tiny dot -> decimal point
    if (width < 12 && height < 12) return ".";

    // Straight horizontal bar -> minus
    if (s.isHorizontal && s.linearity > 0.75) return "-";

    // Straight vertical bar -> 1
    if (s.isVertical && s.linearity > 0.75) return "1";

    // Uncrossed '7': top horizontal segment followed by downward-left stroke
    if (_looksLikeSingleSeven(s)) return "7";

    // Loop checks: 0, 8, 6, 9
    final double startEndDist = (s.points.first - s.points.last).distance;
    final bool isClosed = startEndDist < height * 0.42;
    if (isClosed) {
      if (aspect > 0.45 && aspect < 1.35) {
        if (s.points.length > 20) {
          final double midY = s.points[s.points.length ~/ 2].dy;
          if ((midY - centerY).abs() < height * 0.16) return "8";
        }
        return "0";
      }
      return "8";
    }

    // Open curves: 2, 3, 5, 6, 9
    final Offset start = s.points.first;
    final Offset end = s.points.last;

    if (start.dy < centerY && end.dy > centerY) {
      if (end.dx > centerX) return "2";
      if (s.hasHorizontalBottom) return "2";
      return "3";
    }
    if (start.dy > centerY && end.dy < centerY) return "6";
    if (start.dy < centerY && end.dy < centerY) return "9";
    return "5";
  }

  /// Detects a European/Indian crossed '7': main '7' stroke + shorter mid horizontal crossbar.
  static bool _looksLikeCrossedSeven(_StrokeInfo main, _StrokeInfo cross) {
    if (!cross.isHorizontal || cross.linearity < 0.72) return false;
    if (!_looksLikeSingleSeven(main)) return false;
    // Crossbar sits between 25% and 80% down the main stroke height and overlaps it horizontally
    final double relY = (cross.centerY - main.minY) / math.max(main.height, 1);
    final bool verticalRangeOk = relY > 0.22 && relY < 0.82;
    final bool overlaps = cross.minX <= main.maxX && cross.maxX >= main.minX;
    return verticalRangeOk && overlaps;
  }

  /// Checks whether a single stroke starts with a top-left→top-right segment
  /// and then descends downward (un-crossed '7' body).
  static bool _looksLikeSingleSeven(_StrokeInfo s) {
    if (s.points.length < 6 || s.height < 20 || s.width < 12) return false;
    final double aspect = s.width / math.max(s.height, 1);
    if (aspect < 0.35 || aspect > 1.8) return false;

    final int third = math.max(2, s.points.length ~/ 3);
    final Offset pStart = s.points.first;
    final Offset pCorner = s.points[third];
    final Offset pEnd = s.points.last;

    final double dxTop = pCorner.dx - pStart.dx;
    final double dyTop = (pCorner.dy - pStart.dy).abs();
    final bool startsNearTop = pStart.dy < s.minY + s.height * 0.32;
    final bool topBarRight = dxTop > s.width * 0.35 && dyTop < s.height * 0.30;
    final bool dropsDown = (pEnd.dy - pCorner.dy) > s.height * 0.45;
    final bool cornerNearRight = pCorner.dx > s.minX + s.width * 0.55;

    return startsNearTop && topBarRight && dropsDown && cornerNearRight;
  }
}

class _StrokeInfo {
  final List<Offset> points;
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;

  _StrokeInfo({
    required this.points,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
  });

  double get width => maxX - minX;
  double get height => maxY - minY;
  double get centerY => minY + height / 2;
  double get centerX => minX + width / 2;
  double get aspect => width / math.max(height, 1.0);

  double get pathLength {
    double total = 0;
    for (int i = 1; i < points.length; i++) {
      total += (points[i] - points[i - 1]).distance;
    }
    return math.max(total, 1.0);
  }

  double get linearity {
    final direct = (points.last - points.first).distance;
    return (direct / pathLength).clamp(0.0, 1.0);
  }

  bool get isHorizontal => aspect > 1.9;
  bool get isVertical => aspect < 0.48;
  bool get isDiagonal => aspect >= 0.48 && aspect <= 1.9 && linearity > 0.72;

  bool get hasHorizontalBottom {
    if (points.length < 6) return false;
    final tail = points.sublist((points.length * 0.65).floor());
    final dx = (tail.last.dx - tail.first.dx).abs();
    final dy = (tail.last.dy - tail.first.dy).abs();
    return dx > width * 0.45 && dy < height * 0.25;
  }

  bool overlapsY(_StrokeInfo other) => minY <= other.maxY && maxY >= other.minY;

  bool overlaps(_StrokeInfo other) =>
      minX <= other.maxX && maxX >= other.minX && minY <= other.maxY && maxY >= other.minY;
}
