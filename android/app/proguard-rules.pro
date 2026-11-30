# ============================================================
# Gravity Rift — ProGuard/R8 rules
# Applied only when isMinifyEnabled = true in release buildType.
# ============================================================

# --- google_mobile_ads ---------------------------------------
# Modern AAR (v5+) ships consumer rules, but keep these as
# defense-in-depth: R8 sometimes strips internals differently
# across AGP versions.
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# --- AdMob mediation adapters --------------------------------
# Only relevant if you add mediation networks later. Harmless now.
-keep class com.google.ads.mediation.** { *; }
-dontwarn com.google.ads.mediation.**

# --- GMS internals used by AdMob -----------------------------
# Required: AdMob loads ad data through GMS internals via
# reflection; R8 will strip them without this.
-keep class com.google.android.gms.internal.ads.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.ads.identifier.** { *; }
-dontwarn com.google.android.gms.**

# --- Flutter embedding ---------------------------------------
# Standard; usually covered by Flutter's own consumer rules.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**