package dev.krittapat.spendflow

import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream

internal object BackupFiles {
    private const val MAX_BYTES = 256L * 1024 * 1024

    class TooLarge : IOException()

    fun resolve(cache: File, path: String, export: Boolean): File {
        val file = File(path).canonicalFile
        val directory = requireNotNull(file.parentFile)
        require(directory.parentFile == cache.canonicalFile && directory.isDirectory)
        if (export) {
            require(directory.name.startsWith("spendflow_export_"))
            require(file.name == "backup.sqlite" && file.isFile)
            if (file.length() > MAX_BYTES) throw TooLarge()
        } else {
            require(directory.name.startsWith("spendflow_import_"))
            require(file.name == "restore.sqlite" && !file.exists())
        }
        return file
    }

    fun receive(target: File, openInput: () -> InputStream) {
        // Never truncate an existing file, even if it appeared while the picker was open.
        if (!target.createNewFile()) throw IOException()
        try {
            openInput().use { input ->
                target.outputStream().use { output -> copy(input, output) }
            }
        } catch (failure: Exception) {
            target.delete()
            throw failure
        }
    }

    // Document providers can omit the length or supply an inaccurate value.
    fun copy(input: InputStream, output: OutputStream) {
        val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
        var total = 0L
        while (true) {
            val count = input.read(buffer)
            if (count == -1) return
            if (count == 0) throw IOException()
            total += count
            if (total > MAX_BYTES) throw TooLarge()
            output.write(buffer, 0, count)
        }
    }
}
