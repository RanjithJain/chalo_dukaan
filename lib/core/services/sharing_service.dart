import 'dart:io';
import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:chalo_dukaan/domain/entities/bill.dart';
import 'package:intl/intl.dart';
import 'pdf_service.dart';

class SharingService {
  static final SharingService _instance = SharingService._internal();
  factory SharingService() => _instance;
  SharingService._internal();

  final PdfService _pdfService = PdfService();

  Future<bool> shareToWhatsApp(Bill bill, {String? phoneNumber}) async {
    try {
      // Generate PDF
      final pdfData = await _pdfService.generateBillPdf(bill);
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'bill_${timestamp}';
      
      // Save PDF temporarily
      final pdfFile = await _pdfService.savePdfToFile(pdfData, filename);
      
      // Generate bill text summary
      final billText = _generateBillTextSummary(bill);
      
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        // Share to specific WhatsApp contact
        await _shareToSpecificContact(billText, pdfFile, phoneNumber);
      } else {
        // General share (user can choose WhatsApp)
        await Share.shareXFiles(
          [XFile(pdfFile.path)],
          text: billText,
          subject: 'Bill from Chalo Dukaan',
        );
      }
      
      return true;
    } catch (e) {
      print('Error sharing to WhatsApp: $e');
      return false;
    }
  }

  Future<void> _shareToSpecificContact(String text, File pdfFile, String phoneNumber) async {
    // For WhatsApp sharing to specific contact, we use the WhatsApp URL scheme
    // This will open WhatsApp with pre-filled message
    final whatsappUrl = 'whatsapp://send?phone=$phoneNumber&text=${Uri.encodeComponent(text)}';
    
    // For now, we'll use general sharing as WhatsApp URL scheme has limitations with file attachments
    await Share.shareXFiles(
      [XFile(pdfFile.path)],
      text: text,
      subject: 'Bill from Chalo Dukaan',
    );
  }

  Future<List<Contact>> getContacts() async {
    try {
      if (await FlutterContacts.requestPermission()) {
        final contacts = await FlutterContacts.getContacts(
          withProperties: true,
          withPhoto: false,
        );
        return contacts;
      }
      return [];
    } catch (e) {
      print('Error getting contacts: $e');
      return [];
    }
  }

  Future<List<Contact>> searchContacts(String query) async {
    final contacts = await getContacts();
    return contacts.where((contact) {
      final name = contact.displayName.toLowerCase();
      final searchQuery = query.toLowerCase();
      return name.contains(searchQuery);
    }).toList();
  }

  String _generateBillTextSummary(Bill bill) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final buffer = StringBuffer();
    
    buffer.writeln('🛍️ *CHALO DUKAAN BILL*');
    buffer.writeln('Voice-Powered Billing');
    buffer.writeln('');
    buffer.writeln('📅 Date: ${dateFormat.format(bill.createdAt)}');
    if (bill.id != null) {
      buffer.writeln('🆔 Bill ID: ${bill.id}');
    }
    buffer.writeln('');
    
    if (bill.customerName != null || bill.customerPhone != null) {
      buffer.writeln('👤 *Customer Details:*');
      if (bill.customerName != null) {
        buffer.writeln('Name: ${bill.customerName}');
      }
      if (bill.customerPhone != null) {
        buffer.writeln('Phone: ${bill.customerPhone}');
      }
      buffer.writeln('');
    }
    
    buffer.writeln('📋 *Items:*');
    for (int i = 0; i < bill.items.length; i++) {
      final item = bill.items[i];
      final itemName = item.itemName ?? 'Item ${i + 1}';
      buffer.writeln('${i + 1}. $itemName');
      buffer.writeln('   Qty: ${item.quantity} × ₹${item.rate.toStringAsFixed(2)} = ₹${item.amount.toStringAsFixed(2)}');
    }
    
    buffer.writeln('');
    buffer.writeln('💰 *Total: ₹${bill.totalAmount.toStringAsFixed(2)}*');
    buffer.writeln('');
    buffer.writeln('Thank you for your business! 🙏');
    buffer.writeln('Dhanyawad! फिर आइएगा!');
    
    return buffer.toString();
  }

  Future<void> shareBillAsText(Bill bill) async {
    final billText = _generateBillTextSummary(bill);
    await Share.share(billText, subject: 'Bill from Chalo Dukaan');
  }

  Future<void> shareGeneralFile(File file, {String? text, String? subject}) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      text: text,
      subject: subject ?? 'Shared from Chalo Dukaan',
    );
  }
}