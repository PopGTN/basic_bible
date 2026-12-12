import 'package:basic_bible/src/features/memory/data/memory_stores.dart';
import 'package:basic_bible/src/features/memory/models/memory_activity.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';

/// The memory game's three Drive files, all under the "Memory verses" sync
/// switch. The passages come first, so a new device learns which passages
/// exist before their progress arrives.
List<AppDataDocumentSync> memoryDocumentSyncs({
  required DriveAppDataFileApi api,
  required MemoryVerseStore verses,
  required MemoryProgressStore progress,
  required MemoryActivityStore activity,
  void Function()? onVersesChanged,
  void Function()? onProgressChanged,
  void Function()? onActivityChanged,
  int Function()? clock,
}) => [
  LwwDocumentSync<MemoryVerse>(
    fileName: AppDataFiles.memoryVerses,
    dataType: SyncDataType.memoryVerses,
    schema: memorySyncSchema,
    fromJson: MemoryVerse.tryFromJson,
    store: verses,
    api: api,
    onChangedLocally: onVersesChanged,
    clock: clock,
  ),
  LwwDocumentSync<MemoryProgress>(
    fileName: AppDataFiles.memoryProgress,
    dataType: SyncDataType.memoryVerses,
    schema: memorySyncSchema,
    fromJson: MemoryProgress.tryFromJson,
    store: progress,
    api: api,
    onChangedLocally: onProgressChanged,
    clock: clock,
  ),
  LwwDocumentSync<MemoryActivityDay>(
    fileName: AppDataFiles.memoryActivity,
    dataType: SyncDataType.memoryVerses,
    schema: memorySyncSchema,
    fromJson: MemoryActivityDay.tryFromJson,
    store: activity,
    api: api,
    onChangedLocally: onActivityChanged,
    clock: clock,
  ),
];
