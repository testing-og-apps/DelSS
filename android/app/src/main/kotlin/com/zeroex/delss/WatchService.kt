package com.zeroex.delss
import android.app.*
import android.content.Intent
import android.database.ContentObserver
import android.graphics.*
import android.graphics.drawable.GradientDrawable
import android.os.*
import android.provider.MediaStore
import android.provider.Settings
import android.view.*
import android.widget.*

class WatchService : Service() {
  private val h = Handler(Looper.getMainLooper())
  private var box: View? = null
  private var last = 0L
  private val uri = MediaStore.Images.Media.EXTERNAL_CONTENT_URI
  private val observer = object : ContentObserver(h) {
    override fun onChange(self: Boolean) { h.postDelayed({ check() }, 500) }
  }
  override fun onBind(i: Intent?): IBinder? = null
  override fun onCreate() {
    super.onCreate()
    getSystemService(NotificationManager::class.java).createNotificationChannel(
      NotificationChannel("w", "Watcher", NotificationManager.IMPORTANCE_MIN))
    startForeground(1, Notification.Builder(this, "w").setSmallIcon(R.drawable.ic_delss)
      .setContentTitle("DelSS is watching screenshots").build())
    contentResolver.registerContentObserver(uri, true, observer)
  }
  override fun onStartCommand(i: Intent?, f: Int, id: Int) = START_STICKY
  override fun onDestroy() { contentResolver.unregisterContentObserver(observer); close(); super.onDestroy() }

  private fun check() {
    try {
      contentResolver.query(uri, arrayOf("_id", "_data", "date_added"), null, null, "date_added DESC, _id DESC")?.use {
        if (!it.moveToFirst()) return
        val id = it.getLong(0); val path = it.getString(1) ?: return
        val fresh = System.currentTimeMillis() / 1000 - it.getLong(2) < 15
        if (id != last && fresh && path.contains("screenshot", true)) { last = id; show(path) }
      }
    } catch (e: Exception) { android.util.Log.e("DelSS", "query", e) }
  }
  private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()
  private fun bg(color: String) = GradientDrawable().apply { setColor(Color.parseColor(color)); cornerRadius = dp(18).toFloat() }
  private fun close() { box?.let { getSystemService(WindowManager::class.java).removeView(it) }; box = null }

  private fun show(path: String) {
    if (!Settings.canDrawOverlays(this)) return
    close()
    val root = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; background = bg("#1C2A4D"); setPadding(dp(16), dp(16), dp(16), dp(16)) }
    root.addView(TextView(this).apply { text = "DelSS · কখন ডিলেট করব?"; textSize = 18f; setTextColor(Color.WHITE) })
    root.addView(ImageView(this).apply { setImageBitmap(BitmapFactory.decodeFile(path, BitmapFactory.Options().apply { inSampleSize = 4 })) },
      LinearLayout.LayoutParams(-1, dp(180)).apply { setMargins(0, dp(10), 0, dp(10)) })
    fun button(label: String, color: String, act: () -> Unit) = root.addView(TextView(this).apply {
      text = label; textSize = 16f; gravity = Gravity.CENTER; setTextColor(Color.WHITE); background = bg(color)
      setOnClickListener { act(); close() }
    }, LinearLayout.LayoutParams(-1, dp(46)).apply { topMargin = dp(8) })
    for (i in 0..2) { val m = Store.time(this, i); button(Store.label(m), "#31426F") { Store.schedule(this, path, m) } }
    button("Keep", "#F23847") {}
    val lp = WindowManager.LayoutParams(resources.displayMetrics.widthPixels - dp(24), -2,
      WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE, PixelFormat.TRANSLUCENT)
    lp.gravity = Gravity.BOTTOM; lp.y = dp(24)
    getSystemService(WindowManager::class.java).addView(root, lp); box = root
    h.postDelayed({ if (box === root) close() }, 20000)
  }
}
