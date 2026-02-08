import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/chat_service.dart';
import 'tasks_provider.dart';
import 'meetings_provider.dart';
import 'todos_provider.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService;

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  ChatProvider({ChatService? chatService})
    : _chatService = chatService ?? ChatService() {
    _initializeChat();
  }

  void _initializeChat() {
    // Add welcome message if no messages exist
    if (_messages.isEmpty) {
      final welcomeMessage = _chatService.createAIMessage(
        "Hello! I'm your AI support companion. I'm here to help with tasks, provide emotional support, or just chat. How are you feeling today?",
      );
      _messages.add(welcomeMessage);
    }
  }

  Future<void> sendMessage(
    String text, {
    TasksProvider? tasksProvider,
    MeetingsProvider? meetingsProvider,
    TodosProvider? todosProvider,
  }) async {
    if (text.trim().isEmpty) return;

    // Add user message immediately
    final userMessage = _chatService.createUserMessage(text.trim());
    _messages.add(userMessage);
    notifyListeners();

    // Show loading state
    _isLoading = true;
    notifyListeners();

    try {
      // Get AI response with providers
      final aiResponse = await _chatService.getAIResponse(
        text.trim(),
        tasksProvider: tasksProvider,
        meetingsProvider: meetingsProvider,
        todosProvider: todosProvider,
      );
      final aiMessage = _chatService.createAIMessage(aiResponse);

      _messages.add(aiMessage);
    } catch (e) {
      // Handle error gracefully
      final errorMessage = _chatService.createAIMessage(
        "I'm sorry, I'm having trouble responding right now. Please try again in a moment.",
      );
      _messages.add(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.clear();
    _initializeChat();
    notifyListeners();
  }
}
