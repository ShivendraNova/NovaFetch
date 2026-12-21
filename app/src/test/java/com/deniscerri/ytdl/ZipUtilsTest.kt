package com.deniscerri.ytdl

import com.deniscerri.ytdl.core.ZipUtils
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream

class ZipUtilsTest {
    @get:Rule val temporary = TemporaryFolder()

    private fun archive(name: String): File {
        val zip = temporary.newFile()
        ZipOutputStream(zip.outputStream()).use {
            it.putNextEntry(ZipEntry(name))
            it.write("content".toByteArray())
            it.closeEntry()
        }
        return zip
    }

    @Test fun extractsNestedFilesWithBothReaders() {
        val zip = archive("runtime/file.txt")
        val fromFile = temporary.newFolder()
        ZipUtils.unzip(zip, fromFile)
        assertEquals("content", File(fromFile, "runtime/file.txt").readText())
        val fromStream = temporary.newFolder()
        zip.inputStream().use { ZipUtils.unzip(it, fromStream) }
        assertEquals("content", File(fromStream, "runtime/file.txt").readText())
    }

    @Test fun rejectsParentTraversalWithBothReaders() {
        val zip = archive("../outside.txt")
        val fromFile = temporary.newFolder()
        assertThrows(IllegalAccessException::class.java) { ZipUtils.unzip(zip, fromFile) }
        val fromStream = temporary.newFolder()
        assertThrows(IllegalAccessException::class.java) {
            zip.inputStream().use { ZipUtils.unzip(it, fromStream) }
        }
        assertFalse(File(temporary.root, "outside.txt").exists())
    }
}
