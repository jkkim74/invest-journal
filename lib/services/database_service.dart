import 'package:hive_flutter/hive_flutter.dart';
import '../models/investment_principle.dart';
import '../models/trade.dart';
import '../models/holding.dart';
import '../models/user_stats.dart';

class DatabaseService {
  static const String _principlesBox = 'principles';
  static const String _tradesBox = 'trades';
  static const String _holdingsBox = 'holdings';
  static const String _statsBox = 'stats';

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_principlesBox);
    await Hive.openBox(_tradesBox);
    await Hive.openBox(_holdingsBox);
    await Hive.openBox(_statsBox);
    
    // Initialize user stats if not exists
    final statsBox = Hive.box(_statsBox);
    if (statsBox.get('userStats') == null) {
      await statsBox.put('userStats', UserStats.initial().toMap());
    }
  }

  // Investment Principles
  static Future<void> savePrinciple(InvestmentPrinciple principle) async {
    final box = Hive.box(_principlesBox);
    await box.put(principle.id, principle.toMap());
  }

  static Future<List<InvestmentPrinciple>> getAllPrinciples() async {
    final box = Hive.box(_principlesBox);
    return box.values
        .map((e) => InvestmentPrinciple.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<List<InvestmentPrinciple>> getPrinciplesByCategory(String category) async {
    final all = await getAllPrinciples();
    return all.where((p) => p.category == category).toList();
  }

  static Future<void> deletePrinciple(String id) async {
    final box = Hive.box(_principlesBox);
    await box.delete(id);
  }

  // Trades
  static Future<void> saveTrade(Trade trade) async {
    final box = Hive.box(_tradesBox);
    await box.put(trade.id, trade.toMap());
    
    // Update user stats
    await _updateStatsAfterTrade(trade);
    
    // Update holdings if buy trade
    if (trade.type == 'buy') {
      await _updateHoldingAfterBuy(trade);
    } else if (trade.type == 'sell') {
      await _updateHoldingAfterSell(trade);
    }
  }

  static Future<List<Trade>> getAllTrades() async {
    final box = Hive.box(_tradesBox);
    final trades = box.values
        .map((e) => Trade.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    trades.sort((a, b) => b.date.compareTo(a.date));
    return trades;
  }

  static Future<void> deleteTrade(String id) async {
    final box = Hive.box(_tradesBox);
    await box.delete(id);
  }

  // Holdings
  static Future<void> saveHolding(Holding holding) async {
    final box = Hive.box(_holdingsBox);
    await box.put(holding.id, holding.toMap());
  }

  static Future<List<Holding>> getAllHoldings() async {
    final box = Hive.box(_holdingsBox);
    return box.values
        .map((e) => Holding.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<Holding?> getHoldingByStockCode(String stockCode) async {
    final holdings = await getAllHoldings();
    try {
      return holdings.firstWhere((h) => h.stockCode == stockCode);
    } catch (e) {
      return null;
    }
  }

  static Future<void> deleteHolding(String id) async {
    final box = Hive.box(_holdingsBox);
    await box.delete(id);
  }

  // User Stats
  static Future<UserStats> getUserStats() async {
    final box = Hive.box(_statsBox);
    final data = box.get('userStats');
    if (data == null) {
      return UserStats.initial();
    }
    return UserStats.fromMap(Map<String, dynamic>.from(data));
  }

  static Future<void> saveUserStats(UserStats stats) async {
    final box = Hive.box(_statsBox);
    await box.put('userStats', stats.toMap());
  }

  // Private helper methods
  static Future<void> _updateStatsAfterTrade(Trade trade) async {
    final stats = await getUserStats();
    
    int newStreak = stats.currentStreak;
    if (trade.principleFollowed) {
      newStreak = stats.currentStreak + 1;
    } else {
      newStreak = 0;
    }
    
    final totalTrades = stats.totalTrades + 1;
    final principleFollowed = trade.principleFollowed 
        ? stats.principleFollowedCount + 1 
        : stats.principleFollowedCount;
    final principleViolated = !trade.principleFollowed 
        ? stats.principleViolatedCount + 1 
        : stats.principleViolatedCount;
    
    final adherenceRate = totalTrades > 0 
        ? (principleFollowed / totalTrades) * 100 
        : 0.0;
    
    final newLevel = _calculateLevel(principleFollowed);
    
    final updatedStats = stats.copyWith(
      currentStreak: newStreak,
      longestStreak: newStreak > stats.longestStreak ? newStreak : stats.longestStreak,
      level: newLevel,
      levelTitle: stats.getLevelTitle(),
      totalTrades: totalTrades,
      principleFollowedCount: principleFollowed,
      principleViolatedCount: principleViolated,
      principleAdherenceRate: adherenceRate,
      lastTradeDate: trade.date,
    );
    
    await saveUserStats(updatedStats);
  }

  static int _calculateLevel(int principleFollowedCount) {
    if (principleFollowedCount >= 100) return 10;
    if (principleFollowedCount >= 75) return 9;
    if (principleFollowedCount >= 50) return 8;
    if (principleFollowedCount >= 40) return 7;
    if (principleFollowedCount >= 30) return 6;
    if (principleFollowedCount >= 20) return 5;
    if (principleFollowedCount >= 15) return 4;
    if (principleFollowedCount >= 10) return 3;
    if (principleFollowedCount >= 5) return 2;
    return 1;
  }

  static Future<void> _updateHoldingAfterBuy(Trade trade) async {
    final existing = await getHoldingByStockCode(trade.stockCode);
    
    if (existing != null) {
      // Update existing holding
      final newQuantity = existing.quantity + trade.quantity;
      final newAvgPrice = ((existing.avgPrice * existing.quantity) + 
          (trade.price * trade.quantity)) / newQuantity;
      
      final updated = existing.copyWith(
        quantity: newQuantity,
        avgPrice: newAvgPrice,
        currentPrice: trade.price,
        unrealizedProfit: (trade.price - newAvgPrice) * newQuantity,
        lastUpdated: DateTime.now(),
      );
      
      await saveHolding(updated);
    } else {
      // Create new holding
      final newHolding = Holding(
        id: trade.stockCode,
        stockCode: trade.stockCode,
        stockName: trade.stockName,
        avgPrice: trade.price,
        quantity: trade.quantity,
        currentPrice: trade.price,
        unrealizedProfit: 0,
        buyDate: trade.date,
        lastUpdated: DateTime.now(),
      );
      
      await saveHolding(newHolding);
    }
  }

  static Future<void> _updateHoldingAfterSell(Trade trade) async {
    final existing = await getHoldingByStockCode(trade.stockCode);
    
    if (existing != null) {
      final newQuantity = existing.quantity - trade.quantity;
      
      if (newQuantity <= 0) {
        // Delete holding if all sold
        await deleteHolding(existing.id);
      } else {
        // Update holding
        final updated = existing.copyWith(
          quantity: newQuantity,
          currentPrice: trade.price,
          unrealizedProfit: (trade.price - existing.avgPrice) * newQuantity,
          lastUpdated: DateTime.now(),
        );
        
        await saveHolding(updated);
      }
      
      // Update total profit/loss in stats
      final stats = await getUserStats();
      final profitLoss = (trade.price - existing.avgPrice) * trade.quantity;
      final updatedStats = stats.copyWith(
        totalProfitLoss: stats.totalProfitLoss + profitLoss,
      );
      await saveUserStats(updatedStats);
    }
  }

  // Clear all data (for testing)
  static Future<void> clearAllData() async {
    await Hive.box(_principlesBox).clear();
    await Hive.box(_tradesBox).clear();
    await Hive.box(_holdingsBox).clear();
    await Hive.box(_statsBox).clear();
    await Hive.box(_statsBox).put('userStats', UserStats.initial().toMap());
  }
}
