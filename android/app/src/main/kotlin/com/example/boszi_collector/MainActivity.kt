package com.example.boszi_collector

import android.graphics.BitmapFactory
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import com.brother.sdk.lmprinter.Channel
import com.brother.sdk.lmprinter.OpenChannelError
import com.brother.sdk.lmprinter.PrinterDriverGenerator
import com.brother.sdk.lmprinter.PrinterModel
import com.brother.sdk.lmprinter.PrintError
import com.brother.sdk.lmprinter.setting.QLPrintSettings

class MainActivity : FlutterActivity() {

  private val CHANNEL = "brother_printer_service"

  private var printerIp: String? = null

  // ✅ NEW: current DK roll selection (default = your old working roll)
  private var currentDkRoll: String = "22205"

  private val printLock = Any()

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
      when (call.method) {

        "setPrinterIp" -> {
          printerIp = call.argument<String>("ip")?.trim()
          Log.i("BrotherPrinter", "setPrinterIp=$printerIp")
          result.success(true)
        }

        // ✅ NEW: allow switching roll type (e.g. "22205" or "22251")
        "setLabelType" -> {
          val dk = call.argument<String>("dk")?.trim()
          if (dk.isNullOrBlank()) {
            result.error("BAD_ARGS", "Missing dk. Expected '22205' or '22251'.", null)
            return@setMethodCallHandler
          }
          currentDkRoll = dk
          Log.i("BrotherPrinter", "setLabelType dk=$currentDkRoll")
          result.success(true)
        }

        "printPng" -> {
          val ip = printerIp
          val bytes = (call.arguments as? Map<*, *>)?.get("bytes") as? ByteArray

          Log.i("BrotherPrinter", "printPng called ip=$ip bytes=${bytes?.size ?: 0} dk=$currentDkRoll")

          if (ip.isNullOrBlank()) {
            result.error("NO_IP", "Printer IP not set. Call setPrinterIp first.", null)
            return@setMethodCallHandler
          }
          if (bytes == null || bytes.isEmpty()) {
            result.error("BAD_ARGS", "Missing/empty bytes", null)
            return@setMethodCallHandler
          }

          Thread {
            val dk = currentDkRoll // snapshot to avoid races
            val out = synchronized(printLock) { printPngInternal(ip, bytes, dk) }
            Handler(Looper.getMainLooper()).post {
              if (out.ok) result.success(true)
              else result.error(out.code, out.msg, null)
            }
          }.start()
        }

        "close" -> {
          Log.i("BrotherPrinter", "close called (no persistent channel)")
          result.success(true)
        }

        else -> result.notImplemented()
      }
    }
  }

  private data class PrintOut(val ok: Boolean, val code: String, val msg: String)

  private fun printPngInternal(ip: String, pngBytes: ByteArray, dkRoll: String): PrintOut {
    val bmp = BitmapFactory.decodeByteArray(pngBytes, 0, pngBytes.size)
      ?: return PrintOut(false, "DECODE_FAIL", "Bitmap decode failed")

    val channel = Channel.newWifiChannel(ip)
    val gen = PrinterDriverGenerator.openChannel(channel)

    val openErr = gen.error
    if (openErr.code != OpenChannelError.ErrorCode.NoError || gen.driver == null) {
      Log.e("BrotherPrinter", "OpenChannel failed: ${openErr.code}")
      return PrintOut(false, "OPEN_FAIL", "OpenChannel failed: ${openErr.code}")
    }

    val driver = gen.driver
    try {
      val settings = QLPrintSettings(PrinterModel.QL_810W)

      // ✅ Label size selection (supports multiple rolls)
      // Both DK-22205 and DK-22251 are 62mm continuous.
      // Some SDK builds have a special enum for Red/Black rolls; we try it safely.
      settings.setLabelSize(pickLabelSizeForRoll(dkRoll))

      // Cut
      settings.setAutoCut(true)
      settings.setCutAtEnd(true)
      settings.setAutoCutForEachPageCount(1)

      // Work path
      settings.setWorkPath(applicationContext.cacheDir.absolutePath)

      val printErr = driver.printImage(bmp, settings)
      if (printErr.code != PrintError.ErrorCode.NoError) {
        Log.e("BrotherPrinter", "Print failed: ${printErr.code}")
        return PrintOut(false, "PRINT_FAIL", "Print failed: ${printErr.code}")
      }

      Log.i("BrotherPrinter", "Print success")
      return PrintOut(true, "OK", "Printed")
    } catch (t: Throwable) {
      Log.e("BrotherPrinter", "Exception during print", t)
      return PrintOut(false, "EXCEPTION", t.message ?: "Exception during print")
    } finally {
      try { driver.closeChannel() } catch (_: Throwable) {}
    }
  }

  /**
   * Pick the correct LabelSize enum.
   *
   * - DK-22205: normal 62mm continuous (RollW62)
   * - DK-22251: 62mm continuous red/black capable roll (still 62mm, but some SDK builds
   *             expose a special enum name; we try those first, then fall back to RollW62)
   */
  private fun pickLabelSizeForRoll(dkRoll: String): QLPrintSettings.LabelSize {
    val candidates: List<String> = when (dkRoll) {
      "22251" -> listOf(
        // These names vary between SDK versions; we try safely:
        "RollW62RB",
        "RollW62R",
        "RollW62RedBlack",
        "RollW62Red",
        "RollW62"
      )
      else -> listOf(
        "RollW62"
      )
    }

    for (name in candidates) {
      val v = enumValueOrNull(name)
      if (v != null) {
        Log.i("BrotherPrinter", "LabelSize selected: $name for dk=$dkRoll")
        return v
      }
    }

    // Absolute fallback (should always exist)
    Log.w("BrotherPrinter", "LabelSize fallback to RollW62 for dk=$dkRoll")
    return QLPrintSettings.LabelSize.RollW62
  }

  private fun enumValueOrNull(name: String): QLPrintSettings.LabelSize? {
    return try {
      java.lang.Enum.valueOf(QLPrintSettings.LabelSize::class.java, name)
    } catch (_: Throwable) {
      null
    }
  }
}