class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isTyping = false,
  });

  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isTyping;
}
