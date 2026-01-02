import 'package:flutter/material.dart';
import '../models/investment_principle.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';

class PrinciplesScreen extends StatefulWidget {
  const PrinciplesScreen({super.key});

  @override
  State<PrinciplesScreen> createState() => _PrinciplesScreenState();
}

class _PrinciplesScreenState extends State<PrinciplesScreen> {
  List<InvestmentPrinciple> _principles = [];
  bool _isLoading = true;
  String _selectedCategory = 'all';

  final Map<String, String> _categories = {
    'all': '전체',
    'philosophy': '투자 철학',
    'buy': '매수 원칙',
    'sell': '매도 원칙',
    'risk': '리스크 관리',
  };

  final Map<String, IconData> _categoryIcons = {
    'philosophy': Icons.lightbulb_outline,
    'buy': Icons.add_shopping_cart,
    'sell': Icons.remove_shopping_cart,
    'risk': Icons.shield_outlined,
  };

  @override
  void initState() {
    super.initState();
    _loadPrinciples();
  }

  Future<void> _loadPrinciples() async {
    setState(() => _isLoading = true);
    try {
      final principles = await DatabaseService.getAllPrinciples();
      setState(() {
        _principles = principles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<InvestmentPrinciple> get _filteredPrinciples {
    if (_selectedCategory == 'all') {
      return _principles;
    }
    return _principles.where((p) => p.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('투자 원칙'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddPrincipleDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryTabs(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildPrinciplesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: _categories.entries.map((entry) {
          final isSelected = _selectedCategory == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedCategory = entry.key);
                }
              },
              selectedColor: AppTheme.gold,
              backgroundColor: AppTheme.navyBlue,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.deepNavy : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPrinciplesList() {
    final filtered = _filteredPrinciples;

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rule_outlined,
              size: 64,
              color: Colors.white.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              '등록된 원칙이 없습니다',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '+ 버튼을 눌러 원칙을 추가하세요',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final principle = filtered[index];
        return _buildPrincipleCard(principle);
      },
    );
  }

  Widget _buildPrincipleCard(InvestmentPrinciple principle) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showPrincipleDetailDialog(principle),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _categoryIcons[principle.category] ?? Icons.check_circle_outline,
                      color: AppTheme.gold,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          principle.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _categories[principle.category] ?? '',
                          style: TextStyle(
                            color: AppTheme.gold.withValues(alpha: 0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white60),
                    onPressed: () => _showPrincipleOptions(principle),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                principle.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddPrincipleDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedCategory = 'philosophy';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.navyBlue,
          title: const Text('원칙 추가'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('카테고리', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  dropdownColor: AppTheme.navyBlue,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.deepNavy,
                  ),
                  items: _categories.entries
                      .where((e) => e.key != 'all')
                      .map((e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value, style: const TextStyle(color: Colors.white)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: '원칙 제목',
                    hintText: '예: PER 20 이하 종목만 매수',
                  ),
                  maxLength: 50,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: '상세 설명',
                    hintText: '원칙에 대한 구체적인 설명을 입력하세요',
                  ),
                  maxLines: 4,
                  maxLength: 500,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소', style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('제목을 입력하세요')),
                  );
                  return;
                }

                final principle = InvestmentPrinciple(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  category: selectedCategory,
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );

                await DatabaseService.savePrinciple(principle);
                if (context.mounted) {
                  Navigator.pop(context);
                  _loadPrinciples();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('원칙이 추가되었습니다')),
                  );
                }
              },
              child: const Text('추가'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrincipleDetailDialog(InvestmentPrinciple principle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.navyBlue,
        title: Row(
          children: [
            Icon(
              _categoryIcons[principle.category] ?? Icons.check_circle_outline,
              color: AppTheme.gold,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(principle.title)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _categories[principle.category] ?? '',
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                principle.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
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

  void _showPrincipleOptions(InvestmentPrinciple principle) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.navyBlue,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppTheme.gold),
              title: const Text('수정', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showEditPrincipleDialog(principle);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppTheme.coralRed),
              title: const Text('삭제', style: TextStyle(color: AppTheme.coralRed)),
              onTap: () {
                Navigator.pop(context);
                _deletePrinciple(principle);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPrincipleDialog(InvestmentPrinciple principle) {
    final titleController = TextEditingController(text: principle.title);
    final descriptionController = TextEditingController(text: principle.description);
    String selectedCategory = principle.category;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.navyBlue,
          title: const Text('원칙 수정'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('카테고리', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  dropdownColor: AppTheme.navyBlue,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.deepNavy,
                  ),
                  items: _categories.entries
                      .where((e) => e.key != 'all')
                      .map((e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value, style: const TextStyle(color: Colors.white)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: '원칙 제목'),
                  maxLength: 50,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: '상세 설명'),
                  maxLines: 4,
                  maxLength: 500,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소', style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('제목을 입력하세요')),
                  );
                  return;
                }

                final updated = principle.copyWith(
                  category: selectedCategory,
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  updatedAt: DateTime.now(),
                );

                await DatabaseService.savePrinciple(updated);
                if (context.mounted) {
                  Navigator.pop(context);
                  _loadPrinciples();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('원칙이 수정되었습니다')),
                  );
                }
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deletePrinciple(InvestmentPrinciple principle) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.navyBlue,
        title: const Text('원칙 삭제'),
        content: Text('${principle.title}\n\n이 원칙을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coralRed),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseService.deletePrinciple(principle.id);
      _loadPrinciples();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('원칙이 삭제되었습니다')),
        );
      }
    }
  }
}
