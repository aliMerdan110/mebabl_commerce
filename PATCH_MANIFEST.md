# Commerce SDK 3.0.0 core contract update

This archive contains only files changed or added by this update. It is an overlay for the root of the existing `mebabl_commerce` package.

1. Extract the archive into the existing `mebabl_commerce/` directory and allow file replacement.
2. Apply the deletion listed in `DELETE_FILES.txt`; ZIP overlays do not represent file deletions.
3. Keep the existing `mebabl_core` dependency at `^1.4.0`.
4. Run `flutter pub get`, `dart format lib test`, `flutter analyze`, and `flutter test` from the package root.

This is a major API contract correction. Order creation is performed only by `checkout()`. Online payment is a separate operation created through `createPaymentSession()`. Product gallery media uses Media V1 `mediaAssetId`, not Storage `StoredFile.id`.
