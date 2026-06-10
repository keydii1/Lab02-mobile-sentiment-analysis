import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_lab2/services/sentiment_service.dart';

void main() {
  group('SentimentResult Unit Tests', () {
    test('should parse valid JSON successfully', () {
      final json = {
        'text': 'Món ăn này rất ngon',
        'segmented_text': 'Món_ăn này rất ngon',
        'sentiment': 'POS',
        'confidence': 0.985,
        'probabilities': {
          'NEG': 0.005,
          'POS': 0.985,
          'NEU': 0.010,
        }
      };

      final result = SentimentResult.fromJson(json);

      expect(result.text, 'Món ăn này rất ngon');
      expect(result.segmentedText, 'Món_ăn này rất ngon');
      expect(result.sentiment, 'POS');
      expect(result.confidence, 0.985);
      expect(result.probabilities['POS'], 0.985);
      expect(result.probabilities['NEG'], 0.005);
      expect(result.probabilities['NEU'], 0.010);
    });

    test('should handle missing fields with default values', () {
      final json = <String, dynamic>{};
      final result = SentimentResult.fromJson(json);

      expect(result.text, '');
      expect(result.segmentedText, '');
      expect(result.sentiment, '');
      expect(result.confidence, 0.0);
      expect(result.probabilities['POS'], 0.0);
      expect(result.probabilities['NEG'], 0.0);
      expect(result.probabilities['NEU'], 0.0);
    });
  });
}
