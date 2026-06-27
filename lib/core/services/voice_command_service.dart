import 'dart:math';
import 'package:chalo_dukaan/domain/entities/bill_item.dart';

class VoiceCommandService {
  static final VoiceCommandService _instance = VoiceCommandService._internal();
  factory VoiceCommandService() => _instance;
  VoiceCommandService._internal();

  // Command patterns for creating new bills
  static const List<String> _newBillCommands = [
    'naya bill banao',
    'naya bill',
    'new bill',
    'create new bill',
    'nayi bill banao',
    'bill banao',
    'start billing',
  ];

  // Command patterns for WhatsApp sharing
  static const List<String> _whatsappCommands = [
    'whatsapp',
    'whatsapp kar',
    'whatsapp karna hai',
    'whatsapp share',
    'share whatsapp',
    'send whatsapp',
  ];

  // Command patterns for printing
  static const List<String> _printCommands = [
    'print',
    'print kar',
    'print karna hai',
    'printing',
    'print out',
  ];

  bool isNewBillCommand(String command) {
    final lowerCommand = command.toLowerCase().trim();
    return _newBillCommands.any((pattern) => 
      lowerCommand.contains(pattern.toLowerCase()));
  }

  bool isWhatsAppCommand(String command) {
    final lowerCommand = command.toLowerCase().trim();
    return _whatsappCommands.any((pattern) => 
      lowerCommand.contains(pattern.toLowerCase()));
  }

  bool isPrintCommand(String command) {
    final lowerCommand = command.toLowerCase().trim();
    return _printCommands.any((pattern) => 
      lowerCommand.contains(pattern.toLowerCase()));
  }

  BillItem? parseOrderCommand(String command) {
    final lowerCommand = command.toLowerCase().trim();
    
    // Regular expressions to extract quantity, item name, and rate
    // Pattern: "2 bottle 100" or "2 bottle rate 100" or "2 bottle with rate 100"
    final patterns = [
      RegExp(r'(\d+)\s*(.*?)\s*(?:with\s*rate\s*|rate\s*)?(\d+(?:\.\d+)?)'),
      RegExp(r'(\d+)\s+(.*?)\s+(\d+(?:\.\d+)?)'),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(lowerCommand);
      if (match != null) {
        try {
          final quantity = int.parse(match.group(1) ?? '1');
          final itemName = _cleanItemName(match.group(2) ?? '');
          final rate = double.parse(match.group(3) ?? '0');
          final amount = quantity * rate;

          return BillItem(
            quantity: quantity,
            rate: rate,
            amount: amount,
            itemName: itemName.isEmpty ? null : itemName,
            createdAt: DateTime.now(),
          );
        } catch (e) {
          print('Error parsing command: $e');
        }
      }
    }

    // If no pattern matches, try to extract just numbers
    final numbers = RegExp(r'\d+(?:\.\d+)?').allMatches(lowerCommand).toList();
    if (numbers.length >= 2) {
      try {
        final quantity = int.parse(numbers[0].group(0) ?? '1');
        final rate = double.parse(numbers[1].group(0) ?? '0');
        final amount = quantity * rate;

        // Extract item name (text between first and last number)
        String itemName = '';
        if (numbers.length == 2) {
          final firstNumEnd = numbers[0].end;
          final lastNumStart = numbers[1].start;
          if (lastNumStart > firstNumEnd) {
            itemName = _cleanItemName(
              lowerCommand.substring(firstNumEnd, lastNumStart)
            );
          }
        }

        return BillItem(
          quantity: quantity,
          rate: rate,
          amount: amount,
          itemName: itemName.isEmpty ? null : itemName,
          createdAt: DateTime.now(),
        );
      } catch (e) {
        print('Error parsing numbers: $e');
      }
    }

    return null;
  }

  String _cleanItemName(String itemName) {
    return itemName
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'(with|rate|ka|ke|ki|hai|ho|rupees|rupee|rs)'), '')
        .trim();
  }

  String generateBillSummary(double totalAmount) {
    final amount = totalAmount.toInt();
    
    // Mix of English and Hindi responses
    final responses = [
      'Aapka bill hua $amount rupees',
      'Total amount hai $amount rupees',
      'Bill total $amount rupees hai',
      'Aapka total bill $amount rupees',
      'Bill ready hai, total $amount rupees',
    ];

    return responses[Random().nextInt(responses.length)];
  }

  String generateWelcomeMessage() {
    return 'Chalo Dukaan mein aapka swagat hai. Nayi bill banane ke liye boliye.';
  }

  String generateBillCreatedMessage() {
    final messages = [
      'Nayi bill shuru ki gayi hai. Apna order boliye.',
      'Bill ready hai. Items add karne ke liye boliye.',
      'Bill start ho gayi. Order batayiye.',
    ];

    return messages[Random().nextInt(messages.length)];
  }

  String generateActionPrompt() {
    return 'WhatsApp karna hai ya print karna hai?';
  }

  String generateErrorMessage() {
    final messages = [
      'Samajh nahi aaya. Phir se boliye.',
      'Order clear nahi hai. Dobara try kariye.',
      'Quantity aur rate saaf nahi hai. Phir boliye.',
    ];

    return messages[Random().nextInt(messages.length)];
  }
}