import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../data/mock_data.dart';
import '../models/chat_message.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/destination_artwork.dart';
import '../widgets/score_badge.dart';
import 'destination_detail_screen.dart';

class AiPlannerScreen extends StatefulWidget {
  const AiPlannerScreen({super.key});

  @override
  State<AiPlannerScreen> createState() => _AiPlannerScreenState();
}

class _AiPlannerScreenState extends State<AiPlannerScreen> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final SpeechToText _speech = SpeechToText();

  bool _speechInitialized = false;
  bool _speechAvailable = false;
  bool _isListening = false;
  String? _speechError;
  String _speechPrefix = '';

  @override
  void dispose() {
    if (_isListening) {
      unawaited(_speech.cancel());
    }
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? preset]) async {
    final appState = AppScope.of(context);
    final text = preset ?? _chatController.text;
    if (text.trim().isEmpty || appState.isAiChatLoading) {
      return;
    }
    if (_isListening) {
      await _stopListening();
    }
    if (preset == null) {
      _chatController.clear();
    }
    final sendFuture = appState.sendChatMessage(text);
    _scrollToBottom();
    await sendFuture;
    if (mounted) {
      _scrollToBottom();
    }
  }

  Future<void> _retryLastChat() async {
    final appState = AppScope.of(context);
    await appState.retryLastChatMessage();
    if (mounted) {
      _scrollToBottom();
    }
  }

  void _showSpeechFeedback(String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _speechError = message;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 76),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _onSpeechStatus(String status) {
    debugPrint('SpeechToText status: $status');
    if (!mounted) {
      return;
    }
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      if (_isListening) {
        setState(() {
          _isListening = false;
        });
      }
    }
  }

  void _onSpeechError(SpeechRecognitionError error) {
    debugPrint(
      'SpeechToText error: ${error.errorMsg} (permanent=${error.permanent})',
    );
    if (!mounted) {
      return;
    }
    final msg = switch (error.errorMsg) {
      'error_permission' =>
        'Microphone permission is required for voice input.',
      'error_no_match' => 'No speech detected. Try speaking clearly.',
      'error_speech_timeout' => 'Listening timed out. Tap the mic to try again.',
      'error_network' ||
      'error_network_timeout' =>
        'Network error during speech recognition.',
      'error_audio_error' => 'Microphone audio capture error.',
      _ => 'Speech recognition failed (${error.errorMsg}).',
    };
    setState(() {
      _isListening = false;
      _speechError = msg;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 76),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!mounted) {
      return;
    }
    final words = result.recognizedWords.trim();
    if (words.isEmpty) {
      return;
    }
    final combined =
        _speechPrefix.isEmpty ? words : '$_speechPrefix $words';
    _chatController.value = TextEditingValue(
      text: combined,
      selection: TextSelection.collapsed(offset: combined.length),
    );
    if (result.finalResult) {
      setState(() {
        _isListening = false;
      });
    }
  }

  Future<void> _stopListening() async {
    try {
      await _speech.stop();
    } catch (e) {
      debugPrint('SpeechToText stop error: $e');
    }
    if (mounted) {
      setState(() {
        _isListening = false;
      });
    }
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _stopListening();
      return;
    }

    setState(() {
      _speechError = null;
    });

    try {
      if (!_speechInitialized) {
        final available = await _speech.initialize(
          onStatus: _onSpeechStatus,
          onError: _onSpeechError,
          options: [SpeechToText.androidNoBluetooth],
        );
        _speechInitialized = available;
        _speechAvailable = available;
      }

      if (!_speechAvailable) {
        final hasPermission = await _speech.hasPermission;
        final reason = hasPermission
            ? 'Speech recognition service is unavailable on this device.'
            : 'Microphone permission denied. Enable it in Settings to use voice input.';
        _showSpeechFeedback(reason);
        return;
      }

      final hasPermission = await _speech.hasPermission;
      if (!hasPermission) {
        _showSpeechFeedback(
          'Microphone permission denied. Enable it in Settings to use voice input.',
        );
        return;
      }

      _speechPrefix = _chatController.text.trim();
      setState(() {
        _isListening = true;
      });

      await _speech.listen(
        onResult: _onSpeechResult,
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } on MissingPluginException catch (e) {
      debugPrint('SpeechToText plugin missing: $e');
      _showSpeechFeedback('Voice input is not supported in this environment.');
    } on PlatformException catch (e) {
      debugPrint('SpeechToText platform error: $e');
      _showSpeechFeedback(
        e.message ?? 'Could not start speech recognition on this device.',
      );
    } catch (e) {
      debugPrint('SpeechToText unexpected error: $e');
      _showSpeechFeedback('Could not start voice input: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Planner',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'A smarter way to get away.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.mint,
                          borderRadius: BorderRadius.circular(AppRadii.control),
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          color: AppColors.teal,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentedTabs(
                    labels: const ['AI Chat', 'Build Itinerary'],
                    selectedIndex: appState.plannerModeIndex,
                    onChanged: appState.setPlannerMode,
                  ),
                ],
              ),
            ),
            Expanded(
              child: appState.plannerModeIndex == 0
                  ? _buildChatView(context, appState)
                  : _buildItineraryView(context, appState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceBadge(AiResponseSource source) {
    final (label, bg, fg, borderColor) = switch (source) {
      AiResponseSource.liveGemini => (
          'Gemini',
          AppColors.mint,
          AppColors.teal,
          AppColors.mint,
        ),
      AiResponseSource.fallback => (
          'Fallback',
          AppColors.moderateBg,
          AppColors.moderateText,
          AppColors.moderateBg,
        ),
      AiResponseSource.demo => (
          'Demo',
          AppColors.paper,
          AppColors.muted,
          AppColors.line,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildStatusBanner({
    required String message,
    required VoidCallback? onRetry,
    bool isLoading = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.moderateBg,
        borderRadius: BorderRadius.circular(AppRadii.control),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 16,
            color: AppColors.moderateText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.moderateText,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 6),
            TextButton(
              onPressed: isLoading ? null : onRetry,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.teal,
                minimumSize: const Size(0, 28),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChatView(BuildContext context, AppState appState) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 16),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(AppRadii.card),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.tips_and_updates_outlined,
                        color: AppColors.teal,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your travel copilot',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.teal,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Tap a prompt or ask about budgets, seasons, and weather.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: MockData.quickPrompts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final prompt = MockData.quickPrompts[index];
                    return ActionChip(
                      label: Text(prompt),
                      onPressed: () => _sendMessage(prompt),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teal,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              ...appState.chatMessages.map((msg) {
                if (msg.isUser) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(56, 0, 20, 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.teal,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                      child: Text(
                        msg.text,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 28, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SurfacePanel(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  size: 16,
                                  color: AppColors.teal,
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'SmartTrip AI',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.teal,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _buildSourceBadge(msg.source),
                                const SizedBox(width: 8),
                                if (msg.recommendedWindow != null)
                                  Flexible(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.moderateBg,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.pill,
                                          ),
                                        ),
                                        child: Text(
                                          msg.recommendedWindow!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.moderateText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              msg.text,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.ink,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (msg.weatherReasoning != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.mint.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(AppRadii.control),
                            border: Border.all(
                              color: AppColors.teal.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.wb_sunny_outlined,
                                size: 15,
                                color: AppColors.amber,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  msg.weatherReasoning!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.ink,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (msg.recommendedDestinationIds.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ...msg.recommendedDestinationIds.map((destId) {
                          final dest = appState.destinationById(destId);
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Material(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.control),
                              child: InkWell(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.control),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DestinationDetailScreen(
                                        destinationId: dest.id,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.control),
                                    border: Border.all(color: AppColors.line),
                                  ),
                                  child: Row(
                                    children: [
                                      DestinationArtwork(
                                        scene: dest.scene,
                                        imageUrl: dest.imageUrlForMonth(
                                          appState.selectedMonth,
                                        ),
                                        width: 48,
                                        height: 48,
                                        borderRadius: BorderRadius.circular(8),
                                        showUnavailableIndicator:
                                            appState.hasPhotoLoadError,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              dest.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.ink,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${dest.state} · ${appState.formatBudget(dest.idealBudgetInr)} · ${appState.formatTemp(dest.tempForMonth(appState.selectedMonth))}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ScoreBadge(
                                        score: dest.scoreForMonth(
                                          appState.selectedMonth,
                                        ),
                                        showIcon: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                );
              }),
              if (appState.isAiChatLoading)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 28, 14),
                  child: SurfacePanel(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.teal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          appState.isUsingLiveAi
                              ? 'Analyzing weather & crafting reply…'
                              : 'Preparing seasonal recommendations…',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (appState.lastChatError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: _buildStatusBanner(
              message: appState.lastChatError!,
              isLoading: appState.isAiChatLoading,
              onRetry: appState.canRetryLastChat
                  ? () => unawaited(_retryLastChat())
                  : null,
            ),
          ),
        if (_isListening || _speechError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              color: _isListening ? AppColors.mint : AppColors.moderateBg,
              border: const Border(top: BorderSide(color: AppColors.line)),
            ),
            child: Row(
              children: [
                Icon(
                  _isListening ? Icons.graphic_eq : Icons.mic_off_outlined,
                  size: 16,
                  color: _isListening ? AppColors.teal : AppColors.moderateText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isListening
                        ? 'Listening… speak your question, tap mic to stop.'
                        : _speechError!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color:
                          _isListening ? AppColors.teal : AppColors.moderateText,
                    ),
                  ),
                ),
                if (!_isListening && _speechError != null)
                  GestureDetector(
                    onTap: () => setState(() => _speechError = null),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.moderateText,
                    ),
                  ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('ai_chat_input'),
                  controller: _chatController,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: _isListening
                        ? 'Listening…'
                        : 'Ask about your next trip…',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                key: const Key('ai_chat_mic'),
                onPressed: appState.isAiChatLoading
                    ? null
                    : () => unawaited(_toggleVoiceInput()),
                tooltip: _isListening ? 'Stop listening' : 'Voice input',
                style: IconButton.styleFrom(
                  backgroundColor:
                      _isListening ? AppColors.amber : AppColors.mint,
                  foregroundColor:
                      _isListening ? Colors.white : AppColors.teal,
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.control),
                  ),
                ),
                icon: Icon(
                  _isListening ? Icons.stop_rounded : Icons.mic_none,
                  size: 20,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                key: const Key('ai_chat_send'),
                onPressed:
                    appState.isAiChatLoading ? null : () => _sendMessage(),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.control),
                  ),
                ),
                icon: const Icon(Icons.send, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItineraryView(BuildContext context, AppState appState) {
    final generated = appState.generatedItinerary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: appState.builderDestinationId,
                decoration: const InputDecoration(labelText: 'Destination'),
                items: appState.pickerDestinations
                    .map(
                      (d) => DropdownMenuItem(
                        value: d.id,
                        child: Text('${d.name}, ${d.state}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    appState.setBuilderDestination(value);
                  }
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: appState.builderMonth,
                      decoration: const InputDecoration(
                        labelText: 'Travel month',
                      ),
                      items: MockData.months
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          appState.setBuilderMonth(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 132,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Trip length',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 4,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: appState.builderDays > 1
                                ? () => appState
                                    .setBuilderDays(appState.builderDays - 1)
                                : null,
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          Text(
                            '${appState.builderDays}d',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: appState.builderDays < 14
                                ? () => appState
                                    .setBuilderDays(appState.builderDays + 1)
                                : null,
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Budget',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    appState.formatBudget(appState.builderBudget.round()),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teal,
                    ),
                  ),
                ],
              ),
              Slider(
                value: appState.builderBudget,
                min: 5000,
                max: 100000,
                divisions: 190,
                activeColor: AppColors.teal,
                inactiveColor: AppColors.mint,
                onChanged: appState.setBuilderBudget,
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '₹5k',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                  Text(
                    '₹1L',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Travel style',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MockData.travelStyles.map((style) {
                  final active = appState.builderStyle == style;
                  return ChoiceChip(
                    label: Text(style),
                    selected: active,
                    showCheckmark: false,
                    onSelected: (_) => appState.setBuilderStyle(style),
                    backgroundColor: AppColors.paper,
                    selectedColor: AppColors.teal,
                    side: BorderSide(
                      color: active ? AppColors.teal : AppColors.line,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : AppColors.ink,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('generate_itinerary_button'),
                  onPressed: appState.isItineraryLoading
                      ? null
                      : () => unawaited(appState.generateItinerary()),
                  child: appState.isItineraryLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Generate itinerary'),
                ),
              ),
            ],
          ),
        ),
        if (generated != null) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${generated.destinationName} · ${generated.daysCount} days (${generated.month})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              _buildSourceBadge(generated.source),
            ],
          ),
          if (appState.lastItineraryError != null &&
              generated.source != AiResponseSource.liveGemini) ...[
            const SizedBox(height: 8),
            _buildStatusBanner(
              message: appState.lastItineraryError!,
              isLoading: appState.isItineraryLoading,
              onRetry: () => unawaited(appState.generateItinerary()),
            ),
          ],
          const SizedBox(height: 10),
          ...generated.days.map(
            (day) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SurfacePanel(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        'Day ${day.dayNumber}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            day.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            day.activity,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      day.isSunny
                          ? Icons.wb_sunny_outlined
                          : Icons.cloud_outlined,
                      size: 18,
                      color: day.isSunny ? AppColors.amber : AppColors.teal,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                appState.saveGeneratedItinerary();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Itinerary saved to Planned Trips'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.bookmark_add_outlined, size: 18),
              label: const Text('Save this itinerary'),
            ),
          ),
        ],
      ],
    );
  }
}
