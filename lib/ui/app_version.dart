/// Release tag of the game, for example `v0.1.0`.
///
/// `make build` and `make serve` pass `APP_VERSION` from the `version` in
/// `pubspec.yaml`. A build without the define shows `dev`.
const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');
