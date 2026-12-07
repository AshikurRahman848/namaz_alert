## flutter_local_notifications — scheduled / repeating / boot-rescheduled
## notifications are stored as JSON with Gson. Without these rules R8 strips
## the generic type info and fields, so alarms silently fail in release builds.
-keep class com.dexterous.** { *; }

## Gson rules (https://github.com/google/gson/blob/main/examples/android-proguard-example/proguard.cfg)
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken
