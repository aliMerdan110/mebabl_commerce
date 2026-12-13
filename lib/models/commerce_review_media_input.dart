/// A review attachment references a ready Project Media asset uploaded through
/// `mebabl_storage`. Commerce owns the review link, not the media lifecycle.
class CommerceReviewMediaInput {
  final String mediaAssetId;
  final String mediaType;

  const CommerceReviewMediaInput({
    required this.mediaAssetId,
    required this.mediaType,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'mediaAssetId': mediaAssetId,
    'mediaType': mediaType,
  };
}
