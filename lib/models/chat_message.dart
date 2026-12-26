enum AiResponseSource {
  liveGemini,
  fallback,
  demo,
}

class ChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final String timestampLabel;
  final List<String> recommendedDestinationIds;
  final String? recommendedWindow;
  final String? weatherReasoning;
  final String? contextMonth;
  final AiResponseSource source;
  final String? diagnosticMessage;

  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestampLabel,
    this.recommendedDestinationIds = const [],
    this.recommendedWindow,
    this.weatherReasoning,
    this.contextMonth,
    this.source = AiResponseSource.demo,
    this.diagnosticMessage,
  });

  ChatMessage copyWith({
    AiResponseSource? source,
    String? diagnosticMessage,
    String? contextMonth,
  }) {
    return ChatMessage(
      id: id,
      isUser: isUser,
      text: text,
      timestampLabel: timestampLabel,
      recommendedDestinationIds: recommendedDestinationIds,
      recommendedWindow: recommendedWindow,
      weatherReasoning: weatherReasoning,
      contextMonth: contextMonth ?? this.contextMonth,
      source: source ?? this.source,
      diagnosticMessage: diagnosticMessage ?? this.diagnosticMessage,
    );
  }
}
