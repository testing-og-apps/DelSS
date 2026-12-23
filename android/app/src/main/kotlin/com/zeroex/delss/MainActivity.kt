package com.zeroex.delss
import android.content.Intent
import android.net.Uri
import android.os.*
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private fun files() = if (Build.VERSION.SDK_INT >= 30) Environment.isExternalStorageManager()
    else checkSelfPermission("android.permission.WRITE_EXTERNAL_STORAGE") == 0
  private fun open(action: String) = startActivity(Intent(action, Uri.parse("package:$packageName")))

  override fun configureFlutterEngine(engine: FlutterEngine) {
    super.configureFlutterEngine(engine)
    MethodChannel(engine.dartExecutor.binaryMessenger, "delss").setMethodCallHandler { call, result ->
      val s = Store.p(this)
      fun folders(): List<String> {
        val out = linkedSetOf<String>()
        contentResolver.query(android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI, arrayOf("_data"), null, null, "date_added DESC")?.use {
          while (it.moveToNext()) it.getString(0)?.let { p -> java.io.File(p).parent?.let { d -> out.add(d) } }
        }
        return out.toList()
      }
      if (call.method == "folders") { result.success(mapOf("folders" to folders())); return@setMethodCallHandler }
      when (call.method) {
        "files" -> if (Build.VERSION.SDK_INT >= 30) open(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)
          else requestPermissions(arrayOf("android.permission.WRITE_EXTERNAL_STORAGE"), 1)
        "overlay" -> open(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
        "notify" -> startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
        "battery" -> open(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
        "time" -> s.edit().putInt("t${call.argument<Int>("i")}", call.argument<Int>("m")!!).apply()
        "folder" -> s.edit().putString("folder", call.argument<String>("path")).apply()
        "keep" -> Store.keep(this, call.argument<String>("path")!!)
        "delete" -> Store.delete(this, call.argument<String>("path")!!)
        "open" -> startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(call.argument<String>("url"))))
        "lang" -> {
          val e = s.edit().putString("lang", call.argument<String>("code"))
          call.argument<Map<String, String>>("text")!!.forEach { (k, v) -> e.putString("s_$k", v) }
          e.apply()
          if (s.getBoolean("on", false)) startForegroundService(Intent(this, WatchService::class.java))
        }
        "toggle" -> {
          val on = !s.getBoolean("on", false) && files() && Settings.canDrawOverlays(this) &&
            (Build.VERSION.SDK_INT < 33 || checkSelfPermission("android.permission.POST_NOTIFICATIONS") == 0) &&
            getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName)
          s.edit().putBoolean("on", on).apply()
          val i = Intent(this, WatchService::class.java)
          if (on) startForegroundService(i) else stopService(i)
        }
      }
      val chosen = s.getString("folder", "")!!
      val auto = if (chosen.isEmpty() && files()) contentResolver.query(android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI, arrayOf("_data"), "_data LIKE ?", arrayOf("%screenshot%"), "_id DESC")
        ?.use { if (it.moveToFirst()) java.io.File(it.getString(0)).parent else null } else null
      result.success(mapOf(
        "folder" to chosen, "lang" to s.getString("lang", ""), "auto" to (auto ?: "Screenshots folder"),
        "list" to Store.pending(this).map { mapOf("at" to it.substringBefore("|").toLong(), "path" to it.substringAfter("|")) }.sortedBy { it["at"] as Long },
        "on" to s.getBoolean("on", false), "times" to (0..2).map { Store.time(this, it) },
        "waiting" to Store.pending(this).size, "deleted" to s.getInt("n", 0), "bytes" to s.getLong("b", 0),
        "files" to files(), "overlay" to Settings.canDrawOverlays(this),
        "notify" to (Build.VERSION.SDK_INT < 33 || checkSelfPermission("android.permission.POST_NOTIFICATIONS") == 0),
        "battery" to getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName)))
    }
  }
}
