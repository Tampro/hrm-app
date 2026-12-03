import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'ai_chat_models.dart';

/// Specom AI knowledge assistant (`POST /ai/chat`, SSE; permission AI_KNOWLEDGE_USE).
/// Only the typed question (and files) leave the company; no ERP data.
class AiChatRepository {
  AiChatRepository(this._api);

  final ApiClient _api;

  /// The gateway allows up to 3 minutes per answer.
  static const answerTimeout = Duration(minutes: 3);

  /// Streams the answer. Errors before the stream (403, 429…) throw
  /// [ApiException]; errors during it arrive as [AiChatFailed].
  Stream<AiChatEvent> ask(
    String message, {
    String? conversationId,
    List<AiAttachment> attachments = const [],
    CancelToken? cancel,
  }) async* {
    final Object body = attachments.isEmpty
        ? {'message': message, if (conversationId != null) 'conversationId': conversationId}
        : FormData.fromMap({
            if (message.isNotEmpty) 'message': message,
            if (conversationId != null) 'conversationId': conversationId,
            'attachments': [for (final a in attachments) MultipartFile.fromBytes(a.bytes, filename: a.name)],
          });
    final Response<ResponseBody> res;
    try {
      res = await _api.dio.post<ResponseBody>(
        '/ai/chat',
        data: body,
        cancelToken: cancel,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: answerTimeout,
          headers: {'Accept': 'text/event-stream'},
          contentType: attachments.isEmpty ? Headers.jsonContentType : 'multipart/form-data',
        ),
      );
    } on DioException catch (e) {
      throw await _error(e);
    }
    yield* res.data!.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .transform(const SseParser());
  }

  /// The error body of a stream request is a byte stream: read the JSON envelope.
  static Future<ApiException> _error(DioException e) async {
    final data = e.response?.data;
    if (data is ResponseBody) {
      try {
        final text = await utf8.decodeStream(data.stream.cast<List<int>>());
        final decoded = jsonDecode(text);
        return ApiException.fromDio(DioException(
          requestOptions: e.requestOptions,
          response: Response(requestOptions: e.requestOptions, statusCode: e.response?.statusCode, data: decoded),
        ));
      } catch (_) {
        // Not JSON: generic error below.
      }
    }
    return ApiException.fromDio(e);
  }
}
