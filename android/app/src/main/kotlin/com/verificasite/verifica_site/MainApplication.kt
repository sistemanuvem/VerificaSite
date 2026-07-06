package com.verificasite.verifica_site

import android.app.Application
import com.pravera.flutter_foreground_task.FlutterForegroundTaskLifecycleListener
import com.pravera.flutter_foreground_task.FlutterForegroundTaskPlugin
import com.pravera.flutter_foreground_task.FlutterForegroundTaskStarter
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.GeneratedPluginRegistrant

/**
 * flutter_foreground_task runs its background task in its own, separate
 * FlutterEngine. That engine does not auto-register plugins the way the
 * main UI engine does, so without this, SharedPreferences and
 * flutter_local_notifications silently fail (MissingPluginException) when
 * called from inside the background task, and monitoring appears to do
 * nothing.
 */
class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        FlutterForegroundTaskPlugin.addTaskLifecycleListener(object : FlutterForegroundTaskLifecycleListener {
            override fun onEngineCreate(flutterEngine: FlutterEngine?) {
                flutterEngine?.let { GeneratedPluginRegistrant.registerWith(it) }
            }

            override fun onTaskStart(starter: FlutterForegroundTaskStarter) {}
            override fun onTaskRepeatEvent() {}
            override fun onTaskDestroy() {}
            override fun onEngineWillDestroy() {}
        })
    }
}
