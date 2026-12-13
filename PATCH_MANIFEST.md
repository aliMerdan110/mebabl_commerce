# Commerce SDK 4.4.0 — Commerce & Project Media integration

This archive is the complete `mebabl_commerce` package. Replace the existing package directory with this folder rather than overlaying it on older files.

- Requires `mebabl_core: ^1.6.1`.
- All media upload, processing, delivery links and physical deletion remain owned by `mebabl_storage`.
- Product images/videos are attached by `MediaAssetId`; Commerce owns only the resource relationship.
- Product and merchant product DTOs resolve relative media content paths with Core's validated HTTP(S) resolver.
- Product images/videos must be private ready MediaAssets; store logos/banners must be public ready image assets.
- Product stock changes must use inventory adjustment/warehouse APIs; the legacy update argument is deprecated and ignored by the backend.

Run from the package root:

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
```

The complete package removes the unexported duplicate files `lib/models/product_media.dart` and `lib/models/commerce_media_models.dart`.

- Requires Flutter SDK `>=3.32.0` and Dart SDK `>=3.8.0 <4.0.0`.
