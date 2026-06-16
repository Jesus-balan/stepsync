import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/step_entity.dart';

class WeeklyChart extends StatefulWidget {
  final List<StepEntity> steps;

  const WeeklyChart({
    super.key,
    required this.steps,
  });

  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  int? _touchedIndex;

  static const _dayLabels = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  static const int _goalSteps = 10000;

  String _getDayLabel(int index, List<StepEntity> steps) {
    if (index < 0 || index >= steps.length) return '';
    final weekday = steps[index].date.weekday;
    return _dayLabels[(weekday - 1).clamp(0, 6)];
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final cs = Theme.of(context).colorScheme;

    if (steps.isEmpty) return _EmptyState();

    final maxSteps =
        steps.map((e) => e.steps).reduce((a, b) => a > b ? a : b);
    final chartMax =
        (maxSteps < _goalSteps ? _goalSteps.toDouble() : maxSteps.toDouble()) +
            1500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        Text(
          'ACTIVITY CHART',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: cs.onSurface.withValues(alpha: 0.85),
          ),
        ),

        const SizedBox(height: 12),

        // Chart card
        Container(
          height: 240,
          padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: cs.onSurface.withValues(alpha: 0.06),
            ),
          ),
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: chartMax,

              // Interaction
              lineTouchData: LineTouchData(
                handleBuiltInTouches: true,
                touchCallback: (event, response) {
                  setState(() {
                    _touchedIndex =
                        response?.lineBarSpots?.firstOrNull?.spotIndex;
                  });
                },
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => cs.inverseSurface,
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  getTooltipItems: (spots) {
                    return spots.map((spot) {
                      final idx = spot.spotIndex;
                      final dayLabel = _getDayLabel(idx, steps);
                      final count = spot.y.toInt();
                      final hitGoal = count >= _goalSteps;
                      return LineTooltipItem(
                        '$dayLabel\n',
                        TextStyle(
                          color: cs.onInverseSurface.withValues(alpha: 0.6),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: '${_formatNumber(count)} steps',
                            style: TextStyle(
                              color: cs.onInverseSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (hitGoal)
                            const TextSpan(
                              text: '  🎯',
                              style: TextStyle(fontSize: 13),
                            ),
                        ],
                      );
                    }).toList();
                  },
                ),
              ),

              // Borders & grid
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 2500,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: cs.onSurface.withValues(alpha: 0.06),
                  strokeWidth: 1,
                  dashArray: [4, 6],
                ),
              ),

              // Goal line
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: _goalSteps.toDouble(),
                    strokeWidth: 1.5,
                    dashArray: [6, 5],
                    color: cs.tertiary,
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      padding:
                          const EdgeInsets.only(right: 4, bottom: 4),
                      style: TextStyle(
                        color: cs.tertiary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                      labelResolver: (_) => '10K GOAL',
                    ),
                  ),
                ],
              ),

              // Axis titles
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 2500,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox();
                      return Text(
                        _formatAxisLabel(value.toInt()),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface.withValues(alpha: 0.35),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= steps.length) {
                        return const SizedBox();
                      }
                      final isTouched = index == _touchedIndex;
                      final label = _getDayLabel(index, steps);
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: isTouched ? 12 : 11,
                            fontWeight: isTouched
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isTouched
                                ? cs.primary
                                : cs.onSurface.withValues(alpha: 0.35),
                          ),
                          child: Text(label),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Line data
              lineBarsData: [
                LineChartBarData(
                  isCurved: true,
                  curveSmoothness: 0.35,
                  barWidth: 2.5,
                  color: cs.primary,
                  spots: List.generate(
                    steps.length,
                    (i) => FlSpot(
                      i.toDouble(),
                      steps[i].steps.toDouble(),
                    ),
                  ),
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, bar, index) {
                      final isTouched = index == _touchedIndex;
                      final hitGoal = spot.y >= _goalSteps;
                      return FlDotCirclePainter(
                        radius: isTouched ? 6 : 3.5,
                        color: hitGoal ? cs.tertiary : cs.primary,
                        strokeWidth: isTouched ? 2.5 : 1.5,
                        strokeColor: cs.surface,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        cs.primary.withValues(alpha: 0.14),
                        cs.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}k';
    }
    return n.toString();
  }

  String _formatAxisLabel(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}k';
    return n.toString();
  }
}

// ── Empty state ───────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      height: 240,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.06)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_rounded,
            size: 40,
            color: cs.onSurface.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 12),
          Text(
            'No activity yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Start walking to see your progress',
            style: TextStyle(
              fontSize: 13,
              color: cs.onSurface.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}