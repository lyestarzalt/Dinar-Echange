# Picked up automatically by the Flutter Gradle plugin for release builds.

# Room creates generated `*_Impl` databases reflectively through their
# no-arg constructor. google_mobile_ads pulls in WorkManager 2.7 with
# Room 2.2.5, whose consumer rule (`-keep class * extends RoomDatabase`)
# names no members. Under R8 full mode (default since AGP 8) that no longer
# keeps the constructor, so WorkDatabase_Impl can't be instantiated and the
# app crashes at startup in androidx.startup.InitializationProvider.
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
