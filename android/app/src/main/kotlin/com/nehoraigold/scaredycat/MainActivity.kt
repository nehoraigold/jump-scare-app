package com.nehoraigold.scaredycat

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Flutter plays its click through the decor view, so muting it here
        // silences widgets the theme can't reach, such as NavigationBar.
        window.decorView.isSoundEffectsEnabled = false
    }
}
