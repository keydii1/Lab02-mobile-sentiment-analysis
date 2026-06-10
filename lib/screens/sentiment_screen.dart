import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/sentiment_service.dart';
import '../theme/app_theme.dart';

class SentimentScreen extends StatefulWidget {
  const SentimentScreen({super.key});

  @override
  State<SentimentScreen> createState() => _SentimentScreenState();
}

class _SentimentScreenState extends State<SentimentScreen> {
  final TextEditingController _textController = TextEditingController();
  final SentimentService _service = SentimentService();
  final List<SentimentResult> _history = [];

  SentimentResult? _result;
  bool _isLoading = false;
  String? _errorMessage;

  // Lấy gradient nền theo sentiment (tối ưu tính thẩm mỹ)
  Gradient _getBackgroundGradient() {
    if (_result == null) return AppTheme.mainGradient;
    switch (_result!.sentiment) {
      case 'POS':
        return const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'NEG':
        return const LinearGradient(
          colors: [Color(0xFF450A0A), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'NEU':
        return const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return AppTheme.mainGradient;
    }
  }

  // Lấy emoji theo sentiment (giống hình mẫu)
  String _getEmoji() {
    if (_result == null) return '🤔';
    switch (_result!.sentiment) {
      case 'POS':
        return '😃'; // Vui vẻ
      case 'NEG':
        return '☹️'; // Buồn
      case 'NEU':
        return '😐'; // Trung tính
      default:
        return '🤔';
    }
  }

  // Lấy label tiếng Việt
  String _getSentimentLabel() {
    if (_result == null) return '';
    switch (_result!.sentiment) {
      case 'POS':
        return 'Tích cực (Positive)';
      case 'NEG':
        return 'Tiêu cực (Negative)';
      case 'NEU':
        return 'Trung tính (Neutral)';
      default:
        return '';
    }
  }

  // Lấy màu sắc chủ đạo theo sentiment
  Color _getSentimentColor() {
    if (_result == null) return Colors.white;
    switch (_result!.sentiment) {
      case 'POS':
        return AppTheme.positive;
      case 'NEG':
        return AppTheme.negative;
      case 'NEU':
        return AppTheme.neutral;
      default:
        return Colors.white;
    }
  }

  Future<void> _analyzeSentiment() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _errorMessage = 'Vui lòng nhập văn bản cần phân tích';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      final result = await _service.analyzeSentiment(text);
      setState(() {
        _result = result;
        _history.insert(0, result);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.analytics_rounded, color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'PhoBERT Sentiment',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white70),
            onPressed: () {
              _showApiSettingsDialog();
            },
          ),
        ],
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(
          gradient: _getBackgroundGradient(),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    children: [
                      // ===== Ô nhập văn bản =====
                      TextField(
                        controller: _textController,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Nhập văn bản tiếng Việt...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                          filled: true,
                          fillColor: Colors.black.withOpacity(0.25),
                          prefixIcon: const Icon(Icons.chat_bubble_outline, color: AppTheme.primary, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          counterStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
                          suffixIcon: _textController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: Colors.white60, size: 18),
                                  onPressed: () {
                                    _textController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                        ),
                        maxLength: 500,
                        maxLines: 3,
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 8),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Gợi ý mẫu thử:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white50,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildSampleChip('Tích cực 😊', 'Món ăn ở đây ngon xuất sắc, phục vụ chu đáo!'),
                            _buildSampleChip('Tiêu cực 😡', 'Sản phẩm lỗi nhiều, shop thái độ rất tệ.'),
                            _buildSampleChip('Trung tính 😐', 'Hàng giao tạm được, chất lượng bình thường.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ===== Nút Submit =====
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _analyzeSentiment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            shadowColor: AppTheme.primary.withOpacity(0.4),
                          ),
                          child: _isLoading
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Đang phân tích...',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.analytics_outlined, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Phân Tích Cảm Xúc',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // ===== Hướng dẫn sử dụng khi chưa có kết quả =====
                if (_result == null) ...[
                  _buildTutorialCard(),
                ],

                // ===== Hiển thị Emoji =====
                if (_result != null)
                  TweenAnimationBuilder<double>(
                    key: ValueKey(_result!.sentiment),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.elasticOut,
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: child,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                        border: Border.all(
                          color: _getSentimentColor().withOpacity(0.3),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _getSentimentColor().withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Text(
                        _getEmoji(),
                        style: const TextStyle(fontSize: 64),
                      ),
                    ),
                  ),

                // ===== Hiển thị Label =====
                if (_result != null) ...[
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        decoration: BoxDecoration(
                          color: _getSentimentColor().withOpacity(0.12),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: _getSentimentColor().withOpacity(0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _getSentimentColor().withOpacity(0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          _getSentimentLabel().toUpperCase(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getSentimentColor(),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.copy_all_rounded, color: Colors.white70),
                        tooltip: 'Sao chép kết quả',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                              text: 'Văn bản: ${_result!.text}\nCảm xúc: ${_getSentimentLabel()}\nĐộ tin cậy: ${(_result!.confidence * 100).toStringAsFixed(1)}%',
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Đã sao chép kết quả phân tích!'),
                              backgroundColor: AppTheme.cardBg,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.08),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            value: _result!.confidence,
                            strokeWidth: 2.5,
                            backgroundColor: Colors.white10,
                            valueColor: AlwaysStoppedAnimation<Color>(_getSentimentColor()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Độ tin cậy: ${(_result!.confidence * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white90,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFeedbackRow(),
                ],

                // ===== Chi tiết xác suất =====
                if (_result != null) ...[
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.05),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'XÁC SUẤT CHI TIẾT',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white50,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildProbabilityBar(
                            'Tích cực (POS)',
                            _result!.probabilities['POS']!,
                            AppTheme.positive),
                        _buildProbabilityBar(
                            'Tiêu cực (NEG)',
                            _result!.probabilities['NEG']!,
                            AppTheme.negative),
                        _buildProbabilityBar(
                            'Trung tính (NEU)',
                            _result!.probabilities['NEU']!,
                            AppTheme.neutral),
                      ],
                    ),
                  ),
                ],

                // ===== Văn bản đã tách từ =====
                if (_result != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.05),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PHÂN TÍCH TÁCH TỪ (SEGMENTATION)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white50,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _result!.segmentedText
                              .split(' ')
                              .map((token) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.06),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.1),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      token.replaceAll('_', ' '),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],

                // ===== Hiển thị Lỗi =====
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.negative.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.negative.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: AppTheme.negative, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: Colors.white90,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _analyzeSentiment,
                              icon: const Icon(Icons.replay_rounded, size: 16, color: Colors.white),
                              label: const Text(
                                'Thử lại',
                                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: AppTheme.negative.withOpacity(0.2),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ===== Lịch sử phân tích =====
                if (_history.isNotEmpty) ...[
                  const SizedBox(height: 30),
                  _buildHistoryStatsCard(),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'LỊCH SỬ PHÂN TÍCH',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white50,
                            letterSpacing: 1.1,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _showClearHistoryDialog,
                          icon: const Icon(Icons.delete_sweep_rounded, size: 16, color: Colors.white50),
                          label: const Text(
                            'Xóa sạch',
                            style: TextStyle(color: Colors.white50, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _history.length,
                    itemBuilder: (context, index) {
                      final item = _history[index];
                      Color badgeColor;
                      String emoji;
                      switch (item.sentiment) {
                        case 'POS':
                          badgeColor = AppTheme.positive;
                          emoji = '😃';
                          break;
                        case 'NEG':
                          badgeColor = AppTheme.negative;
                          emoji = '☹️';
                          break;
                        default:
                          badgeColor = AppTheme.neutral;
                          emoji = '😐';
                      }

                      return Dismissible(
                        key: ValueKey(item.hashCode),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.red.shade900.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete_forever_rounded, color: Colors.white),
                        ),
                        onDismissed: (direction) {
                          setState(() {
                            _history.removeAt(index);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Đã xóa khỏi lịch sử'),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 1),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                        child: Card(
                          color: AppTheme.cardBg.withOpacity(0.4),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.05),
                              width: 1,
                            ),
                          ),
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            onTap: () {
                              setState(() {
                                _result = item;
                                _textController.text = item.text;
                              });
                            },
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: badgeColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(emoji, style: const TextStyle(fontSize: 18)),
                            ),
                            title: Text(
                              item.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white90, fontSize: 14),
                            ),
                            subtitle: Text(
                              'Độ tin cậy: ${(item.confidence * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(color: Colors.white50, fontSize: 12),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: badgeColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: badgeColor.withOpacity(0.3), width: 1),
                              ),
                              child: Text(
                                item.sentiment,
                                style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget thanh tiến trình xác suất
  Widget _buildProbabilityBar(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white90,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${(value * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 8,
              width: double.infinity,
              color: Colors.white.withOpacity(0.08),
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                widthFactor: value,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [
                        color.withOpacity(0.7),
                        color,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget phím gợi ý mẫu thử
  Widget _buildSampleChip(String label, String value) {
    return GestureDetector(
      onTap: () {
        _textController.text = value;
        setState(() {});
        _analyzeSentiment();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.12),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // Widget hiển thị thẻ thống kê lịch sử
  Widget _buildHistoryStatsCard() {
    int total = _history.length;
    int pos = _history.where((e) => e.sentiment == 'POS').length;
    int neg = _history.where((e) => e.sentiment == 'NEG').length;
    int neu = _history.where((e) => e.sentiment == 'NEU').length;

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

  // Widget hiển thị từng chỉ số thống kê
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

  // Hiển thị hộp thoại xác nhận xóa lịch sử
  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardBg,
          title: const Text(
            'Xác nhận xóa',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Bạn có chắc chắn muốn xóa toàn bộ lịch sử phân tích không?',
            style: TextStyle(color: Colors.white70),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Hủy', style: TextStyle(color: Colors.white50)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _history.clear();
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Đã xóa sạch lịch sử phân tích!'),
                    backgroundColor: AppTheme.cardBg,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.negative,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Xóa sạch'),
            ),
          ],
        );
      },
    );
  }

  // Widget dòng phản hồi người dùng
  Widget _buildFeedbackRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Kết quả này có chính xác không?',
          style: TextStyle(color: Colors.white50, fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.thumb_up_outlined, color: Colors.white60, size: 18),
          onPressed: () {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: AppTheme.positive),
                    SizedBox(width: 8),
                    Text('Cảm ơn bạn đã phản hồi tích cực!'),
                  ],
                ),
                backgroundColor: AppTheme.cardBg,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.thumb_down_outlined, color: Colors.white60, size: 18),
          onPressed: () {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.negative),
                    SizedBox(width: 8),
                    Text('Cảm ơn phản hồi! Chúng tôi sẽ cải thiện mô hình.'),
                  ],
                ),
                backgroundColor: AppTheme.cardBg,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          },
        ),
      ],
    );
  }

  // Widget hiển thị hướng dẫn sử dụng ban đầu
  Widget _buildTutorialCard() {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 64,
            color: Colors.white.withOpacity(0.15),
          ),
          const SizedBox(height: 16),
          Text(
            'Phân Tích Cảm Xúc Tiếng Việt',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Nhập bình luận hoặc bài đánh giá bằng tiếng Việt để PhoBERT tự động phân tích thái độ của người viết.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withOpacity(0.5),
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.02),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.04),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTutorialStep('1', 'Nhập hoặc chọn mẫu thử tiếng Việt bên trên.'),
                const SizedBox(height: 12),
                _buildTutorialStep('2', 'Nhấn nút phân tích để PhoBERT tính toán cảm xúc.'),
                const SizedBox(height: 12),
                _buildTutorialStep('3', 'Xem biểu đồ xác suất chi tiết và lưu lịch sử.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget hiển thị từng bước hướng dẫn
  Widget _buildTutorialStep(String step, String text) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.12),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primary.withOpacity(0.3), width: 1),
          ),
          child: Text(
            step,
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  // Hiển thị hộp thoại cấu hình API
  void _showApiSettingsDialog() {
    final TextEditingController urlController =
        TextEditingController(text: SentimentService.baseUrl);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardBg,
          title: const Row(
            children: [
              Icon(Icons.settings_ethernet_rounded, color: AppTheme.primary),
              SizedBox(width: 10),
              Text(
                'Cấu hình API Server',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nhập địa chỉ URL của backend Flask:',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'http://127.0.0.1:5001',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.primary),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '💡 Gợi ý:\n• Android Emulator: http://10.0.2.2:5001\n• iOS / Web / Desktop: http://127.0.0.1:5001\n• Thiết bị thật: IP mạng LAN của máy tính.',
                style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.4),
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Hủy', style: TextStyle(color: Colors.white50)),
            ),
            ElevatedButton(
              onPressed: () {
                final input = urlController.text.trim();
                if (input.isNotEmpty) {
                  SentimentService.baseUrl = input;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã cập nhật API Base URL thành:\n$input'),
                      backgroundColor: AppTheme.cardBg,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }
}
