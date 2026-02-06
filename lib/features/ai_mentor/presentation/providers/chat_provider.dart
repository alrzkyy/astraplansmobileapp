import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studdyappv2/features/ai_mentor/data/datasource/gemini_service.dart';

// Chat message model
class ChatMessage {
  final String message;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.message,
    required this.isUser,
    required this.timestamp,
  });
}

// Chat state
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;

  ChatState({required this.messages, required this.isLoading});

  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading}) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Gemini Service Provider
final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});

// Chat Notifier Provider
final chatNotifierProvider = StateNotifierProvider<ChatNotifier, ChatState>((
  ref,
) {
  return ChatNotifier(ref);
});

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;

  ChatNotifier(this._ref) : super(ChatState(messages: [], isLoading: false));

  GeminiService get _service => _ref.read(geminiServiceProvider);

  Future<void> sendMessage(String message, {String? userId}) async {
    // Add user message
    final userMessage = ChatMessage(
      message: message,
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );

    try {
      // Get AI response
      final response = await _service.sendMessage(message, userId: userId);

      if (response == 'RATE_LIMIT_EXCEEDED') {
        final rateLimitMessage = ChatMessage(
          message:
              '⚠️ **Limit Kuota Tercapai, Bre!**\n\nWah, kayaknya kita udah kebanyakan ngobrol nih. Tunggu sekitar 1 menit lagi ya baru tanya-tanya lagi!',
          isUser: false,
          timestamp: DateTime.now(),
        );

        state = state.copyWith(
          messages: [...state.messages, rateLimitMessage],
          isLoading: false,
        );
        return;
      }

      // Add AI response
      final aiMessage = ChatMessage(
        message: response,
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );
    } catch (e) {
      print('ChatProvider error: $e');
      // Add error message
      final errorMessage = ChatMessage(
        message: 'Sorry, an error occurred. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        isLoading: false,
      );
    }
  }

  void clearHistory() {
    _service.clearHistory();
    state = ChatState(messages: [], isLoading: false);
  }
}
