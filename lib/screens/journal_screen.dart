import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trade.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  List<Trade> _trades = [];
  bool _isLoading = true;
  final NumberFormat _currencyFormat = NumberFormat('#,##0', 'ko_KR');
  final DateFormat _dateFormat = DateFormat('yyyy.MM.dd HH:mm');

  final Map<String, String> _emotionLabels = {
    'calm': '😊 냉정함',
    'excited': '😄 흥분됨',
    'worried': '😰 불안함',
    'greedy': '🤑 탐욕스러움',
  };

  @override
  void initState() {
    super.initState();
    _loadTrades();
  }

  Future<void> _loadTrades() async {
    setState(() => _isLoading = true);
    try {
      final trades = await DatabaseService.getAllTrades();
      setState(() {
        _trades = trades;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('투자 일지')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTradeDialog(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildTradesList(),
    );
  }

  Widget _buildTradesList() {
    if (_trades.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 64, color: Colors.white.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('거래 기록이 없습니다', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.5))),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _trades.length,
      itemBuilder: (context, index) => _buildTradeCard(_trades[index]),
    );
  }

  Widget _buildTradeCard(Trade trade) {
    final isBuy = trade.type == 'buy';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showTradeDetailDialog(trade),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isBuy ? AppTheme.mintGreen.withValues(alpha: 0.2) : AppTheme.coralRed.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isBuy ? '매수' : '매도',
                      style: TextStyle(
                        color: isBuy ? AppTheme.mintGreen : AppTheme.coralRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (trade.principleFollowed)
                    const Icon(Icons.check_circle, color: AppTheme.gold, size: 20)
                  else
                    Icon(Icons.warning, color: AppTheme.coralRed.withValues(alpha: 0.8), size: 20),
                  const SizedBox(width: 4),
                  Text(
                    trade.principleFollowed ? '원칙 준수' : '원칙 위반',
                    style: TextStyle(
                      color: trade.principleFollowed ? AppTheme.gold : AppTheme.coralRed,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(trade.stockName, style: Theme.of(context).textTheme.titleLarge),
              Text(trade.stockCode, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white60)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_currencyFormat.format(trade.price)}원 × ${trade.quantity}주', style: const TextStyle(fontSize: 14)),
                      Text('총액: ${_currencyFormat.format(trade.totalAmount)}원', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Text(_emotionLabels[trade.emotionState] ?? '', style: const TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 8),
              Text(_dateFormat.format(trade.date), style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddTradeDialog() {
    showDialog(
      context: context,
      builder: (context) => _TradeFormDialog(onSave: _loadTrades),
    );
  }

  void _showTradeDetailDialog(Trade trade) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.navyBlue,
        title: Text(trade.stockName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('종목코드', trade.stockCode),
              _buildDetailRow('거래 유형', trade.type == 'buy' ? '매수' : '매도'),
              _buildDetailRow('가격', '${_currencyFormat.format(trade.price)}원'),
              _buildDetailRow('수량', '${trade.quantity}주'),
              _buildDetailRow('총액', '${_currencyFormat.format(trade.totalAmount)}원'),
              _buildDetailRow('감정 상태', _emotionLabels[trade.emotionState] ?? ''),
              _buildDetailRow('원칙 준수', trade.principleFollowed ? '✓ 준수' : '✗ 위반'),
              _buildDetailRow('날짜', _dateFormat.format(trade.date)),
              const SizedBox(height: 12),
              const Text('매매 이유:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(trade.reason),
              if (trade.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('메모:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(trade.notes),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6)))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _TradeFormDialog extends StatefulWidget {
  final VoidCallback onSave;

  const _TradeFormDialog({required this.onSave});

  @override
  State<_TradeFormDialog> createState() => _TradeFormDialogState();
}

class _TradeFormDialogState extends State<_TradeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _stockCodeController = TextEditingController();
  final _stockNameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();

  String _tradeType = 'buy';
  String _emotionState = 'calm';
  bool _principleFollowed = true;

  @override
  void dispose() {
    _stockCodeController.dispose();
    _stockNameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.navyBlue,
      title: const Text('거래 기록 추가'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _tradeType,
                decoration: const InputDecoration(labelText: '거래 유형'),
                dropdownColor: AppTheme.navyBlue,
                items: const [
                  DropdownMenuItem(value: 'buy', child: Text('매수', style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(value: 'sell', child: Text('매도', style: TextStyle(color: Colors.white))),
                ],
                onChanged: (v) => setState(() => _tradeType = v!),
              ),
              TextFormField(
                controller: _stockCodeController,
                decoration: const InputDecoration(labelText: '종목코드'),
                validator: (v) => v!.isEmpty ? '입력하세요' : null,
              ),
              TextFormField(
                controller: _stockNameController,
                decoration: const InputDecoration(labelText: '종목명'),
                validator: (v) => v!.isEmpty ? '입력하세요' : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: '가격'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? '입력하세요' : null,
              ),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: '수량'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? '입력하세요' : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: _emotionState,
                decoration: const InputDecoration(labelText: '감정 상태'),
                dropdownColor: AppTheme.navyBlue,
                items: const [
                  DropdownMenuItem(value: 'calm', child: Text('😊 냉정함', style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(value: 'excited', child: Text('😄 흥분됨', style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(value: 'worried', child: Text('😰 불안함', style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(value: 'greedy', child: Text('🤑 탐욕스러움', style: TextStyle(color: Colors.white))),
                ],
                onChanged: (v) => setState(() => _emotionState = v!),
              ),
              SwitchListTile(
                title: const Text('원칙 준수', style: TextStyle(color: Colors.white)),
                value: _principleFollowed,
                activeTrackColor: AppTheme.gold.withValues(alpha: 0.5),
                onChanged: (v) => setState(() => _principleFollowed = v),
              ),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(labelText: '매매 이유'),
                maxLines: 2,
                validator: (v) => v!.isEmpty ? '입력하세요' : null,
              ),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: '메모 (선택)'),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소', style: TextStyle(color: Colors.white60)),
        ),
        ElevatedButton(
          onPressed: _saveTrade,
          child: const Text('저장'),
        ),
      ],
    );
  }

  Future<void> _saveTrade() async {
    if (!_formKey.currentState!.validate()) return;

    final price = double.tryParse(_priceController.text) ?? 0;
    final quantity = int.tryParse(_quantityController.text) ?? 0;

    final trade = Trade(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _tradeType,
      stockCode: _stockCodeController.text.trim(),
      stockName: _stockNameController.text.trim(),
      price: price,
      quantity: quantity,
      totalAmount: price * quantity,
      date: DateTime.now(),
      reason: _reasonController.text.trim(),
      emotionState: _emotionState,
      principleFollowed: _principleFollowed,
      notes: _notesController.text.trim(),
      createdAt: DateTime.now(),
    );

    await DatabaseService.saveTrade(trade);
    if (mounted) {
      Navigator.pop(context);
      widget.onSave();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('거래가 기록되었습니다')),
      );
    }
  }
}
