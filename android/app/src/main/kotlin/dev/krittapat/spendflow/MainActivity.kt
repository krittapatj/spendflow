package dev.krittapat.spendflow

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity() {
    private data class FileRequest(val file: File, val result: MethodChannel.Result, val export: Boolean)

    private var pending: FileRequest? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "spendflow/backup_files")
            .setMethodCallHandler { call, result ->
                val export = when (call.method) {
                    "export" -> true
                    "import" -> false
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                if (pending != null) {
                    result.error("FILE_BUSY", "A file operation is in progress", null)
                    return@setMethodCallHandler
                }

                try {
                    val file = File(requireNotNull(call.argument<String>("path"))).canonicalFile
                    require(file.path.startsWith(cacheDir.canonicalPath + File.separator))
                    val intent = Intent(if (export) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
                        .addCategory(Intent.CATEGORY_OPENABLE)
                        .setType(if (export) "application/octet-stream" else "*/*")
                    if (export) intent.putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                    pending = FileRequest(file, result, export)
                    startActivityForResult(intent, BACKUP_REQUEST)
                } catch (_: Exception) {
                    pending = null
                    result.error("FILE_OPEN", "Could not open the document picker", null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != BACKUP_REQUEST) return
        val request = pending ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending = null
            request.result.success(false)
            return
        }

        Thread {
            try {
                if (request.export) {
                    request.file.inputStream().use { input ->
                        (contentResolver.openOutputStream(uri, "wt") ?: throw IOException())
                            .use { output -> input.copyTo(output) }
                    }
                } else {
                    (contentResolver.openInputStream(uri) ?: throw IOException()).use { input ->
                        request.file.outputStream().use { output -> input.copyTo(output) }
                    }
                }
                runOnUiThread {
                    pending = null
                    request.result.success(true)
                }
            } catch (_: Exception) {
                runOnUiThread {
                    pending = null
                    request.result.error("FILE_COPY", "Could not copy the backup", null)
                }
            }
        }.start()
    }

    private companion object {
        const val BACKUP_REQUEST = 7001
    }
}
