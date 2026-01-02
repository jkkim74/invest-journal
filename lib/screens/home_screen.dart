import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_stats.dart';
import '../models/holding.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserStats? _stats;
  List<Holding> _holdings = [];
  bool _isLoading = true;
  final NumberFormat _currencyFormat = NumberFormat('#,##0', 'ko_KR');
  final NumberFormat _percentFormat = NumberFormat('#0.00');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await DatabaseService.getUserStats();
      final holdings = await DatabaseService.getAllHoldings();
      setState(() {
        _stats = stats;
        _holdings = holdings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  double _calculateTotalValue() {
    return _holdings.fold(0.0, (sum, h) => sum + h.totalValue);
  }

  double _calculateTotalProfit() {
    return _holdings.fold(0.0, (sum, h) => sum + h.unrealizedProfit);
  }

  double _calculateTotalProfitPercentage() {
    final totalCost = _holdings.fold(0.0, (sum, h) => sum + h.totalCost);
    if (totalCost == 0) return 0.0;
    return (_calculateTotalProfit() / totalCost) * 100;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invest Journal')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invest Journal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStreakCard(),
              const SizedBox(height: 16),
              _buildPortfolioSummary(),
              const SizedBox(height: 16),
              _buildHoldingsSection(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    if (_stats == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.gamificationGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.purpleGradientStart.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department, color: Colors.orange, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        '연속 원칙 준수',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_stats!.currentStreak}일',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppTheme.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: List.generate(
                      _stats!.level > 5 ? 5 : _stats!.level,
                      (index) => const Icon(Icons.star, color: AppTheme.gold, size: 20),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lv.${_stats!.level} ${_stats!.levelTitle}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('총 거래', '${_stats!.totalTrades}건'),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildStatItem('원칙 준수율', '${_percentFormat.format(_stats!.principleAdherenceRate)}%'),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildStatItem('최고 기록', '${_stats!.longestStreak}일'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPortfolioSummary() {
    final totalValue = _calculateTotalValue();
    final totalProfit = _calculateTotalProfit();
    final totalProfitPercentage = _calculateTotalProfitPercentage();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '포트폴리오 요약',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '총 평가액',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_currencyFormat.format(totalValue)}원',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppTheme.getProfitLossIcon(totalProfit),
                          color: AppTheme.getProfitLossColor(totalProfit),
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${totalProfit >= 0 ? '+' : ''}${_currencyFormat.format(totalProfit)}원',
                          style: TextStyle(
                            color: AppTheme.getProfitLossColor(totalProfit),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${totalProfitPercentage >= 0 ? '+' : ''}${_percentFormat.format(totalProfitPercentage)}%',
                      style: TextStyle(
                        color: AppTheme.getProfitLossColor(totalProfit),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHoldingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '보유 종목',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '${_holdings.length}개',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.gold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_holdings.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 64,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '보유 중인 종목이 없습니다',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _holdings.length,
            itemBuilder: (context, index) {
              final holding = _holdings[index];
              return _buildHoldingCard(holding);
            },
          ),
      ],
    );
  }

  Widget _buildHoldingCard(Holding holding) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        holding.stockName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        holding.stockCode,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppTheme.getProfitLossIcon(holding.unrealizedProfit),
                          size: 16,
                          color: AppTheme.getProfitLossColor(holding.unrealizedProfit),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${holding.unrealizedProfit >= 0 ? '+' : ''}${_currencyFormat.format(holding.unrealizedProfit)}원',
                          style: TextStyle(
                            color: AppTheme.getProfitLossColor(holding.unrealizedProfit),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${holding.profitPercentage >= 0 ? '+' : ''}${_percentFormat.format(holding.profitPercentage)}%',
                      style: TextStyle(
                        color: AppTheme.getProfitLossColor(holding.unrealizedProfit),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Colors.white24),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildHoldingDetailItem('보유수량', '${holding.quantity}주'),
                _buildHoldingDetailItem('평균단가', '${_currencyFormat.format(holding.avgPrice)}원'),
                _buildHoldingDetailItem('현재가', '${_currencyFormat.format(holding.currentPrice)}원'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHoldingDetailItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
