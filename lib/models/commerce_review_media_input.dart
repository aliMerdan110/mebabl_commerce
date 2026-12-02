/// A review attachment already uploaded through the authenticated Storage/Media SDK.
///
/// The backend verifies ownership and checks that the stored content type
/// matches [mediaType]; this model never uploads a file itself.
class CommerceReviewMediaInput {
  final String storedFileId;
  final String mediaType;

  const CommerceReviewMediaInput({
    required this.storedFileId,
    required this.mediaType,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'storedFileId': storedFileId,
        'mediaType': mediaType,
      };
}
