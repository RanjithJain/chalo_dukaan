import 'package:flutter_test/flutter_test.dart';
import 'package:chalo_dukaan/core/services/voice_command_service.dart';

void main() {
  group('VoiceCommandService', () {
    late VoiceCommandService voiceCommandService;

    setUp(() {
      voiceCommandService = VoiceCommandService();
    });

    group('isNewBillCommand', () {
      test('should return true for Hindi new bill commands', () {
        expect(voiceCommandService.isNewBillCommand('naya bill banao'), true);
        expect(voiceCommandService.isNewBillCommand('nayi bill banao'), true);
        expect(voiceCommandService.isNewBillCommand('bill banao'), true);
      });

      test('should return true for English new bill commands', () {
        expect(voiceCommandService.isNewBillCommand('new bill'), true);
        expect(voiceCommandService.isNewBillCommand('create new bill'), true);
        expect(voiceCommandService.isNewBillCommand('start billing'), true);
      });

      test('should return false for non-new-bill commands', () {
        expect(voiceCommandService.isNewBillCommand('2 bottle 100'), false);
        expect(voiceCommandService.isNewBillCommand('whatsapp'), false);
        expect(voiceCommandService.isNewBillCommand('random text'), false);
      });
    });

    group('isWhatsAppCommand', () {
      test('should return true for WhatsApp commands', () {
        expect(voiceCommandService.isWhatsAppCommand('whatsapp'), true);
        expect(voiceCommandService.isWhatsAppCommand('whatsapp kar'), true);
        expect(voiceCommandService.isWhatsAppCommand('whatsapp karna hai'), true);
        expect(voiceCommandService.isWhatsAppCommand('share whatsapp'), true);
      });

      test('should return false for non-WhatsApp commands', () {
        expect(voiceCommandService.isWhatsAppCommand('print'), false);
        expect(voiceCommandService.isWhatsAppCommand('2 bottle 100'), false);
        expect(voiceCommandService.isWhatsAppCommand('random text'), false);
      });
    });

    group('isPrintCommand', () {
      test('should return true for print commands', () {
        expect(voiceCommandService.isPrintCommand('print'), true);
        expect(voiceCommandService.isPrintCommand('print kar'), true);
        expect(voiceCommandService.isPrintCommand('print karna hai'), true);
        expect(voiceCommandService.isPrintCommand('printing'), true);
      });

      test('should return false for non-print commands', () {
        expect(voiceCommandService.isPrintCommand('whatsapp'), false);
        expect(voiceCommandService.isPrintCommand('2 bottle 100'), false);
        expect(voiceCommandService.isPrintCommand('random text'), false);
      });
    });

    group('parseOrderCommand', () {
      test('should parse simple order commands correctly', () {
        final result = voiceCommandService.parseOrderCommand('2 bottle 100');
        
        expect(result, isNotNull);
        expect(result!.quantity, equals(2));
        expect(result.rate, equals(100.0));
        expect(result.amount, equals(200.0));
        expect(result.itemName, equals('bottle'));
      });

      test('should parse order commands with "rate" keyword', () {
        final result = voiceCommandService.parseOrderCommand('3 item rate 50');
        
        expect(result, isNotNull);
        expect(result!.quantity, equals(3));
        expect(result.rate, equals(50.0));
        expect(result.amount, equals(150.0));
        expect(result.itemName, equals('item'));
      });

      test('should parse order commands with "with rate" phrase', () {
        final result = voiceCommandService.parseOrderCommand('5 books with rate 25.50');
        
        expect(result, isNotNull);
        expect(result!.quantity, equals(5));
        expect(result.rate, equals(25.50));
        expect(result.amount, equals(127.50));
        expect(result.itemName, equals('books'));
      });

      test('should handle decimal rates', () {
        final result = voiceCommandService.parseOrderCommand('1 item 99.99');
        
        expect(result, isNotNull);
        expect(result!.quantity, equals(1));
        expect(result.rate, equals(99.99));
        expect(result.amount, equals(99.99));
      });

      test('should return null for invalid commands', () {
        expect(voiceCommandService.parseOrderCommand('just text'), isNull);
        expect(voiceCommandService.parseOrderCommand('no numbers here'), isNull);
        expect(voiceCommandService.parseOrderCommand('only one number 5'), isNull);
      });

      test('should handle commands without item names', () {
        final result = voiceCommandService.parseOrderCommand('4 75');
        
        expect(result, isNotNull);
        expect(result!.quantity, equals(4));
        expect(result.rate, equals(75.0));
        expect(result.amount, equals(300.0));
        expect(result.itemName, isNull);
      });
    });

    group('generateBillSummary', () {
      test('should generate summary with correct amount', () {
        final summary = voiceCommandService.generateBillSummary(250.0);
        
        expect(summary, contains('250 rupees'));
        expect(summary, contains('Aapka bill hua') || 
               summary.contains('Total amount hai') || 
               summary.contains('Bill total'));
      });

      test('should handle zero amount', () {
        final summary = voiceCommandService.generateBillSummary(0.0);
        
        expect(summary, contains('0 rupees'));
      });
    });

    group('message generation', () {
      test('should generate welcome message', () {
        final message = voiceCommandService.generateWelcomeMessage();
        
        expect(message, isNotEmpty);
        expect(message.toLowerCase(), contains('chalo dukaan'));
        expect(message.toLowerCase(), contains('swagat'));
      });

      test('should generate bill created message', () {
        final message = voiceCommandService.generateBillCreatedMessage();
        
        expect(message, isNotEmpty);
        expect(message.toLowerCase(), contains('bill'));
      });

      test('should generate action prompt', () {
        final prompt = voiceCommandService.generateActionPrompt();
        
        expect(prompt, isNotEmpty);
        expect(prompt.toLowerCase(), contains('whatsapp') || prompt.toLowerCase().contains('print'));
      });

      test('should generate error message', () {
        final error = voiceCommandService.generateErrorMessage();
        
        expect(error, isNotEmpty);
      });
    });
  });
}