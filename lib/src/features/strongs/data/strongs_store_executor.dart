import 'package:drift/drift.dart';

import 'strongs_store_executor_stub.dart'
    if (dart.library.io) 'strongs_store_executor_native.dart'
    if (dart.library.js_interop) 'strongs_store_executor_web.dart'
    as impl;

/// Opens the Strong's dictionary database (`strongs.sqlite` natively,
/// IndexedDB `basic_bible_strongs` on web). It only holds a copy of the
/// bundled dictionary files, so it is kept apart from `AppDatabase` and can
/// be rebuilt from the assets at any time.
QueryExecutor openStrongsStoreExecutor() => impl.openStrongsStoreExecutor();
