import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import '../auth/session_controller.dart';
import 'data/ai_chat_models.dart';
import 'data/ai_chat_repository.dart';

enum ChatRole { user, assistant }

/// One bubble. The assistant's [text] grows while the answer streams.
class ChatMessage {
  ChatMessage.user(String text, {this.files = const []})
      : role = ChatRole.user,
        text = text.obs;
  ChatMessage.assistant()
      : role = ChatRole.assistant,
        files = const [],
        text = ''.obs;

  final ChatRole role;
  final RxString text;
  final List<String> files;

  /// Set when the answer ended with an error (AIC_00x or network).
  final error = RxnString();
  final errorCode = RxnString();
  final streaming = false.obs;
}

/// The knowledge-assistant conversation of the signed-in user. The backend
/// keeps no history: it lives here for the session and is cleared at logout.
class AiChatController extends GetxController {
  AiChatController(this._repo, this._session);

  final AiChatRepository _repo;
  final SessionController _session;

  final messages = <ChatMessage>[].obs;
  final busy = false.obs;

  /// AIC_001: the assistant is not configured on the server.
  final unavailable = false.obs;

  String? _conversationId;
  CancelToken? _cancel;
  Worker? _logout;

  @override
  void onInit() {
    super.onInit();
    _logout = ever(_session.user, (u) {
      if (u == null) newConversation();
    });
  }

  @override
  void onClose() {
    _logout?.dispose();
    _cancel?.cancel();
    super.onClose();
  }

  /// One question at a time (the backend answers 429 AIC_002 otherwise).
  Future<void> ask(String text, {List<AiAttachment> files = const []}) async {
    final question = text.trim();
    if (busy.value || (question.isEmpty && files.isEmpty)) return;
    busy.value = true;
    messages.add(ChatMessage.user(question, files: [for (final f in files) f.name]));
    final answer = ChatMessage.assistant()..streaming.value = true;
    messages.add(answer);
    final cancel = _cancel = CancelToken();
    try {
      await for (final e in _repo.ask(question, conversationId: _conversationId, attachments: files, cancel: cancel)) {
        switch (e) {
          case AiChatStarted(:final conversationId):
            _conversationId = conversationId;
          case AiChatToken(:final content):
            answer.text.value += content;
          case AiChatDone(:final conversationId):
            _conversationId = conversationId ?? _conversationId;
          case AiChatFailed(:final code, :final message):
            _fail(answer, code, message);
        }
      }
    } on ApiException catch (e) {
      _fail(answer, e.code, e.message);
    } on DioException catch (e) {
      if (!CancelToken.isCancel(e)) _fail(answer, null, ApiException.fromDio(e).message);
    } finally {
      answer.streaming.value = false;
      busy.value = false;
      _cancel = null;
    }
  }

  /// Stops the running answer (keeps what arrived).
  void stop() => _cancel?.cancel();

  /// Forget the conversation (new conversationId on the next question).
  void newConversation() {
    _cancel?.cancel();
    _conversationId = null;
    messages.clear();
    unavailable.value = false;
  }

  void _fail(ChatMessage answer, String? code, String message) {
    answer.errorCode.value = code;
    answer.error.value = message;
    if (code == 'AIC_001') unavailable.value = true;
  }
}
