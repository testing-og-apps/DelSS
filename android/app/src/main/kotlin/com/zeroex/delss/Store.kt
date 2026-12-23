package com.zeroex.delss
import android.app.*
import android.content.*
import android.media.MediaScannerConnection
import java.io.File

object Store {
  fun p(c: Context) = c.getSharedPreferences("delss", 0)
  fun time(c: Context, i: Int) = p(c).getInt("t$i", intArrayOf(45, 10080, 43200)[i])
  fun text(c: Context, k: String, d: String) = p(c).getString("s_$k", d)!!
  fun label(c: Context, m: Int) = when { m % 1440 == 0 -> "${m / 1440} " + text(c, "day", "days"); m % 60 == 0 -> "${m / 60} " + text(c, "hour", "hours"); else -> "$m " + text(c, "min", "minutes") }
  fun pending(c: Context): Set<String> = p(c).getStringSet("q", emptySet())!!.toSet()
  private fun save(c: Context, q: Set<String>) = p(c).edit().putStringSet("q", q).apply()

  private fun intent(c: Context, path: String) = PendingIntent.getBroadcast(c, path.hashCode(),
    Intent(c, DeleteReceiver::class.java).putExtra("path", path),
    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
  private fun without(c: Context, path: String) = pending(c).filterNot { it.substringAfter("|") == path }.toSet()
  fun keep(c: Context, path: String) {
    c.getSystemService(AlarmManager::class.java).cancel(intent(c, path)); save(c, without(c, path))
  }
  fun alarm(c: Context, path: String, at: Long) {
    val pi = intent(c, path)
    val am = c.getSystemService(AlarmManager::class.java)
    try { am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi) }
    catch (e: SecurityException) { am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi) }
  }
  fun schedule(c: Context, path: String, minutes: Int) {
    val at = System.currentTimeMillis() + minutes * 60000L
    save(c, without(c, path) + "$at|$path"); alarm(c, path, at)
  }
  fun restore(c: Context) = pending(c).forEach { val (at, path) = it.split("|", limit = 2); alarm(c, path, at.toLong()) }
  fun matches(c: Context, path: String): Boolean {
    val dir = p(c).getString("folder", "")!!
    return if (dir.isEmpty()) path.contains("screenshot", true) else File(path).parent == dir
  }
  fun delete(c: Context, path: String) {
    val f = File(path); val size = f.length()
    if (f.exists()) {
      if (!f.delete()) return
      p(c).edit().putInt("n", p(c).getInt("n", 0) + 1).putLong("b", p(c).getLong("b", 0) + size).apply()
      MediaScannerConnection.scanFile(c, arrayOf(path), null, null)
    }
    save(c, without(c, path))
  }
}
class DeleteReceiver : BroadcastReceiver() {
  override fun onReceive(c: Context, i: Intent) { i.getStringExtra("path")?.let { Store.delete(c, it) } }
}
class BootReceiver : BroadcastReceiver() {
  override fun onReceive(c: Context, i: Intent) {
    Store.restore(c)
    if (Store.p(c).getBoolean("on", false)) c.startForegroundService(Intent(c, WatchService::class.java))
  }
}
