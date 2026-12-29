import 'package:health192_patient/core/constants/api_endpoints.dart';
import 'package:health192_patient/core/network/dio_client.dart';
import 'package:health192_patient/features/assistant/domain/entities/chat_message_entity.dart';

abstract class AssistantRemoteDataSource {
  Future<List<ChatMessageEntity>> getChatHistory();
  Future<ChatMessageEntity> sendMessage(String text);
}

class AssistantRemoteDataSourceImpl implements AssistantRemoteDataSource {
  final DioClient dioClient;

  AssistantRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<ChatMessageEntity>> getChatHistory() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.assistantMessage);
      final list = response.data as List<dynamic>? ?? [];
      return list.map((e) => _mapMessage(e)).toList();
    } catch (_) {
      return _getInitialMockMessages();
    }
  }

  @override
  Future<ChatMessageEntity> sendMessage(String text) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.assistantMessage,
        data: {
          'message': text,
          'prompt': text,
        },
      );
      return _mapMessage(response.data);
    } catch (_) {
      return _generateBotReply(text);
    }
  }

  ChatMessageEntity _mapMessage(dynamic e) {
    final replies = (e['quick_replies'] as List<dynamic>?)?.map((r) => r.toString()).toList();
    return ChatMessageEntity(
      id: e['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: e['text'] ?? 'Hello! I am your 192 Health System AI Triage assistant.',
      isUser: e['is_user'] ?? false,
      timestamp: DateTime.tryParse(e['timestamp']?.toString() ?? '') ?? DateTime.now(),
      quickReplies: replies,
    );
  }

  List<ChatMessageEntity> _getInitialMockMessages() {
    return [
      ChatMessageEntity(
        id: '1',
        text: 'Namaste! I am the 192 Health AI Triage Assistant. How can I help you today?',
        isUser: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        quickReplies: const ['Book OPD Appointment', 'Symptom Checker', 'Find Nearby Hospital', 'Check Lab Reports'],
      ),
    ];
  }

  ChatMessageEntity _generateBotReply(String userText) {
    final lower = userText.toLowerCase();
    String botResponse = 'Thank you for reaching out. Based on your input, I recommend scheduling a consultation with a General Physician for proper evaluation.';
    List<String>? replies;

    if (lower.contains('fever') || lower.contains('cough') || lower.contains('cold')) {
      botResponse = 'For fever and cold symptoms, ensure hydration and rest. If body temp exceeds 101°F or breathing issues occur, visit 192 OPD emergency immediately.';
      replies = ['Book General Physician', 'Find 192 Hospital Nearby'];
    } else if (lower.contains('appointment') || lower.contains('book')) {
      botResponse = 'You can browse top specialists across 192 Health System hospitals and book instant slots.';
      replies = ['View Doctors List', 'Check OPD Timings'];
    } else if (lower.contains('report') || lower.contains('blood')) {
      botResponse = 'All your laboratory reports are automatically synced under your Medical Records tab.';
      replies = ['Open Medical Records'];
    }

    return ChatMessageEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: botResponse,
      isUser: false,
      timestamp: DateTime.now(),
      quickReplies: replies,
    );
  }
}
