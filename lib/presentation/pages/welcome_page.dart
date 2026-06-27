import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chalo_dukaan/presentation/providers/voice_provider.dart';
import 'package:chalo_dukaan/presentation/providers/billing_provider.dart';
import 'package:chalo_dukaan/presentation/pages/billing_page.dart';
import 'package:chalo_dukaan/presentation/widgets/voice_control_widget.dart';
import 'package:chalo_dukaan/presentation/widgets/animated_mic_widget.dart';

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceEngineProvider);
    final billingState = ref.watch(billingProvider);

    // Navigate to billing page when a bill is started
    ref.listen<BillingState>(billingProvider, (previous, next) {
      if (previous?.items.isEmpty == true && next.items.isNotEmpty) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const BillingPage(),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF1E3A8A),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1E3A8A),
                Color(0xFF3B82F6),
                Color(0xFF60A5FA),
              ],
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // App Logo/Title
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.store,
                            size: 64,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'CHALO DUKAAN',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Voice-Powered Billing',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 48),
                    
                    // Welcome Message
                    if (voiceState.isInitialized) ...[
                      Text(
                        'चलो दुकान में आपका स्वागत है',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'नया बिल बनाने के लिए बोलिए...',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      const CircularProgressIndicator(
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Initializing voice services...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 48),
                    
                    // Animated Microphone
                    if (voiceState.isInitialized)
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: voiceState.state == VoiceState.listening
                                ? _pulseAnimation.value
                                : 1.0,
                            child: GestureDetector(
                              onTapDown: (_) => _scaleController.forward(),
                              onTapUp: (_) => _scaleController.reverse(),
                              onTapCancel: () => _scaleController.reverse(),
                              onTap: () async {
                                if (voiceState.state == VoiceState.listening) {
                                  await ref.read(voiceEngineProvider.notifier).stopListening();
                                } else {
                                  await ref.read(voiceEngineProvider.notifier).startListening();
                                }
                              },
                              child: AnimatedBuilder(
                                animation: _scaleAnimation,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: _scaleAnimation.value,
                                    child: Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        color: voiceState.state == VoiceState.listening
                                            ? Colors.red
                                            : Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.mic,
                                        size: 60,
                                        color: voiceState.state == VoiceState.listening
                                            ? Colors.white
                                            : const Color(0xFF3B82F6),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    
                    const SizedBox(height: 24),
                    
                    // Voice State Indicator
                    _buildVoiceStateIndicator(voiceState),
                  ],
                ),
              ),
              
              // Voice Control Widget
              if (voiceState.isInitialized)
                const VoiceControlWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceStateIndicator(VoiceEngineState voiceState) {
    String text;
    Color color;
    IconData icon;

    switch (voiceState.state) {
      case VoiceState.listening:
        text = 'सुन रहा हूं... 👂';
        color = Colors.red;
        icon = Icons.hearing;
        break;
      case VoiceState.processing:
        text = 'समझ रहा हूं... 🤔';
        color = Colors.orange;
        icon = Icons.psychology;
        break;
      case VoiceState.speaking:
        text = 'बोल रहा हूं... 🗣️';
        color = Colors.green;
        icon = Icons.record_voice_over;
        break;
      case VoiceState.error:
        text = 'Error: ${voiceState.errorMessage ?? "Unknown"}';
        color = Colors.red;
        icon = Icons.error;
        break;
      default:
        text = 'Tap mic to start speaking';
        color = Colors.white.withOpacity(0.8);
        icon = Icons.touch_app;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      margin: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}