package com.deflight.yt.app;

import java.io.File;

/**
 * The app's Application. On the head unit Android's "external storage" is the USB stick, and the
 * web engine asks for external storage at every start: everything the app keeps stays on the head
 * unit instead.
 */
public class App extends androidx.multidex.MultiDexApplication {
    static File internal(File base, String type) {
        File f = new File(base, type == null ? "external" : "external/" + type);
        f.mkdirs();
        return f;
    }
    /*
     * YouParked: the web engine keeps its profile (sign-ins, cookies, site data) in the app's own
     * files folder; HMG-API keeps an app's data on a mod update. The log goes there too, and the
     * mod's export service copies youparked-log*.txt to the stick.
     */
    static volatile File LOG;

    @Override public void onCreate() {
        super.onCreate();
        LOG = new File(getFilesDir(), "youparked-log.txt");
    }

    @Override public File getExternalFilesDir(String type) { return internal(getFilesDir(), type); }
    @Override public File[] getExternalFilesDirs(String type) { return new File[]{getExternalFilesDir(type)}; }
    @Override public File getExternalCacheDir() { return internal(getCacheDir(), null); }
    @Override public File[] getExternalCacheDirs() { return new File[]{getExternalCacheDir()}; }
}
