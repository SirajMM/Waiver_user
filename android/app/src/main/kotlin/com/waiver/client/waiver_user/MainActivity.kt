package com.waiver.client

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterActivity() {
    private var dynamicIconHandler: DynamicIconHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        dynamicIconHandler = DynamicIconHandler(this).also {
            it.register(flutterEngine.dartExecutor.binaryMessenger)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        dynamicIconHandler?.dispose()
        dynamicIconHandler = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
