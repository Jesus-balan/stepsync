import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stepsync/features/steps/domain/enum/history_filter.dart';

import '../../domain/entities/step_entity.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/weekly_chart.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {

   @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {

      context.read<HomeBloc>().add(
        FilterChanged(
          HistoryFilter.today,
        ),
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'History',
          style: tt.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final filteredSteps = _filterSteps(
            state.weeklySteps,
            state.selectedFilter,
          )..sort((a, b) => a.date.compareTo(b.date));

          final totalSteps = filteredSteps.fold(0, (sum, e) => sum + e.steps);
          final bestDay = filteredSteps.isEmpty
              ? 0
              : filteredSteps
                    .map((e) => e.steps)
                    .reduce((a, b) => a > b ? a : b);
          final average = filteredSteps.isEmpty
              ? 0
              : (totalSteps / filteredSteps.length).round();

          final filterStepsCount = filteredSteps.isEmpty
              ? 0
              : filteredSteps.fold(0, (sum, e) => sum + e.steps);

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            children: [
              // Filter chips
              _FilterRow(state: state),

              const SizedBox(height: 24),

              // Chart
              WeeklyChart(steps: filteredSteps),

              const SizedBox(height: 20),

              // Section label
              Text(
                'SUMMARY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: cs.onSurface.withValues(alpha: 0.85),
                ),
              ),

              const SizedBox(height: 10),

              // Stat cards row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.directions_walk_rounded,
                      label: _filterTitle(state.selectedFilter),
                      value: _fmt(filterStepsCount),
                      unit: 'steps',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.emoji_events_rounded,
                      label: 'Best day',
                      value: _fmt(bestDay),
                      unit: 'steps',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.show_chart_rounded,
                      label: 'Daily avg',
                      value: _fmt(average),
                      unit: 'steps',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.flag_rounded,
                      label: 'Total',
                      value: _fmt(totalSteps),
                      unit: 'steps',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }

  String _filterTitle(HistoryFilter filter) {
    switch (filter) {
      case HistoryFilter.today:
        return 'Today';

      case HistoryFilter.yesterday:
        return 'Yesterday';

      case HistoryFilter.week:
        return 'This Week';

      case HistoryFilter.month:
        return 'This Month';
    }
  }

  List<StepEntity> _filterSteps(List<StepEntity> steps, HistoryFilter filter) {
    final now = DateTime.now();
    switch (filter) {
      case HistoryFilter.today:
        return steps
            .where(
              (e) =>
                  e.date.day == now.day &&
                  e.date.month == now.month &&
                  e.date.year == now.year,
            )
            .toList();
      case HistoryFilter.yesterday:
        final yesterday = now.subtract(const Duration(days: 1));
        return steps
            .where(
              (e) =>
                  e.date.day == yesterday.day &&
                  e.date.month == yesterday.month &&
                  e.date.year == yesterday.year,
            )
            .toList();
      case HistoryFilter.week:
        final startOfWeek = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: now.weekday - 1));

        return steps
            .where(
              (e) => e.date.isAfter(
                startOfWeek.subtract(const Duration(seconds: 1)),
              ),
            )
            .toList();
      case HistoryFilter.month:
        return steps
            .where((e) => e.date.month == now.month && e.date.year == now.year)
            .toList();
    }
  }
}

// ── Filter chips ──────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final HomeState state;
  const _FilterRow({required this.state});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: HistoryFilter.values.map((filter) {
          final selected = state.selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => context.read<HomeBloc>().add(FilterChanged(filter)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected ? cs.primary : cs.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _label(filter),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? cs.onPrimary
                        : cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _label(HistoryFilter f) {
    switch (f) {
      case HistoryFilter.today:
        return 'Today';
      case HistoryFilter.yesterday:
        return 'Yesterday';
      case HistoryFilter.week:
        return 'This week';
      case HistoryFilter.month:
        return 'This month';
    }
  }
}

// ── Stat card ─────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: cs.primary),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurface.withValues(alpha: 0.45),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
