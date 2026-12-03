import 'dart:async';
import 'dart:convert';

/// One event of `POST /ai/chat` (SSE).
sealed class AiChatEvent {
  const AiChatEvent();
}

/// First event: keep the id to ask follow-ups in the same conversation.
class AiChatStarted extends AiChatEvent {
  const AiChatStarted(this.conversationId);
  final String conversationId;
}

/// A piece of the answer (markdown) to append.
class AiChatToken extends AiChatEvent {
  const AiChatToken(this.content);
  final String content;
}

/// Normal end.
class AiChatDone extends AiChatEvent {
  const AiChatDone(this.conversationId);
  final String? conversationId;
}

/// End because of an error; HTTP is still 200 (AIC_00x).
class AiChatFailed extends AiChatEvent {
  const AiChatFailed(this.code, this.message);
  final String? code;
  final String message;
}

/// Turns SSE lines (`event:x` / `data:{json}` / blank) into [AiChatEvent]s.
/// Accepts `field:value` and `field: value`; multi-line `data:` is joined.
class SseParser extends StreamTransformerBase<String, AiChatEvent> {
  const SseParser();

  @override
  Stream<AiChatEvent> bind(Stream<String> lines) async* {
    String? event;
    final data = <String>[];
    AiChatEvent? flush() {
      if (event == null && data.isEmpty) return null;
      final e = toEvent(event ?? 'message', data.join('\n'));
      event = null;
      data.clear();
      return e;
    }

    await for (final line in lines) {
      if (line.isEmpty) {
        final e = flush();
        if (e != null) yield e;
        continue;
      }
      if (line.startsWith(':')) continue; // comment / keep-alive
      final i = line.indexOf(':');
      final field = i < 0 ? line : line.substring(0, i);
      var value = i < 0 ? '' : line.substring(i + 1);
      if (value.startsWith(' ')) value = value.substring(1);
      if (field == 'event') event = value;
      if (field == 'data') data.add(value);
    }
    final e = flush();
    if (e != null) yield e;
  }

  /// null for unknown events (ignored).
  static AiChatEvent? toEvent(String event, String data) {
    Map<String, dynamic> json;
    try {
      json = data.isEmpty ? const {} : Map<String, dynamic>.from(jsonDecode(data) as Map);
    } on FormatException {
      json = const {};
    }
    return switch (event) {
      'start' => AiChatStarted('${json['conversationId']}'),
      'token' => AiChatToken((json['content'] as String?) ?? ''),
      'done' => AiChatDone(json['conversationId'] as String?),
      'error' => AiChatFailed(json['code'] as String?, (json['message'] as String?) ?? ''),
      _ => null,
    };
  }
}

/// A file to send with a question (APP-BE-AI 9.1).
class AiAttachment {
  AiAttachment({required this.name, required this.bytes});
  final String name;
  final List<int> bytes;

  String get extension {
    final i = name.lastIndexOf('.');
    return i < 0 ? '' : name.substring(i + 1).toLowerCase();
  }
}

/// Backend limits, checked on the device first (the backend checks again).
class AiAttachmentRules {
  AiAttachmentRules._();

  static const maxFiles = 6;
  static const imageExtensions = ['png', 'jpg', 'jpeg', 'webp'];
  static const documentExtensions = ['xlsx', 'docx', 'sql', 'csv', 'json', 'md'];
  static const imageMaxBytes = 5 * 1024 * 1024;
  static const documentMaxBytes = 25 * 1024 * 1024;
  static List<String> get allowedExtensions => [...imageExtensions, ...documentExtensions];

  /// null when the file is fine, otherwise the backend code it would get.
  static String? check(String extension, int sizeBytes) {
    final ext = extension.toLowerCase();
    if (imageExtensions.contains(ext)) return sizeBytes > imageMaxBytes ? 'AIC_011' : null;
    if (documentExtensions.contains(ext)) return sizeBytes > documentMaxBytes ? 'AIC_011' : null;
    return 'AIC_010';
  }
}
