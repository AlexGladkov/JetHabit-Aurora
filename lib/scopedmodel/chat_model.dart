import 'package:scoped_model/scoped_model.dart';

class ChatMessage {
  final String text;
  final bool isUser;

  const ChatMessage({required this.text, required this.isUser});
}

class ChatScopedModel extends Model {
  String _apiKey = '';
  String _currentMessage = '';
  List<ChatMessage> _messages = [];
  bool _isSending = false;

  String get apiKey => _apiKey;
  String get currentMessage => _currentMessage;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;

  void setApiKey(String value) {
    _apiKey = value;
    notifyListeners();
  }

  void setCurrentMessage(String value) {
    _currentMessage = value;
    notifyListeners();
  }

  Future<void> sendMessage() async {
    final text = _currentMessage.trim();
    if (text.isEmpty) return;

    _messages = [..._messages, ChatMessage(text: text, isUser: true)];
    _currentMessage = '';
    _isSending = true;
    notifyListeners();

    // Stub: echo response. In a real implementation this would call an AI API.
    await Future.delayed(const Duration(milliseconds: 500));
    _messages = [
      ..._messages,
      const ChatMessage(
        text: 'AI chat requires API key integration. '
            'Connect an LLM endpoint in chat_model.dart.',
        isUser: false,
      ),
    ];
    _isSending = false;
    notifyListeners();
  }
}
