/// Legacy review attachment contract still required by the current Commerce API.
///
/// The backend currently expects a StoredFileId. The unified Media SDK creates
/// MediaAsset IDs, so this input cannot yet be populated from mebabl_storage
/// until the backend review endpoint is migrated to MediaAssetId.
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
