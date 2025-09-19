import 'package:flutter/foundation.dart';
import 'package:notesmedia/features/ai/models/chat_message.dart';
import 'package:notesmedia/features/course/services/course_service.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isThinking = false;
  final CourseService _courseService = CourseService();

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isThinking => _isThinking;

  // FIXED: Add welcome message method
  void addWelcomeMessage() {
    _messages.add(ChatMessage.ai(
      message: "Hello! How can I help you understand this topic better?",
    ));
    notifyListeners();
  }

  Future<void> sendMessage({
    required String text,
    required String context,
  }) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage.user(message: text);
    _messages.add(userMessage);
    _isThinking = true;
    notifyListeners();

    try {
      // Create history in the correct format
      final history = _messages.map((msg) {
        return {
          'prompt': msg is UserChatMessage ? msg.message : '',
          'response': msg is AiChatMessage ? msg.message : '',
        };
      }).toList();

      // Debug logging
      if (kDebugMode) {
        print('=== AI CHAT REQUEST ===');
        print('User Query: $text');
        print('Context Length: ${context.length}');
        print('History Count: ${history.length}');
      }

      final aiResponse = await _courseService.getAiInsight(
        prompt: text,
        context: context.isEmpty ? 'No topic content available' : context,
        history: history,
      );

      if (kDebugMode) {
        print('=== AI CHAT SUCCESS ===');
        print('Response Length: ${aiResponse.length}');
      }

      _messages.add(ChatMessage.ai(message: aiResponse));
    } catch (e) {
      if (kDebugMode) {
        print('=== AI CHAT ERROR ===');
        print('Error: $e');
        print('Error Type: ${e.runtimeType}');
      }

      _messages.add(ChatMessage.ai(
        message: _getUserFriendlyError(e.toString()),
      ));
    } finally {
      _isThinking = false;
      notifyListeners();
    }
  }

  String _getUserFriendlyError(String error) {
    if (error.contains('timeout')) {
      return 'The AI is taking too long to respond. Please try again in a moment.';
    } else if (error.contains('500') || error.contains('server error')) {
      return 'AI service is temporarily unavailable. Please try again later.';
    } else if (error.contains('connection') || error.contains('network')) {
      return 'Please check your internet connection and try again.';
    } else {
      return 'Sorry, I couldn\'t process your request right now. Please try again.';
    }
  }

  void toggleLike(int index) {
    final msg = _messages[index];
    if (msg is AiChatMessage) {
      _messages[index] = msg.copyWith(
        liked: !msg.liked,
        disliked: false,
      );
      notifyListeners();
    }
  }

  void toggleDislike(int index) {
    final msg = _messages[index];
    if (msg is AiChatMessage) {
      _messages[index] = msg.copyWith(
        disliked: !msg.disliked,
        liked: false,
      );
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _messages.clear();
    super.dispose();
  }
}