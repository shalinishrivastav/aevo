import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/chat_message.dart';
import '../providers/tasks_provider.dart';
import '../providers/meetings_provider.dart';
import '../providers/todos_provider.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  final _uuid = const Uuid();

  /// Simulate AI response with predefined helpful responses
  Future<String> getAIResponse(String userMessage,
      {TasksProvider? tasksProvider,
      MeetingsProvider? meetingsProvider,
      TodosProvider? todosProvider}) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1000));

    final message = userMessage.toLowerCase();

    // Progress report functionality
    if (message.contains('progress') ||
        message.contains('report') ||
        message.contains('how am i doing') ||
        message.contains('my progress') ||
        message.contains('summary')) {
      String progressReport = "📊 **Your Progress Report:**\n\n";

      // Tasks section
      if (tasksProvider != null) {
        final tasks = tasksProvider.tasks;
        final completedTasks = tasks.where((task) => task.completed).length;
        final totalTasks = tasks.length;
        final taskCompletionRate =
            totalTasks > 0 ? (completedTasks / totalTasks * 100).round() : 0;

        progressReport += "**Tasks:**\n";
        progressReport += "Completed: $completedTasks/$totalTasks\n";
        progressReport += "Completion Rate: $taskCompletionRate%\n\n";
      } else {
        progressReport += "**Tasks:** No data available\n\n";
      }

      // Todos section
      if (todosProvider != null) {
        final todos = todosProvider.items;
        final completedTodos = todos.where((todo) => todo.completed).length;
        final totalTodos = todos.length;
        final todoCompletionRate =
            totalTodos > 0 ? (completedTodos / totalTodos * 100).round() : 0;

        progressReport += "**To-Dos:**\n";
        progressReport += "Completed: $completedTodos/$totalTodos\n";
        progressReport += "Completion Rate: $todoCompletionRate%\n\n";
      } else {
        progressReport += "**To-Dos:** No data available\n\n";
      }

      // Meetings section
      if (meetingsProvider != null) {
        final meetings = meetingsProvider.meetings;
        final upcomingMeetings = meetings
            .where((meeting) => meeting.startAt.isAfter(DateTime.now()))
            .length;
        progressReport += "**Meetings:**\n";
        progressReport += "Upcoming: $upcomingMeetings\n\n";
      }

      // Overall encouragement
      if (tasksProvider != null && todosProvider != null) {
        final tasks = tasksProvider.tasks;
        final todos = todosProvider.items;
        final totalCompleted = tasks.where((t) => t.completed).length +
            todos.where((t) => t.completed).length;
        final totalItems = tasks.length + todos.length;
        final overallRate =
            totalItems > 0 ? (totalCompleted / totalItems * 100).round() : 0;

        progressReport += "**Overall Progress: $overallRate%**\n\n";

        if (overallRate >= 80) {
          progressReport += "Excellent work! You're doing great!";
        } else if (overallRate >= 60) {
          progressReport += "Good progress! Keep it up!";
        } else if (overallRate >= 40) {
          progressReport +=
              "You're making progress! Try to complete a few more items.";
        } else {
          progressReport += "Let's focus on completing some tasks today!";
        }
      }

      if (progressReport.length > 10) {
        return progressReport;
      } else {
        return "I'd love to give you a progress report, but I need access to your data. Make sure you're logged in and have some tasks or todos!";
      }
    }

    // Simple keyword-based responses for mental health support
    if (message.contains('anxiety') ||
        message.contains('worried') ||
        message.contains('nervous')) {
      return "I understand you're feeling anxious. Try taking deep breaths and remember that it's okay to feel this way. Would you like to talk about what's making you feel anxious?";
    }

    if (message.contains('sad') ||
        message.contains('depressed') ||
        message.contains('down')) {
      return "I'm sorry you're feeling sad. Remember that your feelings are valid and temporary. Consider reaching out to someone you trust or doing something you enjoy. You're not alone in this.";
    }

    if (message.contains('task') ||
        message.contains('homework') ||
        message.contains('work')) {
      return "I can help you break down your tasks! Try breaking large tasks into smaller, manageable steps. Set realistic goals and celebrate small wins. What specific task are you working on?";
    }

    if (message.contains('todo') ||
        message.contains('schedule') ||
        message.contains('plan')) {
      return "I can help you organize your day! Try creating a to-do list with priorities. Break big tasks into smaller steps. Set specific times for each task. Would you like me to help you create a schedule?";
    }

    if (message.contains('reminder') ||
        message.contains('remember') ||
        message.contains('forgot')) {
      return "I can help you remember important things! Try setting specific reminders for tasks and meetings. Use the calendar feature to schedule important events. What would you like me to remind you about?";
    }

    if (message.contains('meeting') || message.contains('appointment')) {
      return "Meetings can feel overwhelming sometimes. Try preparing a few talking points beforehand and remember that it's okay to ask questions. You've got this!";
    }

    if (message.contains('help') || message.contains('support')) {
      return "I'm here to support you! Whether it's about tasks, feelings, or anything else, I'm ready to listen and help however I can. What's on your mind?";
    }

    if (message.contains('hello') ||
        message.contains('hi') ||
        message.contains('hey')) {
      return "Hello! I'm your AI support companion. I'm here to help with tasks, provide emotional support, or just chat. How are you feeling today?";
    }

    // Default supportive response
    return "Thank you for sharing that with me. I'm here to listen and support you. Is there anything specific I can help you with today?";
  }

  /// Generate a unique message ID
  String generateMessageId() => _uuid.v4();

  /// Create a user message
  ChatMessage createUserMessage(String text) {
    return ChatMessage(
      id: generateMessageId(),
      text: text,
      isFromUser: true,
      timestamp: DateTime.now(),
    );
  }

  /// Create an AI message
  ChatMessage createAIMessage(String text) {
    return ChatMessage(
      id: generateMessageId(),
      text: text,
      isFromUser: false,
      timestamp: DateTime.now(),
    );
  }
}
