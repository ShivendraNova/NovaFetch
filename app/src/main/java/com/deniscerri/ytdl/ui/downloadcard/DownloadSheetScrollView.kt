package com.deniscerri.ytdl.ui.downloadcard

import android.content.Context
import android.util.AttributeSet
import android.view.View
import androidx.core.widget.NestedScrollView

/** Ignore stale focus when ViewPager2 detaches a page during a resize. */
class DownloadSheetScrollView(context: Context, attrs: AttributeSet?) : NestedScrollView(context, attrs) {
    override fun findFocus(): View? {
        val focused = super.findFocus() ?: return null
        var current: View? = focused
        while (current != null) {
            if (current === this) return focused
            current = current.parent as? View
        }
        return null
    }
}
