# Managed by tools/configure_app.dart — edit there, not here.

# Room creates databases by reflection (WorkManager uses Room).
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
