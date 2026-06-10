import 'package:flutter/material.dart';
import '../services/sentiment_service.dart';
import '../theme/app_theme.dart';

class HistoryStatsCard extends StatelessWidget {
  final List<SentimentResult> history;

  const HistoryStatsCard({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    int total = history.length;
    int pos = history.where((e) => e.sentiment == 'POS').length;
    int neg = history.where((e) => e.sentiment == 'NEG').length;
    int neu = history.where((e) => e.sentiment == 'NEU').length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.04),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'THỐNG KÊ LỊCH SỬ',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white50,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Tổng', total.toString(), Colors.white70),
              _buildStatItem('Tích cực', pos.toString(), AppTheme.positive),
              _buildStatItem('Tiêu cực', neg.toString(), AppTheme.negative),
              _buildStatItem('Trung tính', neu.toString(), AppTheme.neutral),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white50,
          ),
        ),
      ],
    );
  }
}
