import '../../../core/network/api_client.dart';

/// A file I uploaded (`MediaFileDto`).
class MediaFile {
  MediaFile({required this.id, required this.name, this.mimeType, this.sizeBytes = 0});

  final String id;
  final String name;
  final String? mimeType;
  final int sizeBytes;

  factory MediaFile.fromJson(Map<String, dynamic> json) => MediaFile(
        id: '${json['id']}',
        name: (json['displayName'] as String?) ?? (json['originalName'] as String?) ?? '',
        mimeType: json['mimeType'] as String?,
        sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      );
}

/// `POST /media/me/files` (APP-BE-14): JPEG/PNG/PDF up to 5 MB.
class MediaRepository {
  MediaRepository(this._api);

  final ApiClient _api;

  static const maxBytes = 5 * 1024 * 1024;
  static const allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

  Future<MediaFile> upload(List<int> bytes, String fileName) async => MediaFile.fromJson(
      await _api.upload<Map<String, dynamic>>('/media/me/files', bytes: bytes, fileName: fileName));
}
