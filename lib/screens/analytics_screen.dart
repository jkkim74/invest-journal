import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/trade.dart';
import '../models/user_stats.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  UserStats? _stats;
  List<Trade> _trades = [];
  bool _isLoading = true;
  final NumberFormat _percentFormat = NumberFormat('#0.0');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await DatabaseService.getUserStats();
      final trades = await DatabaseService.getAllTrades();
      setState(() {
        _stats = stats;
        _trades = trades;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _stats == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('분석')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('분석')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPrincipleAdherenceCard(),
            const SizedBox(height: 16),
            _buildEmotionAnalysisCard(),
            const SizedBox(height: 16),
            _buildTradeStatsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildPrincipleAdherenceCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('원칙 준수율', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            Center(
              child: SizedBox(
                height: 200,
                width: 200,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: 50,
                    sections: [
                      PieChartSectionData(
                        value: _stats!.principleFollowedCount.toDouble(),
                        color: AppTheme.mintGreen,
                        title: '${_stats!.principleFollowedCount}',
                        titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        radius: 50,
                      ),
                      PieChartSectionData(
                        value: _stats!.principleViolatedCount.toDouble(),
                        color: AppTheme.coralRed,
                        title: '${_stats!.principleViolatedCount}',
                        titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        radius: 50,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem('원칙 준수', AppTheme.mintGreen, _stats!.principleFollowedCount),
                _buildLegendItem('원칙 위반', AppTheme.coralRed, _stats!.principleViolatedCount),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '전체 준수율: ${_percentFormat.format(_stats!.principleAdherenceRate)}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.gold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, int count) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text('$label ($count건)', style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  Widget _buildEmotionAnalysisCard() {
    final emotionCounts = <String, int>{};
    for (var trade in _trades) {
      emotionCounts[trade.emotionState] = (emotionCounts[trade.emotionState] ?? 0) + 1;
    }

    final emotionLabels = {
      'calm': '😊 냉정함',
      'excited': '😄 흥분',
      'worried': '😰 불안',
      'greedy': '🤑 탐욕',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('감정 상태 분석', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (emotionCounts.isEmpty)
              const Center(child: Text('거래 기록이 없습니다', style: TextStyle(color: Colors.white60)))
            else
              ...emotionCounts.entries.map((e) {
                final percentage = (_stats!.totalTrades > 0) ? (e.value / _stats!.totalTrades) * 100 : 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(emotionLabels[e.key] ?? e.key),
                          Text('${e.value}건 (${_percentFormat.format(percentage)}%)'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: AppTheme.darkGray,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          e.key == 'calm' ? AppTheme.mintGreen :
                          e.key == 'greedy' ? AppTheme.coralRed :
                          AppTheme.gold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildTradeStatsCard() {
    final buyCount = _trades.where((t) => t.type == 'buy').length;
    final sellCount = _trades.where((t) => t.type == 'sell').length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('거래 통계', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildStatRow('총 거래 수', '${_stats!.totalTrades}건'),
            _buildStatRow('매수', '$buyCount건'),
            _buildStatRow('매도', '$sellCount건'),
            _buildStatRow('현재 레벨', 'Lv.${_stats!.level} ${_stats!.levelTitle}'),
            _buildStatRow('최고 연속 기록', '${_stats!.longestStreak}일'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
