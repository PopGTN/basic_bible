import 'package:basic_bible/src/utils/app_strings.dart';

const bool usesFileBackedStorage = false;
const bool supportsDirectFileImport = false;

Future<bool> pathExists(String path) async => false;

Future<void> deleteFileIfExists(String path) async {}

Future<String> readTextFile(String path) async {
  throw UnsupportedError(AppStrings.current.importNotAvailableOnWeb);
}

Future<List<int>> readBinaryFile(String path) async {
  throw UnsupportedError(AppStrings.current.importNotAvailableOnWeb);
}

Future<void> copyFile(String sourcePath, String destinationPath) async {
  throw UnsupportedError(
    'Copying local Bible files is not available in the browser.',
  );
}

Future<void> writeBinaryFile(String destinationPath, List<int> bytes) async {
  throw UnsupportedError(
    'Writing raw Bible files is not available in the browser.',
  );
}

Future<void> clearDirectoryFiles(
  String directoryPath, {
  String? extension,
}) async {}
