package dev.krittapat.spendflow

import android.app.Activity
import android.content.ContentResolver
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
                    val path = requireNotNull(call.argument<String>("path"))
                    val file = BackupFiles.resolve(cacheDir, path, export)
                    val intent = Intent(if (export) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
                        .addCategory(Intent.CATEGORY_OPENABLE)
                        .putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                        .setType(if (export) "application/octet-stream" else "*/*")
                    if (export) intent.putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                    pending = FileRequest(file, result, export)
                    startActivityForResult(intent, BACKUP_REQUEST)
                } catch (_: BackupFiles.TooLarge) {
                    result.error("FILE_TOO_LARGE", "Backup exceeds 256 MiB", null)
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
                require(uri.scheme == ContentResolver.SCHEME_CONTENT)
                val file = BackupFiles.resolve(cacheDir, request.file.path, request.export)
                if (request.export) {
                    file.inputStream().use { input ->
                        (contentResolver.openOutputStream(uri, "wt") ?: throw IOException())
                            .use { output -> BackupFiles.copy(input, output) }
                    }
                } else {
                    BackupFiles.receive(file) {
                        contentResolver.openInputStream(uri) ?: throw IOException()
                    }
                }
                runOnUiThread {
                    pending = null
                    request.result.success(true)
                }
            } catch (failure: Exception) {
                runOnUiThread {
                    pending = null
                    if (failure is BackupFiles.TooLarge) {
                        request.result.error("FILE_TOO_LARGE", "Backup exceeds 256 MiB", null)
                    } else {
                        request.result.error("FILE_COPY", "Could not copy the backup", null)
                    }
                }
            }
        }.start()
    }

    private companion object {
        const val BACKUP_REQUEST = 7001
    }
}
