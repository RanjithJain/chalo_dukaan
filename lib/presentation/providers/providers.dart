import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chalo_dukaan/core/database/database_helper.dart';
import 'package:chalo_dukaan/core/services/speech_service.dart';
import 'package:chalo_dukaan/core/services/voice_command_service.dart';
import 'package:chalo_dukaan/core/services/pdf_service.dart';
import 'package:chalo_dukaan/core/services/sharing_service.dart';
import 'package:chalo_dukaan/data/datasources/bill_local_datasource.dart';
import 'package:chalo_dukaan/data/repositories/bill_repository_impl.dart';
import 'package:chalo_dukaan/domain/repositories/bill_repository.dart';

// Core Services
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final speechServiceProvider = Provider<SpeechService>((ref) {
  return SpeechService();
});

final voiceCommandServiceProvider = Provider<VoiceCommandService>((ref) {
  return VoiceCommandService();
});

final pdfServiceProvider = Provider<PdfService>((ref) {
  return PdfService();
});

final sharingServiceProvider = Provider<SharingService>((ref) {
  return SharingService();
});

// Data Sources
final billLocalDataSourceProvider = Provider<BillLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return BillLocalDataSourceImpl(databaseHelper);
});

// Repositories
final billRepositoryProvider = Provider<BillRepository>((ref) {
  final localDataSource = ref.watch(billLocalDataSourceProvider);
  return BillRepositoryImpl(localDataSource);
});