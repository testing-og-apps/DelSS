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
      NotificationChannel("w", "Running status", NotificationManager.IMPORTANCE_MIN))
    running()
    try { contentResolver.query(uri, arrayOf("_id"), null, null, "_id DESC")?.use { if (it.moveToFirst()) last = it.getLong(0) } }
    catch (e: Exception) { android.util.Log.e("DelSS", "start", e) }
    contentResolver.registerContentObserver(uri, true, observer)
  }
  private fun running() = startForeground(1, Notification.Builder(this, "w").setSmallIcon(R.drawable.ic_stat)
    .setContentTitle(Store.text(this, "run", "DelSS is running")).build())
  override fun onStartCommand(i: Intent?, f: Int, id: Int): Int { running(); return START_STICKY }
  override fun onDestroy() { contentResolver.unregisterContentObserver(observer); close(); super.onDestroy() }

  private val queue = ArrayDeque<String>()
  private fun check() {
    try {
      contentResolver.query(uri, arrayOf("_id", "_data"), "_id > ?", arrayOf("$last"), "_id ASC")?.use {
        while (it.moveToNext()) {
          last = it.getLong(0); val path = it.getString(1) ?: continue
          if (Store.matches(this, path)) queue.add(path)
        }
      }
      if (box == null) next()
    } catch (e: Exception) { android.util.Log.e("DelSS", "query", e) }
  }
  private fun next() { close(); queue.firstOrNull()?.let { show(it) } }
  private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()
  private fun bg(color: String) = GradientDrawable().apply { setColor(Color.parseColor(color)); cornerRadius = dp(18).toFloat() }
  private fun close() { box?.let { getSystemService(WindowManager::class.java).removeView(it) }; box = null }

  private fun show(path: String) {
    if (!Settings.canDrawOverlays(this)) return
    fun done() { queue.removeFirstOrNull(); next() }
    val root = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; background = bg("#1C2A4D"); setPadding(dp(16), dp(14), dp(16), dp(16)) }
    fun label(t: String, size: Float) = TextView(this).apply { text = t; textSize = size; setTextColor(Color.WHITE) }
    root.addView(LinearLayout(this).apply {
      gravity = Gravity.CENTER_VERTICAL
      addView(ImageView(this@WatchService).apply { setImageResource(R.drawable.ic_mark) }, LinearLayout.LayoutParams(dp(26), dp(26)).apply { marginEnd = dp(6) })
      addView(label("DelSS", 19f))
    })
    root.addView(label(Store.text(this, "title", "Delete this screenshot after") + if (queue.size > 1) "  (${queue.size})" else "", 13f))
    val row = LinearLayout(this)
    row.addView(ImageView(this).apply { scaleType = ImageView.ScaleType.FIT_CENTER
      setImageBitmap(BitmapFactory.decodeFile(path, BitmapFactory.Options().apply { inSampleSize = 4 })) },
      LinearLayout.LayoutParams(dp(80), dp(120)))
    val grid = GridLayout(this).apply { columnCount = 2 }
    val width = minOf(resources.displayMetrics.widthPixels - dp(32), dp(380))
    fun button(t: String, color: String, act: () -> Unit) = grid.addView(label(t, 14f).apply {
      gravity = Gravity.CENTER; background = bg(color); setOnClickListener { act(); done() }
      setOnTouchListener { v, e ->
        val z = if (e.action == MotionEvent.ACTION_DOWN) 0.93f else 1f
        if (e.action != MotionEvent.ACTION_MOVE) v.animate().scaleX(z).scaleY(z).setDuration(90).start()
        false
      }
    }, GridLayout.LayoutParams().apply { this.width = (width - dp(144)) / 2; height = dp(48); setMargins(dp(4), dp(6), dp(4), dp(6)) })
    for (i in 0..2) { val m = Store.time(this, i); button(Store.label(this, m), "#31426F") { Store.schedule(this, path, m) } }
    button(Store.text(this, "keep", "Keep"), "#F23847") { Store.keep(this, path) }
    row.addView(grid, LinearLayout.LayoutParams(-2, -2).apply { marginStart = dp(8); gravity = Gravity.CENTER_VERTICAL })
    root.addView(row, LinearLayout.LayoutParams(-1, -2).apply { topMargin = dp(10) })
    val lp = WindowManager.LayoutParams(width, -2, WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
      WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_DIM_BEHIND, PixelFormat.TRANSLUCENT)
    lp.gravity = Gravity.CENTER; lp.dimAmount = 0.5f
    getSystemService(WindowManager::class.java).addView(root, lp); box = root
    root.alpha = 0f; root.scaleX = 0.85f; root.scaleY = 0.85f
    root.animate().alpha(1f).scaleX(1f).scaleY(1f).setDuration(260).setInterpolator(android.view.animation.OvershootInterpolator(1.1f)).start()
  }
}
